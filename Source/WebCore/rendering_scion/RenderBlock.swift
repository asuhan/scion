/*
 * Copyright (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 *           (C) 2007 David Smith (catfish.man@gmail.com)
 * Copyright (C) 2003, 2004, 2005, 2006, 2007, 2008, 2009, 2010 Apple Inc. All rights reserved.
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

import Foundation
import wk_interop

typealias TrackedRendererListHashSet = WeakListHashSet<RenderBoxWrapper>

private typealias TrackedDescendantsMap = WeakHashMap<
  RenderBlockWrapper, TrackedRendererListHashSet?
>
// Keyed by the C++ pointer: a C++ descendant gets a new wrapper every time it crosses the bridge.
private final class TrackedContainers {
  init(_ descendant: RenderBoxWrapper) { self.descendant = descendant }

  let descendant: RenderBoxWrapper
  var containers: [RenderBlockWrapper] = []
}
private typealias TrackedContainerMap = [UInt: TrackedContainers]

private var percentHeightDescendantsMap: TrackedDescendantsMap? = nil
private var percentHeightContainerMap: TrackedContainerMap? = nil

private func insertIntoTrackedRendererMaps(
  _ container: RenderBlockWrapper, _ descendant: RenderBoxWrapper
) {
  if percentHeightDescendantsMap == nil {
    percentHeightDescendantsMap = TrackedDescendantsMap()
    percentHeightContainerMap = TrackedContainerMap()
  }

  let descendantSet = percentHeightDescendantsMap!.ensure(
    container, { () in return TrackedRendererListHashSet() }
  ).value!

  let key = CPtrToInt(wkRenderObject(descendant))
  var tracked = percentHeightContainerMap![key]
  if tracked == nil {
    tracked = TrackedContainers(descendant)
    percentHeightContainerMap![key] = tracked
  }

  let added = descendantSet.add(value: tracked!.descendant).isNewEntry
  if !added {
    return
  }

  assert(!tracked!.containers.contains { $0 === container })
  tracked!.containers.append(container)
}

private func removeFromTrackedRendererMaps(_ key: UInt) {
  guard let tracked = percentHeightContainerMap?.removeValue(forKey: key) else { return }
  for container in tracked.containers {
    guard let descendantSet = percentHeightDescendantsMap!.get(container, nil) else { continue }
    _ = descendantSet.remove(value: tracked.descendant)
    if descendantSet.isEmptyIgnoringNullReferences() {
      percentHeightDescendantsMap!.remove(container)
    }
  }
}

// The C++ tree builder and C++ boxes remove themselves through the C++ static functions.
@_cdecl("RenderBlockScion_removePercentHeightDescendant")
func RenderBlockScion_removePercentHeightDescendant(_ descendantRaw: UnsafeRawPointer) {
  removeFromTrackedRendererMaps(CPtrToInt(descendantRaw))
}

enum CaretType {
  case CursorCaret
  case DragCaret
}

enum ContainingBlockState {
  case NewContainingBlock
  case SameContainingBlock
}

private class PositionedDescendantsMap {
  func addDescendant(containingBlock: RenderBlockWrapper, positionedDescendant: RenderBoxWrapper) {
    // Protect against double insert where a descendant would end up with multiple containing blocks.
    let previousContainingBlockRef = containerMap[positionedDescendant.id()]
    let previousContainingBlock =
      previousContainingBlockRef != nil ? *(previousContainingBlockRef!) : nil
    if previousContainingBlock != nil
      && CPtrToInt(previousContainingBlock!.id()) != CPtrToInt(containingBlock.id()),
      let descendants = descendantsMap[previousContainingBlock!.id()]
    {
      descendants.remove(value: positionedDescendant)
    }

    let maybeDescendants = descendantsMap[containingBlock.id()]
    if maybeDescendants == nil {
      descendantsMap[containingBlock.id()] = TrackedRendererListHashSet()
    }
    let descendants = descendantsMap[containingBlock.id()]!

    var isNewEntry = false
    if !(containingBlock is RenderViewWrapper) || descendants.isEmptyIgnoringNullReferences() {
      isNewEntry = descendants.add(value: positionedDescendant).isNewEntry
    } else if positionedDescendant.isFixedPositioned()
      || isInTopLayerOrBackdrop(
        style: positionedDescendant.style(), element: positionedDescendant.element())
    {
      isNewEntry = descendants.appendOrMoveToLast(value: positionedDescendant).isNewEntry
    } else {
      let ensureLayoutDependBoxPosition = { () in
        // RenderView is a special containing block as it may hold both absolute and fixed positioned containing blocks.
        // When a fixed positioned box is also a descendant of an absolute positioned box anchored to the RenderView,
        // we have to make sure that the absolute positioned box is inserted before the fixed box to follow
        // block layout dependency.
        let it = descendants.begin()
        while it != descendants.end() {
          if (*it).isFixedPositioned() {
            isNewEntry = descendants.insertBefore(it, positionedDescendant).isNewEntry
            return
          }
          ++it
        }
        isNewEntry = descendants.appendOrMoveToLast(value: positionedDescendant).isNewEntry
      }
      ensureLayoutDependBoxPosition()
    }

    if !isNewEntry {
      assert(containerMap[positionedDescendant.id()] != nil)
      return
    }
    containerMap[positionedDescendant.id()] = WeakRef(containingBlock)
  }

  func removeDescendant(positionedDescendant: RenderBoxWrapper) {
    guard let containingBlock = containerMap.removeValue(forKey: positionedDescendant.id()) else {
      return
    }

    let descendants = descendantsMap[(*containingBlock).id()]!
    assert(descendants.contains(value: positionedDescendant))

    descendants.remove(value: positionedDescendant)
    if descendants.isEmptyIgnoringNullReferences() {
      descendantsMap.removeValue(forKey: (*containingBlock).id())
    }
  }

  func positionedRenderers(_ containingBlock: RenderBlockWrapper) -> TrackedRendererListHashSet? {
    return descendantsMap[containingBlock.id()]
  }

  private typealias DescendantsMap = [UnsafeMutableRawPointer: TrackedRendererListHashSet]
  private typealias ContainerMap = [UnsafeMutableRawPointer: WeakRef<RenderBlockWrapper>]

  private var descendantsMap = DescendantsMap()
  private var containerMap = ContainerMap()
}

private let positionedDescendantsMap = PositionedDescendantsMap()

private func borderOrPaddingLogicalWidthChanged(
  oldStyle: RenderStyleWrapper, newStyle: RenderStyleWrapper
) -> Bool {
  if newStyle.isHorizontalWritingMode() {
    return oldStyle.borderLeftWidth() != newStyle.borderLeftWidth()
      || oldStyle.borderRightWidth() != newStyle.borderRightWidth()
      || oldStyle.paddingLeft() != newStyle.paddingLeft()
      || oldStyle.paddingRight() != newStyle.paddingRight()
  }

  return oldStyle.borderTopWidth() != newStyle.borderTopWidth()
    || oldStyle.borderBottomWidth() != newStyle.borderBottomWidth()
    || oldStyle.paddingTop() != newStyle.paddingTop()
    || oldStyle.paddingBottom() != newStyle.paddingBottom()
}

private func isEditingBoundary(ancestor: RenderElementWrapper?, child: RenderObjectWrapper) -> Bool
{
  assert(ancestor == nil || ancestor!.nonPseudoElement() != nil)
  assert(child.nonPseudoNode() != nil)
  return ancestor == nil || ancestor!.parent() == nil
    || (ancestor!.hasLayer() && ancestor!.parent()!.isRenderView())
    || ancestor!.nonPseudoElement()!.hasEditableStyle() == child.nonPseudoNode()!.hasEditableStyle()
}

// FIXME: This function should go on RenderObject as an instance method. Then
// all cases in which positionForPoint recurs could call this instead to
// prevent crossing editable boundaries. This would require many tests.
func positionForPointRespectingEditingBoundaries(
  _ parent: RenderBlockWrapper, _ child: RenderBoxWrapper,
  _ pointInParentCoordinates: LayoutPointWrapper, _ source: HitTestSource
) -> VisiblePosition {
  var childLocation = child.location()
  if child.isInFlowPositioned() {
    childLocation += child.offsetForInFlowPosition()
  }

  // FIXME: This is wrong if the child's writing-mode is different from the parent's.
  let pointInChildCoordinates = toLayoutPoint(size: pointInParentCoordinates - childLocation)

  // If this is an anonymous renderer, we just recur normally
  guard let childElement = child.nonPseudoElement() else {
    return child.positionForPoint(pointInChildCoordinates, source, nil)
  }

  // Otherwise, first make sure that the editability of the parent and child agree.
  // If they don't agree, then we return a visible position just before or after the child
  var ancestor: RenderElementWrapper? = parent
  while ancestor != nil && ancestor!.nonPseudoElement() == nil {
    ancestor = ancestor!.parent()
  }

  // If we can't find an ancestor to check editability on, or editability is unchanged, we recur like normal
  if isEditingBoundary(ancestor: ancestor, child: child) {
    return child.positionForPoint(pointInChildCoordinates, source, nil)
  }

  // Otherwise return before or after the child, depending on if the click was to the logical left or logical right of the child
  let childMiddle = parent.logicalWidthForChild(child: child) / 2
  let logicalLeft =
    parent.isHorizontalWritingMode() ? pointInChildCoordinates.x : pointInChildCoordinates.y
  if logicalLeft < childMiddle {
    return ancestor!.createVisiblePosition(Int32(childElement.computeNodeIndex()), .Downstream)
  }
  return ancestor!.createVisiblePosition(Int32(childElement.computeNodeIndex() + 1), .Upstream)
}

private func isChildHitTestCandidate(_ box: RenderBoxWrapper, _ source: HitTestSource) -> Bool {
  let visibility = source == .Script ? box.style().visibility() : box.style().usedVisibility()
  return box.height().bool() && visibility == .Visible && !box.isOutOfFlowPositioned()
    && !box.isRenderFragmentedFlow()
}

// Valid candidates in a FragmentedFlow must be rendered by the fragment.
private func isChildHitTestCandidate(
  _ box: RenderBoxWrapper, _ fragment: RenderFragmentContainerWrapper?, _ point: LayoutPointWrapper,
  _ source: HitTestSource
) -> Bool {
  if !isChildHitTestCandidate(box, source) {
    return false
  }
  if fragment == nil {
    return true
  }
  let block = { () in
    if let block = box as? RenderBlockWrapper {
      return block
    }
    return box.containingBlock()!
  }()
  return CPtrToInt(block.fragmentAtBlockOffset(blockOffset: point.y)?.id())
    == CPtrToInt(fragment?.id())
}

private func isRenderBlockFlowOrRenderButton(renderElement: RenderElementWrapper) -> Bool {
  // We include isRenderButton in this check because buttons are implemented
  // using flex box but should still support first-line|first-letter.
  // The flex box and specs require that flex box and grid do not support
  // first-line|first-letter, though.
  // FIXME: Remove when buttons are implemented with align-items instead of
  // flex box.
  return renderElement.isRenderBlockFlow() || renderElement.isRenderButton()
}

private func findFirstLetterBlock(start: RenderBlockWrapper) -> RenderBlockWrapper? {
  var firstLetterBlock: RenderBlockWrapper? = start
  while true {
    let canHaveFirstLetterRenderer =
      firstLetterBlock!.style().hasPseudoStyle(pseudo: .FirstLetter)
      && firstLetterBlock!.canHaveGeneratedChildren()
      && isRenderBlockFlowOrRenderButton(renderElement: firstLetterBlock!)
    if canHaveFirstLetterRenderer {
      return firstLetterBlock
    }

    let parentBlock = firstLetterBlock!.parent()
    if firstLetterBlock!.isReplacedOrInlineBlock() || parentBlock == nil
      || CPtrToInt(parentBlock!.firstChild()?.id()) != CPtrToInt(firstLetterBlock!.id())
      || !isRenderBlockFlowOrRenderButton(renderElement: parentBlock!)
    {
      return nil
    }
    firstLetterBlock = parentBlock as! RenderBlockWrapper?
  }
}

private func canComputeFragmentRangeForBox(
  parentBlock: RenderBlockWrapper, childBox: RenderBoxWrapper,
  enclosingFragmentedFlow: RenderFragmentedFlowWrapper?
) -> Bool {
  if enclosingFragmentedFlow == nil {
    return false
  }

  if !enclosingFragmentedFlow!.hasFragments() {
    return false
  }

  if !childBox.canHaveOutsideFragmentRange() {
    return false
  }

  return enclosingFragmentedFlow!.hasCachedFragmentRangeForBox(box: parentBlock)
}

struct TextRunFlags: OptionSet {
  let rawValue: UInt8

  static let DefaultTextRunFlags = TextRunFlags([])
  static let RespectDirection = TextRunFlags(rawValue: 1 << 0)
  static let RespectDirectionOverride = TextRunFlags(rawValue: 1 << 1)
}

// Keyed by the address of the block, see CPtrToInt().
// A Swift dictionary of ListHashSet values gets null type metadata in this build; WeakListHashSet
// matches upstream's SingleThreadWeakListHashSet<RenderInline> and has no conformance requirement.
private typealias ContinuationOutlineTableMap = [UInt: WeakListHashSet<RenderInlineWrapper>]

// Allocated only when some of these fields have non-default values

class RenderBlockRareData {
  var m_paginationStrut = LayoutUnit()
  var m_pageLogicalOffset = LayoutUnit()
  var m_intrinsicBorderForFieldset = LayoutUnit()

  // The outer optional tracks whether the cached value is up to date, matching the
  // std::optional<SingleThreadWeakPtr<RenderFragmentedFlow>> upstream.
  var m_enclosingFragmentedFlow: RenderFragmentedFlowWrapper?? = nil
}

private var continuationOutlineTable = ContinuationOutlineTableMap()

class RenderBlockWrapper: RenderBoxWrapper {
  override init(
    _ type: RenderObjectWrapper.`Type`, _ element: ElementWrapper, _ style: RenderStyleWrapper,
    _ baseTypeFlags: RenderObjectWrapper.TypeFlag,
    _ typeSpecificFlags: RenderObjectWrapper.TypeSpecificFlags =
      RenderObjectWrapper.TypeSpecificFlags()
  ) {
    super.init(type, element, style, baseTypeFlags.union(.IsRenderBlock), typeSpecificFlags)
    assert(isRenderBlock())
  }

  override init(
    _ type: RenderObjectWrapper.`Type`, _ document: Document, _ style: RenderStyleWrapper,
    _ baseTypeFlags: RenderObjectWrapper.TypeFlag,
    _ typeSpecificFlags: RenderObjectWrapper.TypeSpecificFlags =
      RenderObjectWrapper.TypeSpecificFlags()
  ) {
    super.init(type, document, style, baseTypeFlags.union(.IsRenderBlock), typeSpecificFlags)
    assert(isRenderBlock())
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  // These two functions are overridden for inline-block.
  override func lineHeight(
    firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode = .PositionOnContainingLine
  )
    -> LayoutUnit
  {
    assert(isNativeImpl())
    // Inline blocks are replaced elements. Otherwise, just pass off to
    // the base class.  If we're being queried as though we're the root line
    // box, then the fact that we're an inline-block is irrelevant, and we behave
    // just like a block.
    if isReplacedOrInlineBlock() && linePositionMode == .PositionOnContainingLine {
      return super.lineHeight(
        firstLine: firstLine, direction: direction, linePositionMode: linePositionMode)
    }

    let lineStyle = firstLine ? elementFirstLineStyle() : style()
    return LayoutUnit.fromFloatCeil(value: lineStyle.computedLineHeight())
  }

  // These two functions are overridden for inline-block.
  override func baselinePosition(
    baselineType: FontBaseline, firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode = .PositionOnContainingLine
  ) -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(
        value: wk_interop.RenderBoxModelObject_baselinePosition(
          id(), baselineType.rawValue, firstLine, direction.rawValue, linePositionMode.rawValue))
    }
    return blockBaselinePosition(
      baselineType: baselineType, firstLine: firstLine, direction: direction,
      linePositionMode: linePositionMode)
  }

  // RenderBlock::baselinePosition, for subclasses which skip their parents' overrides.
  func blockBaselinePosition(
    baselineType: FontBaseline, firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode = .PositionOnContainingLine
  ) -> LayoutUnit {
    assert(isNativeImpl())
    // Inline blocks are replaced elements. Otherwise, just pass off to
    // the base class.  If we're being queried as though we're the root line
    // box, then the fact that we're an inline-block is irrelevant, and we behave
    // just like a block.
    if isReplacedOrInlineBlock() && linePositionMode == .PositionOnContainingLine {
      // For "leaf" theme objects, let the theme decide what the baseline position is.
      // FIXME: Might be better to have a custom CSS property instead, so that if the theme
      // is turned off, checkboxes/radios will still have decent baselines.
      // FIXME: Need to patch form controls to deal with vertical lines.
      if style().hasUsedAppearance() && !theme().isControlContainer(style().usedAppearance()) {
        return LayoutUnit(value: theme().baselinePosition(self))
      }

      // CSS2.1 states that the baseline of an inline block is the baseline of the last line box in
      // the normal flow.  We make an exception for marquees, since their baselines are meaningless
      // (the content inside them moves).  This matches WinIE as well, which just bottom-aligns them.
      // We also give up on finding a baseline if we have a vertical scrollbar, or if we are scrolled
      // vertically (e.g., an overflow:hidden block that has had scrollTop moved).
      let ignoreBaseline = { () in
        if self.isWritingModeRoot() {
          return true
        }

        guard let scrollableArea = self.layer()?.scrollableArea() else { return false }

        if scrollableArea.marquee() != nil {
          return true
        }

        if direction == .HorizontalLine {
          return scrollableArea.verticalScrollbar() != nil || scrollableArea.scrollOffset().y != 0
        }
        return scrollableArea.horizontalScrollbar() != nil || scrollableArea.scrollOffset().x != 0
      }

      var baselinePos = ignoreBaseline() ? nil : inlineBlockBaseline(direction)

      if isRenderDeprecatedFlexibleBox() {
        // Historically, we did this check for all baselines. But we can't
        // remove this code from deprecated flexbox, because it effectively
        // breaks -webkit-line-clamp, which is used in the wild -- we would
        // calculate the baseline as if -webkit-line-clamp wasn't used.
        // For simplicity, we use this for all uses of deprecated flexbox.
        let bottomOfContent =
          direction == .HorizontalLine
          ? borderTop() + paddingTop() + contentHeight()
          : borderRight() + paddingRight() + contentWidth()
        if baselinePos != nil && baselinePos! > bottomOfContent {
          baselinePos = nil
        }
      }
      if baselinePos != nil {
        return direction == .HorizontalLine
          ? marginTop() + baselinePos! : marginRight() + baselinePos!
      }

      return super.baselinePosition(
        baselineType: baselineType, firstLine: firstLine, direction: direction,
        linePositionMode: linePositionMode)
    }

    let style = firstLine ? firstLineStyle() : style()
    let fontMetrics = style.metricsOfPrimaryFont()
    return LayoutUnit(
      value: (Int32(fontMetrics.intAscent(baselineType: baselineType))
        + (lineHeight(
          firstLine: firstLine, direction: direction, linePositionMode: linePositionMode)
          - fontMetrics.intHeight()) / 2)
        .toInt())
  }

  // FIXME-BLOCKFLOW: Remove virtualizaion when all callers have moved to RenderBlockFlow
  func deleteLines() {
    assert(isNativeImpl())
    document().existingAXObjectCache()?.deferRecomputeIsIgnored(element())
  }

  func layoutBlock(
    relayoutChildren: Bool, pageLogicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) { fatalError("Not reached") }

  func insertPositionedObject(positioned: RenderBoxWrapper) {
    if !isNativeImpl() {
      wk_interop.RenderBlock_insertPositionedObject(id(), wkRenderObject(positioned)!)
      return
    }
    assert(!isAnonymousBlock())

    positioned.clearOverridingContainingBlockContentSize()

    if positioned.isRenderFragmentedFlow() {
      return
    }
    // FIXME: Find out if we can do this as part of positioned.setChildNeedsLayout(MarkOnlyThis)
    if positioned.needsLayout() {
      // We should turn this bit on only while in layout.
      assert(posChildNeedsLayout() || view().frameView().layoutContext().isInLayout())
      setPosChildNeedsLayoutBit(b: true)
    }
    positionedDescendantsMap.addDescendant(containingBlock: self, positionedDescendant: positioned)
  }

  static func removePositionedObject(rendererToRemove: RenderBoxWrapper) {
    positionedDescendantsMap.removeDescendant(positionedDescendant: rendererToRemove)
  }

  func removePositionedObjects(
    newContainingBlockCandidate: RenderBlockWrapper?,
    containingBlockState: ContainingBlockState = .SameContainingBlock
  ) {
    assert(isNativeImpl())
    let positionedDescendants = positionedObjects()
    if positionedDescendants == nil {
      return
    }

    var renderersToRemove: [RenderBoxWrapper] = []
    for renderer in positionedDescendants! {
      if newContainingBlockCandidate != nil
        && !renderer.isDescendantOf(ancestor: newContainingBlockCandidate!)
      {
        continue
      }
      renderersToRemove.append(renderer)
      if containingBlockState == .NewContainingBlock {
        renderer.setChildNeedsLayout(markParents: .MarkOnlyThis)
        if renderer.needsPreferredWidthsRecalculation() {
          renderer.setPreferredLogicalWidthsDirty(shouldBeDirty: true, markParents: .MarkOnlyThis)
        }
      }
      // It is the parent block's job to add positioned children to positioned objects list of its containing block.
      // Dirty the parent to ensure this happens. We also need to make sure the new containing block is dirty as well so
      // that it gets to these new positioned objects.
      var parent = renderer.parent()
      while parent != nil && !(parent is RenderBlockWrapper) {
        parent = parent!.parent()
      }
      if parent != nil {
        parent!.setChildNeedsLayout()
      }

      if renderer.isFixedPositioned() {
        view().setNeedsLayout()
      } else {
        var newContainingBlock = containingBlock()
        // During style change, at this point the renderer's containing block is still "this" renderer, and "this" renderer is still positioned.
        // FIXME: During subtree moving, this is mostly invalid but either the subtree is detached (we don't even get here) or renderers
        // are already marked dirty.
        while newContainingBlock != nil
          && !newContainingBlock!.canContainAbsolutelyPositionedObjects()
        {
          newContainingBlock = newContainingBlock!.containingBlock()
        }
        if newContainingBlock != nil {
          newContainingBlock!.setNeedsLayout()
        }
      }
    }
    for renderer in renderersToRemove {
      RenderBlockWrapper.removePositionedObject(rendererToRemove: renderer)
    }
  }

  func positionedObjects() -> TrackedRendererListHashSet? {
    assert(isNativeImpl())
    return positionedDescendantsMap.positionedRenderers(self)
  }

  func hasPositionedObjects() -> Bool {
    assert(isNativeImpl())
    guard let objects = positionedObjects() else { return false }
    return !objects.isEmptyIgnoringNullReferences()
  }

  func addPercentHeightDescendant(descendant: RenderBoxWrapper) {
    assert(isNativeImpl())
    insertIntoTrackedRendererMaps(self, descendant)
  }

  static func removePercentHeightDescendant(descendant: RenderBoxWrapper) {
    removeFromTrackedRendererMaps(CPtrToInt(wkRenderObject(descendant)))
  }

  func percentHeightDescendants() -> TrackedRendererListHashSet? {
    assert(isNativeImpl())
    return percentHeightDescendantsMap?.get(self, nil)
  }

  func hasPercentHeightDescendants() -> Bool {
    assert(isNativeImpl())
    guard let objects = percentHeightDescendants() else { return false }
    return !objects.isEmptyIgnoringNullReferences()
  }

  static func hasPercentHeightContainerMap() -> Bool { return percentHeightContainerMap != nil }

  static func hasPercentHeightDescendant(descendant: RenderBoxWrapper) -> Bool {
    // We don't null check percentHeightContainerMap since the caller
    // already ensures this and we need to call this function on every
    // descendant in clearPercentHeightDescendantsFrom().
    return percentHeightContainerMap![CPtrToInt(wkRenderObject(descendant))] != nil
  }

  static func clearPercentHeightDescendantsFrom(parent: RenderBoxWrapper) {
    assert(percentHeightContainerMap != nil)
    var child = parent.firstChild()
    while child != nil {
      if let box = child as? RenderBoxWrapper, hasPercentHeightDescendant(descendant: box) {
        removePercentHeightDescendant(descendant: box)
      }
      child = child!.nextInPreOrder(stayWithin: parent)
    }
  }

  static func removePercentHeightDescendantIfNeeded(descendant: RenderBoxWrapper) {
    // We query the map directly, rather than looking at style's
    // logicalHeight()/logicalMinHeight()/logicalMaxHeight() since those
    // can change with writing mode/directional changes.
    if !hasPercentHeightContainerMap() {
      return
    }

    if !hasPercentHeightDescendant(descendant: descendant) {
      return
    }

    removePercentHeightDescendant(descendant: descendant)
  }

  func isContainingBlockAncestorFor(renderer: RenderObjectWrapper) -> Bool {
    assert(isNativeImpl())
    var ancestor = renderer.containingBlock()
    while ancestor != nil {
      if CPtrToInt(ancestor!.id()) == CPtrToInt(id()) {
        return true
      }
      ancestor = ancestor!.containingBlock()
    }
    return false
  }

  func setHasMarginBeforeQuirk(b: Bool) {
    if !isNativeImpl() {
      RenderBlock_setHasMarginBeforeQuirk(id(), b)
      return
    }
    renderBlockHasMarginBeforeQuirk = b
  }

  func setHasMarginAfterQuirk(b: Bool) {
    if !isNativeImpl() {
      RenderBlock_setHasMarginAfterQuirk(id(), b)
      return
    }
    renderBlockHasMarginAfterQuirk = b
  }

  func setShouldForceRelayoutChildren(b: Bool) {
    assert(isNativeImpl())
    renderBlockShouldForceRelayoutChildren = b
  }

  func hasMarginBeforeQuirk() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderBlock_hasMarginBeforeQuirk(id())
    }
    return renderBlockHasMarginBeforeQuirk
  }

  func hasMarginAfterQuirk() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderBlock_hasMarginAfterQuirk(id())
    }
    return renderBlockHasMarginAfterQuirk
  }

  private func hasBorderOrPaddingLogicalWidthChanged() -> Bool {
    assert(isNativeImpl())
    return renderBlockShouldForceRelayoutChildren
  }

  func hasMarginBeforeQuirk(child: RenderBoxWrapper) -> Bool {
    assert(isNativeImpl())
    // If the child has the same directionality as we do, then we can just return its
    // margin quirk.
    if !child.isWritingModeRoot() {
      if let childBlock = child as? RenderBlockWrapper {
        return childBlock.hasMarginBeforeQuirk()
      }
      return child.style().marginBefore().hasQuirk()
    }

    // The child has a different directionality. If the child is parallel, then it's just
    // flipped relative to us. We can use the opposite edge.
    if child.isHorizontalWritingMode() == isHorizontalWritingMode() {
      if let childBlock = child as? RenderBlockWrapper {
        return childBlock.hasMarginAfterQuirk()
      }
      return child.style().marginAfter().hasQuirk()
    }

    // The child is perpendicular to us and box sides are never quirky in html.css, and we don't really care about
    // whether or not authors specified quirky ems, since they're an implementation detail.
    return false
  }

  func hasMarginAfterQuirk(child: RenderBoxWrapper) -> Bool {
    assert(isNativeImpl())
    // If the child has the same directionality as we do, then we can just return its
    // margin quirk.
    if !child.isWritingModeRoot() {
      if let childBlock = child as? RenderBlockWrapper {
        return childBlock.hasMarginAfterQuirk()
      }
      return child.style().marginAfter().hasQuirk()
    }

    // The child has a different directionality. If the child is parallel, then it's just
    // flipped relative to us. We can use the opposite edge.
    if child.isHorizontalWritingMode() == isHorizontalWritingMode() {
      if let childBlock = child as? RenderBlockWrapper {
        return childBlock.hasMarginBeforeQuirk()
      }
      return child.style().marginBefore().hasQuirk()
    }

    // The child is perpendicular to us and box sides are never quirky in html.css, and we don't really care about
    // whether or not authors specified quirky ems, since they're an implementation detail.
    return false
  }

  func markPositionedObjectsForLayout() {
    assert(isNativeImpl())
    guard let positionedDescendants = positionedObjects() else { return }

    for descendant in positionedDescendants {
      descendant.setChildNeedsLayout()
    }
  }

  override func markForPaginationRelayoutIfNeeded() {
    if !isNativeImpl() {
      wk_interop.RenderBlock_markForPaginationRelayoutIfNeeded(id())
      return
    }
    let layoutState = view().frameView().layoutContext().layoutState()
    if needsLayout() || layoutState == nil || !layoutState!.isPaginated() {
      return
    }

    if layoutState!.pageLogicalHeightChanged()
      || (layoutState!.pageLogicalHeight().bool()
        && layoutState!.pageLogicalOffset(child: self, childLogicalOffset: logicalTop())
          != pageLogicalOffset())
    {
      setChildNeedsLayout(markParents: .MarkOnlyThis)
    }
  }

  // FIXME-BLOCKFLOW: Remove virtualizaion when all of the line layout code has been moved out of RenderBlock
  func containsFloats() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderBlock_containsFloats(id())
    }
    return false
  }

  // Versions that can compute line offsets with the fragment and page offset passed in. Used for speed to avoid having to
  // compute the fragment all over again when you already know it.
  func availableLogicalWidthForLineInFragment(
    position: LayoutUnit, fragment: RenderFragmentContainerWrapper?,
    logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return max(
      LayoutUnit(value: 0),
      logicalRightOffsetForLineInFragment(position, fragment, logicalHeight)
        - logicalLeftOffsetForLineInFragment(position, fragment, logicalHeight))
  }

  private func logicalRightOffsetForLineInFragment(
    _ position: LayoutUnit, _ fragment: RenderFragmentContainerWrapper?,
    _ logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return adjustLogicalRightOffsetForLine(
      logicalRightFloatOffsetForLine(
        position, logicalRightOffsetForContent(fragment), logicalHeight))
  }

  private func logicalLeftOffsetForLineInFragment(
    _ position: LayoutUnit, _ fragment: RenderFragmentContainerWrapper?,
    _ logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return adjustLogicalLeftOffsetForLine(
      logicalLeftFloatOffsetForLine(position, logicalLeftOffsetForContent(fragment), logicalHeight))
  }

  func startOffsetForLineInFragment(
    position: LayoutUnit, fragment: RenderFragmentContainerWrapper?,
    logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return style().isLeftToRightDirection()
      ? logicalLeftOffsetForLineInFragment(position, fragment, logicalHeight)
      : logicalWidth() - logicalRightOffsetForLineInFragment(position, fragment, logicalHeight)
  }

  func endOffsetForLineInFragment(
    position: LayoutUnit, fragment: RenderFragmentContainerWrapper?,
    logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return !style().isLeftToRightDirection()
      ? logicalLeftOffsetForLineInFragment(position, fragment, logicalHeight)
      : logicalWidth() - logicalRightOffsetForLineInFragment(position, fragment, logicalHeight)
  }

  func availableLogicalWidthForLine(
    position: LayoutUnit, logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return availableLogicalWidthForLineInFragment(
      position: position, fragment: fragmentAtBlockOffset(blockOffset: position),
      logicalHeight: logicalHeight)
  }

  func logicalRightOffsetForLine(
    position: LayoutUnit, logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return adjustLogicalRightOffsetForLine(
      logicalRightFloatOffsetForLine(
        position, logicalRightOffsetForContent(blockOffset: position), logicalHeight))
  }

  func logicalLeftOffsetForLine(
    position: LayoutUnit, logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return adjustLogicalLeftOffsetForLine(
      logicalLeftFloatOffsetForLine(
        position, logicalLeftOffsetForContent(blockOffset: position), logicalHeight))
  }

  // FIXME-BLOCKFLOW: Remove virtualizaion when all callers have moved to RenderBlockFlow
  func logicalRightFloatOffsetForLine(
    _ position: LayoutUnit, _ fixedOffset: LayoutUnit, _ logicalHeight: LayoutUnit
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return fixedOffset
  }

  // FIXME-BLOCKFLOW: Remove virtualizaion when all callers have moved to RenderBlockFlow
  func logicalLeftFloatOffsetForLine(
    _ position: LayoutUnit, _ fixedOffset: LayoutUnit, _ logicalHeight: LayoutUnit
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return fixedOffset
  }

  func startOffsetForLine(
    position: LayoutUnit, logicalHeight: LayoutUnit = LayoutUnit(value: UInt64(0))
  ) -> LayoutUnit {
    assert(isNativeImpl())
    return style().isLeftToRightDirection()
      ? logicalLeftOffsetForLine(position: position, logicalHeight: logicalHeight)
      : logicalWidth() - logicalRightOffsetForLine(position: position, logicalHeight: logicalHeight)
  }

  func blockPositionForPoint(
    _ point: LayoutPointWrapper, _ source: HitTestSource,
    _ fragment: RenderFragmentContainerWrapper?
  ) -> VisiblePosition {
    assert(isNativeImpl())
    if isRenderTable() {
      return super.positionForPoint(point, source, fragment)
    }

    if isReplacedOrInlineBlock() {
      // FIXME: This seems wrong when the object's writing-mode doesn't match the line's writing-mode.
      let pointLogicalLeft = isHorizontalWritingMode() ? point.x : point.y
      let pointLogicalTop = isHorizontalWritingMode() ? point.y : point.x

      if pointLogicalTop < Int32(0) {
        return createVisiblePosition(caretMinOffset(), .Downstream)
      }
      if pointLogicalLeft >= logicalWidth() {
        return createVisiblePosition(caretMaxOffset(), .Downstream)
      }
      if pointLogicalTop < Int32(0) {
        return createVisiblePosition(caretMinOffset(), .Downstream)
      }
      if pointLogicalTop >= logicalHeight() {
        return createVisiblePosition(caretMaxOffset(), .Downstream)
      }
    }
    if isFlexibleBoxIncludingDeprecated() || isRenderGrid() {
      return super.positionForPoint(point, source, fragment)
    }

    var pointInContents = point
    offsetForContents(&pointInContents)
    var pointInLogicalContents = pointInContents
    if !isHorizontalWritingMode() {
      pointInLogicalContents = pointInLogicalContents.transposedPoint()
    }

    if childrenInline() {
      return positionForPointWithInlineChildren(pointInLogicalContents, source, fragment)
    }

    var lastCandidateBox = lastChildBox()

    var fragment = fragment
    if fragment == nil {
      fragment = fragmentAtBlockOffset(blockOffset: pointInLogicalContents.y)
    }

    while lastCandidateBox != nil
      && !isChildHitTestCandidate(lastCandidateBox!, fragment, pointInLogicalContents, source)
    {
      lastCandidateBox = lastCandidateBox!.previousSiblingBox()
    }

    let blocksAreFlipped = style().isFlippedBlocksWritingMode()
    if lastCandidateBox != nil {
      if pointInLogicalContents.y > logicalTopForChild(child: lastCandidateBox!)
        || (!blocksAreFlipped
          && pointInLogicalContents.y == logicalTopForChild(child: lastCandidateBox!))
      {
        return positionForPointRespectingEditingBoundaries(
          self, lastCandidateBox!, pointInContents, source)
      }

      var childBox = firstChildBox()
      while childBox != nil {
        if !isChildHitTestCandidate(childBox!, fragment, pointInLogicalContents, source) {
          childBox = childBox!.nextSiblingBox()
          continue
        }
        var childLogicalBottom =
          logicalTopForChild(child: childBox!) + logicalHeightForChild(child: childBox!)
        if let blockFlow = childBox as? RenderBlockFlowWrapper {
          childLogicalBottom = max(childLogicalBottom, blockFlow.lowestFloatLogicalBottom())
        }
        // We hit child if our click is above the bottom of its padding box (like IE6/7 and FF3).
        if pointInLogicalContents.y < childLogicalBottom
          || (blocksAreFlipped && pointInLogicalContents.y == childLogicalBottom)
        {
          return positionForPointRespectingEditingBoundaries(
            self, childBox!, pointInContents, source)
        }
        childBox = childBox!.nextSiblingBox()
      }
    }

    // We only get here if there are no hit test candidate children below the click.
    return super.positionForPoint(point, source, fragment)
  }

  override func positionForPoint(
    _ point: LayoutPointWrapper, _ source: HitTestSource,
    _ fragment: RenderFragmentContainerWrapper?
  ) -> VisiblePosition {
    assert(isNativeImpl())
    return blockPositionForPoint(point, source, fragment)
  }

  func isSelectionRoot() -> Bool {
    assert(isNativeImpl())
    if isPseudoElement() {
      return false
    }
    assert(element() != nil || isAnonymous())

    // FIXME: Eventually tables should have to learn how to fill gaps between cells, at least in simple non-spanning cases.
    if isRenderTable() {
      return false
    }

    if isBody() || isDocumentElementRenderer() || hasNonVisibleOverflow()
      || isPositioned() || isFloating()
      || isRenderTableCell() || isInlineBlockOrInlineTable()
      || isTransformed() || hasReflection() || hasMask() || isWritingModeRoot()
      || isRenderFragmentedFlow() || style().columnSpan() == .All
      || isFlexItemIncludingDeprecated() || isGridItem()
    {
      return true
    }

    if let startElement = view().selection().start()?.node(),
      CPtrToInt(startElement.p) == CPtrToInt(element()?.p)
    {
      return true
    }

    return false
  }

  func addContinuationWithOutline(flow: RenderInlineWrapper) {
    assert(isNativeImpl())
    // We can't make this work if the inline is in a layer.  We'll just rely on the broken
    // way of painting.
    assert(flow.layer() == nil && !flow.isContinuation())

    let key = CPtrToInt(id())
    let continuations =
      continuationOutlineTable[key] ?? WeakListHashSet<RenderInlineWrapper>()
    continuationOutlineTable[key] = continuations
    _ = continuations.add(value: flow)
  }

  func createAnonymousBlock(display: DisplayType = .Block) -> RenderBlockWrapper {
    assert(isNativeImpl())
    return createAnonymousBlockWithStyleAndDisplay(
      document: document(), style: style(), display: display)!
  }

  override func createAnonymousBoxWithSameTypeAs(renderer: RenderBoxWrapper) -> RenderBoxWrapper? {
    assert(isNativeImpl())
    return createAnonymousBlockWithStyleAndDisplay(
      document: document(), style: renderer.style(), display: style().display())
  }

  private static func constructTextRun(
    _ stringView: StringWrapperView, _ style: RenderStyleWrapper,
    _ expansion: ExpansionBehaviorWrapper = ExpansionBehaviorWrapper.defaultBehavior(),
    _ flags: TextRunFlags = .DefaultTextRunFlags
  ) -> TextRunWrapper {
    var textDirection: TextDirection = .LTR
    var directionalOverride = style.rtlOrdering() == .Visual
    if flags != .DefaultTextRunFlags {
      if flags.contains(.RespectDirection) {
        textDirection = style.direction()
      }
      if flags.contains(.RespectDirectionOverride) {
        directionalOverride = directionalOverride || isOverride(style.unicodeBidi())
      }
    }

    // TODO(asuhan): support text security on Cocoa platforms.
    let updatedString = stringView.toStringWithoutCopying()
    return TextRunWrapper(
      text: updatedString, xpos: 0, expansion: 0, expansionBehavior: expansion,
      direction: textDirection, directionalOverride: directionalOverride)
  }

  static func constructTextRun(
    _ string: StringWrapper, _ style: RenderStyleWrapper,
    _ expansion: ExpansionBehaviorWrapper = ExpansionBehaviorWrapper.defaultBehavior(),
    _ flags: TextRunFlags = .DefaultTextRunFlags
  ) -> TextRunWrapper {
    return constructTextRun(StringWrapperView(s: string), style, expansion, flags)
  }

  static func constructTextRun(
    text: RenderTextWrapper, offset: UInt32, length: UInt32, _ style: RenderStyleWrapper,
    _ expansion: ExpansionBehaviorWrapper = ExpansionBehaviorWrapper.defaultBehavior()
  ) -> TextRunWrapper {
    let stop = offset + length
    assert(stop <= text.text().length())
    return constructTextRun(text.stringView(offset, stop), style, expansion)
  }

  static func constructTextRun(
    _ characters: CharSpanWrapper<UChar>, _ style: RenderStyleWrapper,
    _ expansion: ExpansionBehaviorWrapper = ExpansionBehaviorWrapper.defaultBehavior()
  ) -> TextRunWrapper {
    return constructTextRun(StringWrapperView(characters: characters), style, expansion)
  }

  func paginationStrut() -> LayoutUnit {
    assert(isNativeImpl())
    return getBlockRareData()?.m_paginationStrut ?? LayoutUnit(value: UInt64(0))
  }

  func setPaginationStrut(strut: LayoutUnit) {
    assert(isNativeImpl())
    var rareData = getBlockRareData()
    if rareData == nil {
      if !strut.bool() {
        return
      }
      rareData = ensureBlockRareData()
    }
    rareData!.m_paginationStrut = strut
  }

  // The page logical offset is the object's offset from the top of the page in the page progression
  // direction (so an x-offset in vertical text and a y-offset for horizontal text).
  func pageLogicalOffset() -> LayoutUnit {
    assert(isNativeImpl())
    return getBlockRareData()?.m_pageLogicalOffset ?? LayoutUnit(value: UInt64(0))
  }

  // The page logical offset is the object's offset from the top of the page in the page progression
  // direction (so an x-offset in vertical text and a y-offset for horizontal text).
  func setPageLogicalOffset(logicalOffset: LayoutUnit) {
    assert(isNativeImpl())
    var rareData = getBlockRareData()
    if rareData == nil {
      if !logicalOffset.bool() {
        return
      }
      rareData = ensureBlockRareData()
    }
    rareData!.m_pageLogicalOffset = logicalOffset
  }

  // Fieldset legends that are taller than the fieldset border add in intrinsic border
  // in order to ensure that content gets properly pushed down across all layout systems
  // (flexbox, block, etc.)
  func intrinsicBorderForFieldset() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(value: wk_interop.RenderBlock_intrinsicBorderForFieldset(id()))
    }
    return getBlockRareData()?.m_intrinsicBorderForFieldset ?? LayoutUnit(value: UInt64(0))
  }

  private func setIntrinsicBorderForFieldset(padding: LayoutUnit) {
    assert(isNativeImpl())
    var rareData = getBlockRareData()
    if rareData == nil {
      if !padding.bool() {
        return
      }
      rareData = ensureBlockRareData()
    }
    rareData!.m_intrinsicBorderForFieldset = padding
  }

  override func paintRectToClipOutFromBorder(paintRect: LayoutRectWrapper) -> LayoutRectWrapper {
    assert(isNativeImpl())
    let clipRect = LayoutRectWrapper()
    if !isFieldset() || isSkippedContentRootForRenderElement() {
      return clipRect
    }
    guard let legend = findFieldsetLegend() else { return clipRect }

    let borderExtent = boxBorderBefore()
    if style().isHorizontalWritingMode() {
      return LayoutRectWrapper(
        x: paintRect.x() + legend.x(),
        y: style().blockFlowDirection() == .TopToBottom
          ? paintRect.y() : paintRect.y() + paintRect.height() - borderExtent,
        width: legend.width(), height: borderExtent)
    }
    return LayoutRectWrapper(
      x: style().blockFlowDirection() == .LeftToRight
        ? paintRect.x() : paintRect.x() + paintRect.width() - borderExtent,
      y: paintRect.y() + legend.y(),
      width: borderExtent, height: legend.height())
  }

  override func borderWidths() -> RectEdges<LayoutUnit> {
    assert(isNativeImpl())
    if !intrinsicBorderForFieldset().bool() {
      return super.borderWidths()
    }
    return RectEdges<LayoutUnit>(
      top: borderTop(), right: borderRight(), bottom: borderBottom(), left: borderLeft())
  }

  override func borderTop() -> LayoutUnit {
    assert(isNativeImpl())
    if style().blockFlowDirection() != .TopToBottom || !intrinsicBorderForFieldset().bool() {
      return super.borderTop()
    }
    return super.borderTop() + intrinsicBorderForFieldset()
  }

  override func borderBottom() -> LayoutUnit {
    assert(isNativeImpl())
    if style().blockFlowDirection() != .BottomToTop || !intrinsicBorderForFieldset().bool() {
      return super.borderBottom()
    }
    return super.borderBottom() + intrinsicBorderForFieldset()
  }

  override func borderLeft() -> LayoutUnit {
    assert(isNativeImpl())
    if style().blockFlowDirection() != .LeftToRight || !intrinsicBorderForFieldset().bool() {
      return super.borderLeft()
    }
    return super.borderLeft() + intrinsicBorderForFieldset()
  }

  override func borderRight() -> LayoutUnit {
    assert(isNativeImpl())
    if style().blockFlowDirection() != .RightToLeft || !intrinsicBorderForFieldset().bool() {
      return super.borderRight()
    }
    return super.borderRight() + intrinsicBorderForFieldset()
  }

  override func borderBefore() -> LayoutUnit {
    assert(isNativeImpl())
    return boxBorderBefore() + intrinsicBorderForFieldset()
  }

  override func adjustBorderBoxLogicalHeightForBoxSizing(height: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    // FIXME: We're doing this to match other browsers even though it's questionable.
    // Shouldn't height:100px mean the fieldset content gets 100px of height even if the
    // resulting fieldset becomes much taller because of the legend?
    let bordersPlusPadding = borderAndPaddingLogicalHeight()
    if style().boxSizing() == .ContentBox {
      return height + bordersPlusPadding - intrinsicBorderForFieldset()
    }
    return max(height, bordersPlusPadding)
  }

  override func adjustContentBoxLogicalHeightForBoxSizing(height: LayoutUnit?) -> LayoutUnit {
    assert(isNativeImpl())
    // FIXME: We're doing this to match other browsers even though it's questionable.
    // Shouldn't height:100px mean the fieldset content gets 100px of height even if the
    // resulting fieldset becomes much taller because of the legend?
    if height == nil {
      return LayoutUnit(value: 0)
    }
    var result = height!
    if style().boxSizing() == .BorderBox {
      result -= borderAndPaddingLogicalHeight()
    } else {
      result -= intrinsicBorderForFieldset()
    }
    return max(LayoutUnit(value: UInt64(0)), result)
  }

  override func adjustIntrinsicLogicalHeightForBoxSizing(height: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    if style().boxSizing() == .BorderBox {
      return height + borderAndPaddingLogicalHeight()
    }
    return height + intrinsicBorderForFieldset()
  }

  func paintExcludedChildrenInBorder(
    paintInfo: inout PaintInfoWrapper, paintOffset: LayoutPointWrapper
  ) {
    assert(isNativeImpl())
    if !isFieldset() || isSkippedContentRootForRenderElement() {
      return
    }

    if let box = findFieldsetLegend() {
      if !box.isExcludedFromNormalLayout() || box.hasSelfPaintingLayerModelObject() {
        return
      }

      let childPoint = flipForWritingModeForChild(child: box, point: paintOffset)
      box.paintAsInlineBlock(paintInfo: &paintInfo, childPoint: childPoint)
    }
  }

  // Accessors for logical width/height and margins in the containing block's block-flow direction.
  enum ApplyLayoutDeltaMode {
    case ApplyLayoutDelta
    case DoNotApplyLayoutDelta
  }

  func logicalWidthForChild(child: RenderBoxWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return isHorizontalWritingMode() ? child.width() : child.height()
  }

  func logicalHeightForChild(child: RenderBoxWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return isHorizontalWritingMode() ? child.height() : child.width()
  }

  func logicalTopForChild(child: RenderBoxWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return isHorizontalWritingMode() ? child.y() : child.x()
  }

  private func logicalLeftForChild(child: RenderBoxWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return isHorizontalWritingMode() ? child.x() : child.y()
  }

  func setLogicalLeftForChild(
    child: RenderBoxWrapper, logicalLeft: LayoutUnit,
    applyDelta: ApplyLayoutDeltaMode = .DoNotApplyLayoutDelta
  ) {
    assert(isNativeImpl())
    let zero = LayoutUnit(value: UInt64(0))
    if isHorizontalWritingMode() {
      if applyDelta == .ApplyLayoutDelta {
        view().frameView().layoutContext().addLayoutDelta(
          delta: LayoutSizeWrapper(width: child.x() - logicalLeft, height: zero))
      }
      child.setX(x: logicalLeft)
    } else {
      if applyDelta == .ApplyLayoutDelta {
        view().frameView().layoutContext().addLayoutDelta(
          delta: LayoutSizeWrapper(width: zero, height: child.y() - logicalLeft))
      }
      child.setY(y: logicalLeft)
    }
  }

  func setLogicalTopForChild(
    child: RenderBoxWrapper, logicalTop: LayoutUnit,
    applyDelta: ApplyLayoutDeltaMode = .DoNotApplyLayoutDelta
  ) {
    assert(isNativeImpl())
    let zero = LayoutUnit(value: UInt64(0))
    if isHorizontalWritingMode() {
      if applyDelta == .ApplyLayoutDelta {
        view().frameView().layoutContext().addLayoutDelta(
          delta: LayoutSizeWrapper(width: zero, height: child.y() - logicalTop))
      }
      child.setY(y: logicalTop)
    } else {
      if applyDelta == .ApplyLayoutDelta {
        view().frameView().layoutContext().addLayoutDelta(
          delta: LayoutSizeWrapper(width: child.x() - logicalTop, height: zero))
      }
      child.setX(x: logicalTop)
    }
  }

  func marginBeforeForChild(child: RenderBoxModelObjectWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return child.marginBefore(otherStyle: style())
  }

  func marginAfterForChild(child: RenderBoxModelObjectWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return child.marginAfter(otherStyle: style())
  }

  func marginStartForChild(child: RenderBoxModelObjectWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return child.marginStart(otherStyle: style())
  }

  func marginEndForChild(child: RenderBoxModelObjectWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    return child.marginEnd(otherStyle: style())
  }

  private func setMarginStartForChild(child: RenderBoxWrapper, value: LayoutUnit) {
    assert(isNativeImpl())
    child.setMarginStart(value: value, overrideStyle: style())
  }

  private func setMarginEndForChild(child: RenderBoxWrapper, value: LayoutUnit) {
    assert(isNativeImpl())
    child.setMarginEnd(value: value, overrideStyle: style())
  }

  func setMarginBeforeForChild(child: RenderBoxWrapper, value: LayoutUnit) {
    if !isNativeImpl() {
      wk_interop.RenderBlock_setMarginBeforeForChild(id(), wkRenderObject(child), value.rawValue())
      return
    }
    child.setMarginBefore(value: value, overrideStyle: style())
  }

  func setMarginAfterForChild(child: RenderBoxWrapper, value: LayoutUnit) {
    if !isNativeImpl() {
      wk_interop.RenderBlock_setMarginAfterForChild(id(), wkRenderObject(child), value.rawValue())
      return
    }
    child.setMarginAfter(value: value, overrideStyle: style())
  }

  func setTrimmedMarginForChild(child: RenderBoxWrapper, marginTrimType: MarginTrimType) {
    assert(isNativeImpl())
    let zero = LayoutUnit(value: UInt64(0))
    switch marginTrimType {
    case .BlockStart:
      setMarginBeforeForChild(child: child, value: zero)
      child.markMarginAsTrimmed(newTrimmedMargin: .BlockStart)
    case .BlockEnd:
      setMarginAfterForChild(child: child, value: zero)
      child.markMarginAsTrimmed(newTrimmedMargin: .BlockEnd)
    case .InlineStart:
      setMarginStartForChild(child: child, value: zero)
      child.markMarginAsTrimmed(newTrimmedMargin: .InlineStart)
    case .InlineEnd:
      setMarginEndForChild(child: child, value: zero)
      child.markMarginAsTrimmed(newTrimmedMargin: .InlineEnd)
    default:
      fatalError("Not implemented yet")
    }
  }

  struct FirstLetterRenderObjects {
    let firstLetter: RenderObjectWrapper?
    let firstLetterContainer: RenderElementWrapper?
  }

  func getFirstLetter(skipObject: RenderObjectWrapper? = nil) -> FirstLetterRenderObjects {
    assert(isNativeImpl())
    var firstLetter: RenderObjectWrapper? = nil
    var firstLetterContainer: RenderElementWrapper? = nil

    // Don't recur
    if style().pseudoElementType() == .FirstLetter {
      return FirstLetterRenderObjects(
        firstLetter: firstLetter, firstLetterContainer: firstLetterContainer)
    }

    // FIXME: We need to destroy the first-letter object if it is no longer the first child. Need to find
    // an efficient way to check for that situation though before implementing anything.
    firstLetterContainer = findFirstLetterBlock(start: self)
    if firstLetterContainer == nil {
      return FirstLetterRenderObjects(
        firstLetter: firstLetter, firstLetterContainer: firstLetterContainer)
    }

    // Drill into inlines looking for our first text descendant.
    firstLetter = firstLetterContainer!.firstChild()
    while firstLetter != nil {
      if firstLetter is RenderTextWrapper {
        if CPtrToInt(firstLetter!.id()) == CPtrToInt(skipObject?.id()) {
          firstLetter = firstLetter!.nextSibling()
          continue
        }

        break
      }

      let current = firstLetter as! RenderElementWrapper
      if current is RenderListMarkerWrapper {
        firstLetter = current.nextSibling()
      } else if current.isFloatingOrOutOfFlowPositioned() {
        if current.style().pseudoElementType() == .FirstLetter {
          firstLetter = current.firstChild()
          break
        }
        firstLetter = current.nextSibling()
      } else if current.isReplacedOrInlineBlock() || current is RenderButtonWrapper
        || current is RenderMenuListWrapper
      {
        break
      } else if current.isFlexibleBoxIncludingDeprecated() || current.isRenderGrid() {
        firstLetter = current.nextSibling()
      } else if current.style().hasPseudoStyle(pseudo: .FirstLetter)
        && current.canHaveGeneratedChildren()
      {
        // We found a lower-level node with first-letter, which supersedes the higher-level style
        firstLetterContainer = current
        firstLetter = current.firstChild()
      } else {
        firstLetter = current.firstChild()
      }
    }

    if firstLetter == nil {
      firstLetterContainer = nil
    }

    return FirstLetterRenderObjects(
      firstLetter: firstLetter, firstLetterContainer: firstLetterContainer)
  }

  private func logicalLeftOffsetForContent(_ fragment: RenderFragmentContainerWrapper?)
    -> LayoutUnit
  {
    assert(isNativeImpl())
    var logicalLeftOffset =
      style().isHorizontalWritingMode() ? borderLeft() + paddingLeft() : borderTop() + paddingTop()
    if shouldPlaceVerticalScrollbarOnLeftForLayerModelObject() && isHorizontalWritingMode() {
      logicalLeftOffset += verticalScrollbarWidth()
    }
    if fragment == nil {
      return logicalLeftOffset
    }
    let boxRect = borderBoxRectInFragment(fragment: fragment)
    return logicalLeftOffset + (isHorizontalWritingMode() ? boxRect.x() : boxRect.y())
  }

  private func logicalRightOffsetForContent(_ fragment: RenderFragmentContainerWrapper?)
    -> LayoutUnit
  {
    assert(isNativeImpl())
    var logicalRightOffset =
      style().isHorizontalWritingMode() ? borderLeft() + paddingLeft() : borderTop() + paddingTop()
    if shouldPlaceVerticalScrollbarOnLeftForLayerModelObject() && isHorizontalWritingMode() {
      logicalRightOffset += verticalScrollbarWidth()
    }
    logicalRightOffset += availableLogicalWidth()
    if fragment == nil {
      return logicalRightOffset
    }
    let boxRect = borderBoxRectInFragment(fragment: fragment)
    return logicalRightOffset
      - (logicalWidth() - (isHorizontalWritingMode() ? boxRect.maxX() : boxRect.maxY()))
  }

  func availableLogicalWidthForContent(_ fragment: RenderFragmentContainerWrapper?) -> LayoutUnit {
    assert(isNativeImpl())
    return max(
      LayoutUnit(value: 0),
      logicalRightOffsetForContent(fragment) - logicalLeftOffsetForContent(fragment))
  }

  func startOffsetForContent(fragment: RenderFragmentContainerWrapper?) -> LayoutUnit {
    assert(isNativeImpl())
    return style().isLeftToRightDirection()
      ? logicalLeftOffsetForContent(fragment)
      : logicalWidth() - logicalRightOffsetForContent(fragment)
  }

  func endOffsetForContent(fragment: RenderFragmentContainerWrapper?) -> LayoutUnit {
    assert(isNativeImpl())
    return !style().isLeftToRightDirection()
      ? logicalLeftOffsetForContent(fragment)
      : logicalWidth() - logicalRightOffsetForContent(fragment)
  }

  func logicalLeftOffsetForContent(blockOffset: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    return logicalLeftOffsetForContent(fragmentAtBlockOffset(blockOffset: blockOffset))
  }

  func logicalRightOffsetForContent(blockOffset: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    return logicalRightOffsetForContent(fragmentAtBlockOffset(blockOffset: blockOffset))
  }

  func startOffsetForContent(blockOffset: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    return startOffsetForContent(fragment: fragmentAtBlockOffset(blockOffset: blockOffset))
  }

  func textIndentOffset() -> LayoutUnit {
    assert(isNativeImpl())
    var cw = LayoutUnit()
    if style().textIndent().isPercentOrCalculated() {
      cw = availableLogicalWidth()
    }
    return minimumValueForLength(length: style().textIndent(), maximumValue: cw)
  }

  func logicalLeftOffsetForContent() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(
        value: wk_interop.RenderBlock_logicalLeftOffsetForContent(id()))
    }
    return isHorizontalWritingMode() ? borderLeft() + paddingLeft() : borderTop() + paddingTop()
  }

  private func logicalRightOffsetForContent() -> LayoutUnit {
    assert(isNativeImpl())
    return logicalLeftOffsetForContent() + availableLogicalWidth()
  }

  func availableLogicalWidthForContent(blockOffset: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    return availableLogicalWidthForContent(fragmentAtBlockOffset(blockOffset: blockOffset))
  }

  func startOffsetForContent() -> LayoutUnit {
    assert(isNativeImpl())
    return style().isLeftToRightDirection()
      ? logicalLeftOffsetForContent() : logicalWidth() - logicalRightOffsetForContent()
  }

  #if ASSERT_ENABLED
    func checkPositionedObjectsNeedLayout() {
      assert(isNativeImpl())
      guard let positionedDescendants = positionedObjects() else { return }

      for renderer in positionedDescendants {
        assert(!renderer.needsLayout())
      }
    }
  #endif

  override func canHaveChildren() -> Bool {
    assert(isNativeImpl())
    return true
  }

  func canDropAnonymousBlockChild() -> Bool {
    assert(isNativeImpl())
    return true
  }

  private func cachedEnclosingFragmentedFlow() -> RenderFragmentedFlowWrapper? {
    assert(isNativeImpl())
    guard let rareData = getBlockRareData(), let fragmentedFlow = rareData.m_enclosingFragmentedFlow
    else {
      return nil
    }
    return fragmentedFlow
  }

  func cachedEnclosingFragmentedFlowNeedsUpdate() -> Bool {
    assert(isNativeImpl())
    guard let rareData = getBlockRareData(), rareData.m_enclosingFragmentedFlow != nil else {
      return true
    }
    return false
  }

  func setCachedEnclosingFragmentedFlowNeedsUpdate() {
    assert(isNativeImpl())
    ensureBlockRareData().m_enclosingFragmentedFlow = nil
  }

  private func updateCachedEnclosingFragmentedFlow(_ fragmentedFlow: RenderFragmentedFlowWrapper?)
    -> RenderFragmentedFlowWrapper?
  {
    assert(isNativeImpl())
    ensureBlockRareData().m_enclosingFragmentedFlow = .some(fragmentedFlow)
    return fragmentedFlow
  }

  override func locateEnclosingFragmentedFlow() -> RenderFragmentedFlowWrapper? {
    assert(isNativeImpl())
    guard let rareData = getBlockRareData(), let fragmentedFlow = rareData.m_enclosingFragmentedFlow
    else {
      return updateCachedEnclosingFragmentedFlow(super.locateEnclosingFragmentedFlow())
    }
    assert(fragmentedFlow === super.locateEnclosingFragmentedFlow())
    return fragmentedFlow
  }

  override final func resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(
    fragmentedFlow: RenderFragmentedFlowWrapper? = nil
  ) {
    assert(isNativeImpl())
    if fragmentedFlowState() == .NotInsideFlow {
      return
    }

    var fragmentedFlow = fragmentedFlow
    if let cachedFragmentedFlow = cachedEnclosingFragmentedFlow() {
      fragmentedFlow = cachedFragmentedFlow
    }
    setCachedEnclosingFragmentedFlowNeedsUpdate()
    super.resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(
      fragmentedFlow: fragmentedFlow)
  }

  func availableLogicalHeightForPercentageComputation() -> LayoutUnit? {
    assert(isNativeImpl())
    // For anonymous blocks that are skipped during percentage height calculation,
    // we consider them to have an indefinite height.
    if skipContainingBlockForPercentHeightCalculation(
      containingBlock: self, isPerpendicularWritingMode: false)
    {
      return nil
    }

    if let overridingLogicalHeightForFlex =
      (isFlexItem()
        ? (parent() as! RenderFlexibleBoxWrapper)
          .usedFlexItemOverridingLogicalHeightForPercentageResolution(flexItem: self) : nil)
    {
      return overridingContentLogicalHeight(overridingLogicalHeight: overridingLogicalHeightForFlex)
    }

    if let overridingLogicalHeightForGrid = isGridItem() ? overridingLogicalHeight() : nil {
      return overridingContentLogicalHeight(overridingLogicalHeight: overridingLogicalHeightForGrid)
    }

    let style = self.style()
    if style.logicalHeight().isFixed() {
      let contentBoxHeight = adjustContentBoxLogicalHeightForBoxSizing(
        height: LayoutUnit(value: style.logicalHeight().value()))
      return max(
        LayoutUnit(value: UInt64(0)),
        constrainContentBoxLogicalHeightByMinMax(
          logicalHeight: contentBoxHeight - scrollbarLogicalHeight(), intrinsicContentHeight: nil))
    }

    if shouldComputeLogicalHeightFromAspectRatio() {
      // Only grid is expected to be in a state where it is calculating pref width and having unknown logical width.
      if isRenderGrid() && preferredLogicalWidthsDirty() && !style.logicalWidth().isSpecified() {
        return nil
      }
      return RenderBoxWrapper.blockSizeFromAspectRatio(
        borderPaddingInlineSum: horizontalBorderAndPaddingExtent(),
        borderPaddingBlockSum: verticalBorderAndPaddingExtent(),
        aspectRatio: style.logicalAspectRatio(), boxSizing: style.boxSizingForAspectRatio(),
        inlineSize: logicalWidth(), aspectRatioType: style.aspectRatioType(),
        isRenderReplaced: isRenderReplaced())
    }

    // A positioned element that specified both top/bottom or that specifies
    // height should be treated as though it has a height explicitly specified
    // that can be used for any percentage computations.
    let isOutOfFlowPositionedWithSpecifiedHeight =
      isOutOfFlowPositioned()
      && (!style.logicalHeight().isAuto()
        || (!style.logicalTop().isAuto() && !style.logicalBottom().isAuto()))
    if isOutOfFlowPositionedWithSpecifiedHeight {
      // Don't allow this to affect the block' size() member variable, since this
      // can get called while the block is still laying out its kids.
      let zero = LayoutUnit(value: UInt64(0))
      return max(
        zero,
        computeLogicalHeight(logicalHeight: logicalHeight(), logicalTop: zero).extent
          - borderAndPaddingLogicalHeight()
          - LayoutUnit(value: scrollbarLogicalHeight()))
    }

    if style.logicalHeight().isPercentOrCalculated() {
      if let heightWithScrollbar = computePercentageLogicalHeight(height: style.logicalHeight()) {
        let contentBoxHeightWithScrollbar = adjustContentBoxLogicalHeightForBoxSizing(
          height: heightWithScrollbar)
        // We need to adjust for min/max height because this method does not handle the min/max of the current block, its caller does.
        // So the return value from the recursive call will not have been adjusted yet.
        return max(
          LayoutUnit(value: UInt64(0)),
          constrainContentBoxLogicalHeightByMinMax(
            logicalHeight: contentBoxHeightWithScrollbar - scrollbarLogicalHeight(),
            intrinsicContentHeight: nil))
      }
      return nil
    }

    if isRenderView() {
      return view().pageOrViewLogicalHeight()
    }

    return nil
  }

  func hasDefiniteLogicalHeight() -> Bool {
    assert(isNativeImpl())
    return renderBlockHasDefiniteLogicalHeight()
  }

  func shouldResetChildLogicalHeightBeforeLayout() -> Bool {
    assert(isNativeImpl())
    return false
  }

  func renderBlockHasDefiniteLogicalHeight() -> Bool {
    assert(isNativeImpl())
    return availableLogicalHeightForPercentageComputation() != nil
  }

  func hasLineIfEmpty() -> Bool {
    assert(isNativeImpl())
    if element() == nil {
      return false
    }

    if element()!.isRootEditableElement() {
      return true
    }

    return false
  }

  func updateDescendantTransformsAfterLayout() {
    if !view().frameView().layoutContext().hasBoxesNeedingTransformUpdateAfterContainerLayout() {
      return
    }
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  override func layout() {
    if !isNativeImpl() {
      wk_interop.RenderBlock_layout(id())
      return
    }
    // TODO(asuhan): add stack stats

    // Table cells call layoutBlock directly, so don't add any logic here.  Put code into
    // layoutBlock().
    layoutBlock(relayoutChildren: false)

    // It's safe to check for control clip here, since controls can never be table cells.
    // If we have a lightweight clip, there can never be any overflow from children.
    let transaction = view().frameView().layoutContext()
      .updateScrollInfoAfterLayoutTransactionIfExists()
    let isDelayingUpdateScrollInfoAfterLayoutInView =
      transaction != nil && transaction!.nestedCount != 0
    if hasControlClip() && overflow != nil && !isDelayingUpdateScrollInfoAfterLayoutInView {
      clearLayoutOverflow()
    }

    invalidateBackgroundObscurationStatus()
  }

  func layoutPositionedObjects(relayoutChildren: Bool, fixedPositionObjectsOnly: Bool = false) {
    assert(isNativeImpl())
    if let positionedDescendants = positionedObjects() {
      // Do not cache positionedDescendants->end() in a local variable, since |positionedDescendants| can be mutated
      // as it is walked. We always need to fetch the new end() value dynamically.
      for descendant in positionedDescendants {
        layoutPositionedObject(
          r: descendant, relayoutChildren: relayoutChildren,
          fixedPositionObjectsOnly: fixedPositionObjectsOnly)
      }
    }
  }

  func layoutPositionedObject(
    r: RenderBoxWrapper, relayoutChildren: Bool, fixedPositionObjectsOnly: Bool
  ) {
    assert(isNativeImpl())
    if isSkippedContentRootForRenderElement() {
      r.clearNeedsLayoutForSkippedContent()
      return
    }

    estimateFragmentRangeForBoxChild(box: r)

    // A fixed position element with an absolute positioned ancestor has no way of knowing if the latter has changed position. So
    // if this is a fixed position element, mark it for layout if it has an abspos ancestor and needs to move with that ancestor, i.e.
    // it has static position.
    markFixedPositionObjectForLayoutIfNeeded(positionedChild: r)
    if fixedPositionObjectsOnly {
      r.layoutIfNeeded()
      return
    }

    // When a non-positioned block element moves, it may have positioned children that are implicitly positioned relative to the
    // non-positioned block.  Rather than trying to detect all of these movement cases, we just always lay out positioned
    // objects that are positioned implicitly like this.  Such objects are rare, and so in typical DHTML menu usage (where everything is
    // positioned explicitly) this should not incur a performance penalty.
    if relayoutChildren
      || (r.style().hasStaticBlockPosition(horizontal: isHorizontalWritingMode())
        && CPtrToInt(r.parent()?.id()) != CPtrToInt(id()))
    {
      r.setChildNeedsLayout(markParents: .MarkOnlyThis)
    }

    // If relayoutChildren is set and the child has percentage padding or an embedded content box, we also need to invalidate the childs pref widths.
    if relayoutChildren && r.needsPreferredWidthsRecalculation() {
      r.setPreferredLogicalWidthsDirty(shouldBeDirty: true, markParents: .MarkOnlyThis)
    }

    r.markForPaginationRelayoutIfNeeded()

    // We don't have to do a full layout.  We just have to update our position. Try that first. If we have shrink-to-fit width
    // and we hit the available width constraint, the layoutIfNeeded() will catch it and do a full layout.
    if r.needsPositionedMovementLayoutOnly() && r.tryLayoutDoingPositionedMovementOnly() {
      r.clearNeedsLayout()
    }

    // If we are paginated or in a line grid, compute a vertical position for our object now.
    // If it's wrong we'll lay out again.
    var oldLogicalTop = LayoutUnit()
    let layoutState = view().frameView().layoutContext().layoutState()
    let needsBlockDirectionLocationSetBeforeLayout =
      r.needsLayout() && layoutState != nil
      && layoutState!.needsBlockDirectionLocationSetBeforeLayout()
    if needsBlockDirectionLocationSetBeforeLayout {
      if isHorizontalWritingMode() == r.isHorizontalWritingMode() {
        r.updateLogicalHeight()
      } else {
        r.updateLogicalWidth()
      }
      oldLogicalTop = logicalTopForChild(child: r)
    }

    r.layoutIfNeeded()

    let parent = r.parent()
    var layoutChanged = false
    if let flexibleBox = parent as? RenderFlexibleBoxWrapper,
      flexibleBox.setStaticPositionForPositionedLayout(flexItem: r)
    {
      // The static position of an abspos child of a flexbox depends on its size
      // (for example, they can be centered). So we may have to reposition the
      // item after layout.
      // FIXME: We could probably avoid a layout here and just reposition?
      layoutChanged = true
    }

    // Lay out again if our estimate was wrong.
    if layoutChanged
      || (needsBlockDirectionLocationSetBeforeLayout
        && logicalTopForChild(child: r) != oldLogicalTop)
    {
      r.setChildNeedsLayout(markParents: .MarkOnlyThis)
      r.layoutIfNeeded()
    }

    if updateFragmentRangeForBoxChild(box: r) {
      r.setNeedsLayout(markParents: .MarkOnlyThis)
      r.layoutIfNeeded()
    }

    if layoutState != nil && layoutState!.isPaginated(),
      let blockFlow = self as? RenderBlockFlowWrapper
    {
      blockFlow.adjustSizeContainmentChildForPagination(child: r, offset: r.logicalTop())
    }
  }

  private func markFixedPositionObjectForLayoutIfNeeded(positionedChild: RenderBoxWrapper) {
    assert(isNativeImpl())
    if positionedChild.style().position() != .Fixed {
      return
    }

    let hasStaticBlockPosition = positionedChild.style().hasStaticBlockPosition(
      horizontal: isHorizontalWritingMode())
    let hasStaticInlinePosition = positionedChild.style().hasStaticInlinePosition(
      horizontal: isHorizontalWritingMode())
    if !hasStaticBlockPosition && !hasStaticInlinePosition {
      return
    }

    var parent = positionedChild.parent()
    while parent != nil && !(parent is RenderViewWrapper) && parent!.style().position() != .Absolute
    {
      parent = parent!.parent()
    }
    if parent == nil || parent!.style().position() != .Absolute {
      return
    }

    if hasStaticInlinePosition {
      var computedValues = LogicalExtentComputedValues()
      positionedChild.computeLogicalWidthInFragment(computedValues: &computedValues)
      let newLeft = computedValues.position
      if newLeft != positionedChild.logicalLeft() {
        positionedChild.setChildNeedsLayout(markParents: .MarkOnlyThis)
      }
    } else if hasStaticBlockPosition {
      let oldTop = positionedChild.logicalTop()
      positionedChild.updateLogicalHeight()
      if positionedChild.logicalTop() != oldTop {
        positionedChild.setChildNeedsLayout(markParents: .MarkOnlyThis)
      }
    }
  }

  func marginIntrinsicLogicalWidthForChild(child: RenderBoxWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    // A margin has three types: fixed, percentage, and auto (variable).
    // Auto and percentage margins become 0 when computing min/max width.
    // Fixed margins can be added in as is.
    let marginLeft = child.style().marginStartUsing(otherStyle: style())
    let marginRight = child.style().marginEndUsing(otherStyle: style())
    var margin = LayoutUnit()
    if marginLeft.isFixed() && !shouldTrimChildMarginForBox(type: .InlineStart, child: child) {
      margin += marginLeft.value()
    }
    if marginRight.isFixed() && !shouldTrimChildMarginForBox(type: .InlineEnd, child: child) {
      margin += marginRight.value()
    }
    return margin
  }

  override func paint(paintInfo: inout PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    if !isNativeImpl() {
      wk_interop.RenderBlock_paint(
        id(), paintInfo.interop(),
        LayoutPointRaw(x: paintOffset.x.rawValue(), y: paintOffset.y.rawValue()))
      return
    }
    let adjustedPaintOffset = paintOffset + location()
    let phase = paintInfo.phase

    if visualContentIsClippedOut(paintInfo: paintInfo, adjustedPaintOffset: adjustedPaintOffset) {
      return
    }

    let pushedClip = pushContentsClip(paintInfo: &paintInfo, accumulatedOffset: adjustedPaintOffset)
    paintObject(paintInfo: &paintInfo, paintOffset: adjustedPaintOffset)
    if pushedClip {
      popContentsClip(
        paintInfo: &paintInfo, originalPhase: phase, accumulatedOffset: adjustedPaintOffset)
    }

    // Our scrollbar widgets paint exactly when we tell them to, so that they work properly with
    // z-index. We paint after we painted the background/border, so that the scrollbars will
    // sit above the background/border.
    if (phase != .BlockBackground && phase != .ChildBlockBackground) || !hasNonVisibleOverflow() {
      return
    }
    if let layer = layer(), let scrollableArea = layer.scrollableArea(),
      style().usedVisibility() == .Visible
        && paintInfo.shouldPaintWithinRoot(renderer: self) && !paintInfo.paintRootBackgroundOnly()
    {
      scrollableArea.paintOverflowControls(
        context: paintInfo.context(), paintOffset: roundedIntPoint(point: adjustedPaintOffset),
        damageRect: snappedIntRect(rect: paintInfo.rect))
    }
  }

  // FIXME: Could eliminate the isDocumentElementRenderer() check if we fix background painting so that the RenderView paints the root's background.
  private func visualContentIsClippedOut(
    paintInfo: PaintInfoWrapper, adjustedPaintOffset: LayoutPointWrapper
  ) -> Bool {
    assert(isNativeImpl())
    if isDocumentElementRenderer() {
      return false
    }

    if paintInfo.paintBehavior.contains(.CompositedOverflowScrollContent) && hasLayer()
      && layer()!.usesCompositedScrolling()
    {
      return false
    }

    var overflowBox = visualOverflowRect()
    flipForWritingMode(rect: &overflowBox)
    overflowBox.moveBy(offset: adjustedPaintOffset)
    return !overflowBox.intersects(other: paintInfo.rect)
  }

  override func paintObject(paintInfo: inout PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    assert(isNativeImpl())
    let paintPhase = paintInfo.phase

    // 1. paint background, borders etc
    if (paintPhase == .BlockBackground || paintPhase == .ChildBlockBackground)
      && style().usedVisibility() == .Visible
    {
      if hasVisibleBoxDecorations() {
        paintBoxDecorations(paintInfo: paintInfo, paintOffset: paintOffset)
      }
      paintDebugBoxShadowIfApplicable(
        context: paintInfo.context(),
        paintRect: LayoutRectWrapper(location: paintOffset, size: size()))
    }

    // Paint legends just above the border before we scroll or clip.
    if paintPhase == .BlockBackground || paintPhase == .ChildBlockBackground
      || paintPhase == .Selection
    {
      paintExcludedChildrenInBorder(paintInfo: &paintInfo, paintOffset: paintOffset)
    }

    if paintPhase == .Mask && style().usedVisibility() == .Visible {
      paintMask(paintInfo: paintInfo, paintOffset: paintOffset)
      return
    }

    if paintPhase == .ClippingMask && style().usedVisibility() == .Visible {
      paintClippingMask(paintInfo: paintInfo, paintOffset: paintOffset)
      return
    }

    // If just painting the root background, then return.
    if paintInfo.paintRootBackgroundOnly() {
      return
    }

    if paintPhase == .Accessibility {
      paintInfo.accessibilityRegionContext()!.takeBounds(renderBox: self, paintOffset: paintOffset)
    }

    if paintPhase == .EventRegion {
      let borderRect = LayoutRectWrapper(location: paintOffset, size: size())

      if paintInfo.paintBehavior.contains(.EventRegionIncludeBackground) && visibleToHitTesting() {
        let borderShape = BorderShape.shapeForBorderRect(style: style(), borderRect: borderRect)
        let overrideUserModifyIsEditable =
          isRenderTextControl()
          && (self as! RenderTextControlWrapper).textFormControlElement()
            .isInnerTextElementEditable()
        paintInfo.eventRegionContext()!.unite(
          roundedRect: borderShape.deprecatedPixelSnappedRoundedRect(
            deviceScaleFactor: document().deviceScaleFactor()), renderer: self,
          style: style(), overrideUserModifyIsEditable: overrideUserModifyIsEditable)
      }

      if !paintInfo.paintBehavior.contains(.EventRegionIncludeForeground) {
        return
      }

      let needsTraverseDescendants =
        hasVisualOverflow() || containsFloats()
        || !paintInfo.eventRegionContext()!.contains(rect: enclosingIntRect(rect: borderRect))
        || view().needsEventRegionUpdateForNonCompositedFrame()

      if !needsTraverseDescendants {
        return
      }
    }

    // Adjust our painting position if we're inside a scrolled layer (e.g., an overflow:auto div).
    var scrolledOffset = paintOffset
    scrolledOffset.moveBy(offset: LayoutPointWrapper(point: -scrollPosition()))

    // Column rules need to account for scrolling and clipping.
    // FIXME: Clipping of column rules does not work. We will need a separate paint phase for column rules I suspect in order to get
    // clipping correct (since it has to paint as background but is still considered "contents").
    if (paintPhase == .BlockBackground || paintPhase == .ChildBlockBackground)
      && style().usedVisibility() == .Visible
    {
      paintColumnRules(paintInfo, scrolledOffset)
    }

    // Done with backgrounds, borders and column rules.
    if paintPhase == .BlockBackground {
      return
    }

    // 2. paint contents
    if paintPhase != .SelfOutline {
      paintContents(paintInfo: paintInfo, paintOffset: scrolledOffset)
    }

    // 3. paint selection
    // FIXME: Make this work with multi column layouts.  For now don't fill gaps.
    let isPrinting = document().printing()
    if !isPrinting {
      paintSelection(paintInfo: paintInfo, paintOffset: scrolledOffset)  // Fill in gaps in selection on lines and between blocks.
    }

    // 4. paint floats.
    if paintPhase == .Float || paintPhase == .Selection || paintPhase == .TextClip
      || paintPhase == .EventRegion || paintPhase == .Accessibility
    {
      paintFloats(
        paintInfo: paintInfo, paintOffset: scrolledOffset,
        preservePhase: paintPhase == .Selection || paintPhase == .TextClip
          || paintPhase == .EventRegion
          || paintPhase == .Accessibility)
    }

    // 5. paint outline.
    if (paintPhase == .Outline || paintPhase == .SelfOutline) && hasOutline()
      && style().usedVisibility() == .Visible
    {
      // Don't paint focus ring for anonymous block continuation because the
      // inline element having outline-style:auto paints the whole focus ring.
      let hasOutlineStyleAuto = style().outlineStyleIsAuto() == .On
      if !hasOutlineStyleAuto || !isContinuation() {
        paintOutline(
          paintInfo: paintInfo, paintRect: LayoutRectWrapper(location: paintOffset, size: size()))
      }
    }

    // 6. paint continuation outlines.
    if paintPhase == .Outline || paintPhase == .ChildOutlines {
      if let inlineCont = inlineContinuation(), inlineCont.hasOutline(),
        inlineCont.style().usedVisibility() == .Visible
      {
        let inlineRenderer = inlineCont.element()!.renderer() as! RenderInlineWrapper?
        let containingBlock = self.containingBlock()

        var inlineEnclosedInSelfPaintingLayer = false
        var box: RenderBoxModelObjectWrapper? = inlineRenderer
        while CPtrToInt(box?.id()) != CPtrToInt(containingBlock?.id()) {
          if box!.hasSelfPaintingLayer() {
            inlineEnclosedInSelfPaintingLayer = true
            break
          }
          box = box!.parent()!.enclosingBoxModelObject()
        }

        // Do not add continuations for outline painting by our containing block if we are a relative positioned
        // anonymous block (i.e. have our own layer), paint them straightaway instead. This is because a block depends on renderers in its continuation table being
        // in the same layer.
        if !inlineEnclosedInSelfPaintingLayer && !hasLayer() {
          containingBlock!.addContinuationWithOutline(flow: inlineRenderer!)
        } else if !InlineIterator.firstInlineBoxFor(renderInline: inlineRenderer!).bool()
          || (!inlineEnclosedInSelfPaintingLayer && hasLayer())
        {
          inlineRenderer!.paintOutline(
            paintInfo: paintInfo,
            paintOffset: paintOffset - locationOffset()
              + inlineRenderer!.containingBlock()!.location())
        }
      }
      paintContinuationOutlines(info: paintInfo, paintOffset: paintOffset)
    }

    // 7. paint caret.
    // If the caret's node's render object's containing block is this block, and the paint action is PaintPhase::Foreground,
    // then paint the caret.
    paintCarets(paintInfo: paintInfo, paintOffset: paintOffset)
  }

  func paintChildren(
    paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper,
    paintInfoForChild: inout PaintInfoWrapper, usePrintRect: Bool
  ) {
    assert(isNativeImpl())
    var child = firstChildBox()
    while child != nil {
      if !paintChild(
        child: child!, paintInfo: paintInfo, paintOffset: paintOffset,
        paintInfoForChild: &paintInfoForChild, usePrintRect: usePrintRect)
      {
        return
      }
      child = child!.nextSiblingBox()
    }
  }

  enum PaintBlockType {
    case PaintAsBlock
    case PaintAsInlineBlock
  }

  func paintChild(
    child: RenderBoxWrapper, paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper,
    paintInfoForChild: inout PaintInfoWrapper, usePrintRect: Bool,
    paintType: PaintBlockType = .PaintAsBlock
  ) -> Bool {
    assert(isNativeImpl())
    if child.isExcludedAndPlacedInBorder() {
      return true
    }

    // Check for page-break-before: always, and if it's set, break and bail.
    let checkBeforeAlways =
      !childrenInline() && (usePrintRect && alwaysPageBreak(between: child.style().breakBefore()))
    let absoluteChildY = paintOffset.y + child.y()
    if checkBeforeAlways
      && absoluteChildY > paintInfo.rect.y()
      && absoluteChildY < paintInfo.rect.maxY()
    {
      view().setBestTruncatedAt(y: absoluteChildY.int(), forRenderer: self, forcedBreak: true)
      return false
    }

    if !child.isFloating() && child.isReplacedOrInlineBlock() && usePrintRect
      && child.height() <= LayoutUnit(value: view().printRect().height())
    {
      // Paginate block-level replaced elements.
      if absoluteChildY + child.height() > Int(view().printRect().maxY()) {
        if absoluteChildY < LayoutUnit(value: view().truncatedAt()) {
          view().setBestTruncatedAt(y: absoluteChildY.int(), forRenderer: child)
        }
        // If we were able to truncate, don't paint.
        if absoluteChildY >= LayoutUnit(value: view().truncatedAt()) {
          return false
        }
      }
    }

    let childPoint = flipForWritingModeForChild(child: child, point: paintOffset)
    if !child.hasSelfPaintingLayer() && !child.isFloating() {
      if paintType == .PaintAsInlineBlock {
        child.paintAsInlineBlock(paintInfo: &paintInfoForChild, childPoint: childPoint)
      } else {
        child.paint(paintInfo: &paintInfoForChild, paintOffset: childPoint)
      }
    }

    // Check for page-break-after: always, and if it's set, break and bail.
    let checkAfterAlways =
      !childrenInline() && (usePrintRect && alwaysPageBreak(between: child.style().breakAfter()))
    if checkAfterAlways
      && (absoluteChildY + child.height()) > paintInfo.rect.y()
      && (absoluteChildY + child.height()) < paintInfo.rect.maxY()
    {
      view().setBestTruncatedAt(
        y: (absoluteChildY + child.height()
          + max(LayoutUnit(value: 0), child.collapsedMarginAfter())).int(),
        forRenderer: self, forcedBreak: true)
      return false
    }

    return true
  }

  override func nodeAtPoint(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ accumulatedOffset: LayoutPointWrapper,
    _ hitTestAction: HitTestAction
  ) -> Bool {
    assert(isNativeImpl())
    let adjustedLocation = accumulatedOffset + location()
    let localOffset = toLayoutSize(point: adjustedLocation)

    // Check if we need to do anything at all.
    if !hitTestVisualOverflow(locationInContainer, accumulatedOffset) {
      return false
    }

    if (hitTestAction == .HitTestBlockBackground || hitTestAction == .HitTestChildBlockBackground)
      && visibleToHitTesting(request: request)
      && isPointInOverflowControl(
        &result, locationInContainer: locationInContainer.point(),
        accumulatedOffset: adjustedLocation)
    {
      updateHitTestResult(result: &result, point: locationInContainer.point() - localOffset)
      // FIXME: isPointInOverflowControl() doesn't handle rect-based tests yet.
      if result.addNodeToListBasedTestResult(
        node: protectedNodeForHitTest(), request: request,
        locationInContainer: locationInContainer) == .Stop
      {
        return true
      }
    }

    if !hitTestClipPath(locationInContainer, accumulatedOffset) {
      return false
    }

    // If we have clipping, then we can't have any spillout.
    let useClip = (hasControlClip() || hasNonVisibleOverflow())
    let checkChildren =
      !useClip
      || (hasControlClip()
        ? locationInContainer.intersects(rect: controlClipRect(additionalOffset: adjustedLocation))
        : locationInContainer.intersects(
          rect: overflowClipRect(
            location: adjustedLocation, fragment: nil, relevancy: .IncludeOverlayScrollbarSize)))
    if checkChildren
      && hitTestChildren(request, &result, locationInContainer, adjustedLocation, hitTestAction)
    {
      return true
    }

    if !checkChildren
      && hitTestExcludedChildrenInBorder(
        request, &result, locationInContainer, adjustedLocation, hitTestAction)
    {
      return true
    }

    if !hitTestBorderRadius(locationInContainer, accumulatedOffset) {
      return false
    }

    // Now hit test our background
    if hitTestAction == .HitTestBlockBackground || hitTestAction == .HitTestChildBlockBackground {
      let boundsRect = LayoutRectWrapper(location: adjustedLocation, size: size())
      if visibleToHitTesting(request: request) && locationInContainer.intersects(rect: boundsRect) {
        updateHitTestResult(
          result: &result,
          point: flipForWritingMode(position: locationInContainer.point() - localOffset))
        if result.addNodeToListBasedTestResult(
          node: protectedNodeForHitTest(), request: request,
          locationInContainer: locationInContainer, rect: boundsRect) == .Stop
        {
          return true
        }
      }
    }

    return false
  }

  override func computeIntrinsicLogicalWidths(
    minLogicalWidth: inout LayoutUnit, maxLogicalWidth: inout LayoutUnit
  ) {
    assert(isNativeImpl())
    assert(!childrenInline())
    if shouldApplySizeOrInlineSizeContainment() {
      if let width = explicitIntrinsicInnerLogicalWidth() {
        minLogicalWidth = width
        maxLogicalWidth = width
      }
    } else if !shouldApplyInlineSizeContainment() {
      computeBlockPreferredLogicalWidths(
        minLogicalWidth: &minLogicalWidth, maxLogicalWidth: &maxLogicalWidth)
    }

    maxLogicalWidth = max(minLogicalWidth, maxLogicalWidth)

    let scrollbarWidth = intrinsicScrollbarLogicalWidthIncludingGutter()
    maxLogicalWidth += scrollbarWidth
    minLogicalWidth += scrollbarWidth
  }

  override func computePreferredLogicalWidths() {
    assert(isNativeImpl())
    assert(preferredLogicalWidthsDirty())

    m_minPreferredLogicalWidth = LayoutUnit(value: 0)
    m_maxPreferredLogicalWidth = LayoutUnit(value: 0)

    let styleToUse = style()
    let lengthToUse = overridingLogicalWidthLength() ?? styleToUse.logicalWidth()
    if !isRenderTableCell() && lengthToUse.isFixed() && lengthToUse.value() >= 0
      && !(isDeprecatedFlexItem() && lengthToUse.intValue() == 0)
    {
      m_minPreferredLogicalWidth = adjustContentBoxLogicalWidthForBoxSizing(
        logicalWidth: lengthToUse)
      m_maxPreferredLogicalWidth = m_minPreferredLogicalWidth
    } else if shouldComputeLogicalWidthFromAspectRatio() {
      m_maxPreferredLogicalWidth =
        computeLogicalWidthFromAspectRatio() - borderAndPaddingLogicalWidth()
      m_minPreferredLogicalWidth = m_maxPreferredLogicalWidth
      m_minPreferredLogicalWidth = max(LayoutUnit(value: UInt64(0)), m_minPreferredLogicalWidth)
      m_maxPreferredLogicalWidth = max(LayoutUnit(value: UInt64(0)), m_maxPreferredLogicalWidth)
    } else {
      computeIntrinsicLogicalWidths(
        minLogicalWidth: &m_minPreferredLogicalWidth, maxLogicalWidth: &m_maxPreferredLogicalWidth)
    }

    super.computePreferredLogicalWidths(
      minWidth: styleToUse.logicalMinWidth(), maxWidth: styleToUse.logicalMaxWidth(),
      borderAndPadding: borderAndPaddingLogicalWidth())

    setPreferredLogicalWidthsDirty(shouldBeDirty: false)
  }

  override func firstLineBaseline() -> LayoutUnit? {
    assert(isNativeImpl())
    return blockFirstLineBaseline()
  }

  // RenderBlock::firstLineBaseline, for subclasses which skip their parents' overrides.
  func blockFirstLineBaseline() -> LayoutUnit? {
    assert(isNativeImpl())
    if shouldApplyLayoutContainment() {
      return nil
    }

    if isWritingModeRoot() && !isFlexItem() {
      return nil
    }

    var child = firstInFlowChildBox()
    while child != nil {
      if child!.isLegend() && child!.isExcludedFromNormalLayout() {
        child = child!.nextInFlowSiblingBox()
        continue
      }
      if let baseline = child!.firstLineBaseline() {
        return LayoutUnit(value: floorToInt(value: child!.logicalTop() + baseline))
      }
      child = child!.nextInFlowSiblingBox()
    }
    return nil
  }

  override func lastLineBaseline() -> LayoutUnit? {
    assert(isNativeImpl())
    if shouldApplyLayoutContainment() {
      return nil
    }

    if isWritingModeRoot() {
      return nil
    }

    var child = lastInFlowChildBox()
    while child != nil {
      if child!.isLegend() && child!.isExcludedFromNormalLayout() {
        child = child!.previousInFlowSiblingBox()
        continue
      }
      if let baseline = child!.lastLineBaseline() {
        return LayoutUnit(value: floorToInt(value: child!.logicalTop() + baseline))
      }
      child = child!.previousInFlowSiblingBox()
    }
    return nil
  }

  override func inlineBlockBaseline(_ lineDirection: LineDirectionMode) -> LayoutUnit? {
    if !isNativeImpl() {
      let baseline = wk_interop.RenderBox_inlineBlockBaseline(id(), lineDirection == .VerticalLine)
      return baseline.is_valid ? LayoutUnit.fromRawValue(value: baseline.value) : nil
    }
    return blockInlineBlockBaseline(lineDirection)
  }

  // RenderBlock::inlineBlockBaseline, for subclasses which skip their parents' overrides.
  func blockInlineBlockBaseline(_ lineDirection: LineDirectionMode) -> LayoutUnit? {
    assert(isNativeImpl())
    if shouldApplyLayoutContainment() {
      return synthesizedBaseline(
        box: self, parentStyle: parentStyle()!, direction: lineDirection, edge: .BorderBox)
        + (lineDirection == .HorizontalLine ? marginBottom() : marginLeft())
    }

    if isWritingModeRoot() {
      return nil
    }

    var haveNormalFlowChild = false
    var box = lastChildBox()
    while box != nil {
      if box!.isFloatingOrOutOfFlowPositioned() {
        box = box!.previousSiblingBox()
        continue
      }
      haveNormalFlowChild = true
      if let result = box!.inlineBlockBaseline(lineDirection) {
        return LayoutUnit(value: (box!.logicalTop() + result).toInt())  // Translate to our coordinate space.
      }
      box = box!.previousSiblingBox()
    }

    if !haveNormalFlowChild && hasLineIfEmpty() {
      let fontMetrics = firstLineStyle().metricsOfPrimaryFont()
      return LayoutUnit(
        value: (Int32(fontMetrics.intAscent())
          + (lineHeight(
            firstLine: true, direction: lineDirection,
            linePositionMode: .PositionOfInteriorLineBoxes)
            - fontMetrics.intHeight()) / 2
          + (lineDirection == .HorizontalLine
            ? borderTop() + paddingTop() : borderRight() + paddingRight()))
          .toInt())
    }

    return nil
  }

  // Delay updating scrollbars until endAndCommitUpdateScrollInfoAfterLayoutTransaction() is called. These functions are used
  // when a flexbox is laying out its descendants. If multiple calls are made to beginUpdateScrollInfoAfterLayoutTransaction()
  // then endAndCommitUpdateScrollInfoAfterLayoutTransaction() will do nothing until it is called the same number of times.
  func beginUpdateScrollInfoAfterLayoutTransaction() {
    assert(isNativeImpl())
    view().frameView().layoutContext().updateScrollInfoAfterLayoutTransaction().nestedCount += 1
  }

  func endAndCommitUpdateScrollInfoAfterLayoutTransaction() {
    assert(isNativeImpl())
    guard
      let transaction = view().frameView().layoutContext()
        .updateScrollInfoAfterLayoutTransactionIfExists()
    else {
      fatalError("Not reached")
    }
    transaction.nestedCount -= 1
    if transaction.nestedCount != 0 {
      return
    }

    // Calling RenderLayer::updateScrollInfoAfterLayout() may cause its associated block to layout again and
    // updates its scroll info (i.e. call RenderBlock::updateScrollInfoAfterLayout()). We decrement the nestedCount first
    // so that all subsequent calls to RenderBlock::updateScrollInfoAfterLayout() are dispatched immediately.
    // That is, to ensure that such subsequent calls aren't added to |transaction| while we are processing it.
    let blocksToUpdate = transaction.takeBlocks()

    for block in blocksToUpdate {
      assert(block.hasNonVisibleOverflow())
      block.layer()!.updateScrollInfoAfterLayout()
    }
  }

  func updateScrollInfoAfterLayout() {
    assert(isNativeImpl())
    if !hasNonVisibleOverflow() {
      return
    }

    // FIXME: https://bugs.webkit.org/show_bug.cgi?id=97937
    // Workaround for now. We cannot delay the scroll info for overflow
    // for items with opposite writing directions, as the contents needs
    // to overflow in that direction
    if !style().isFlippedBlocksWritingMode() {
      if let transaction = view().frameView().layoutContext()
        .updateScrollInfoAfterLayoutTransactionIfExists(), transaction.nestedCount != 0
      {
        transaction.addBlock(self)
        return
      }
    }

    if layer() != nil {
      layer()!.updateScrollInfoAfterLayout()
    }
  }

  override func styleWillChange(diff: StyleDifference, newStyle: RenderStyleWrapper) {
    assert(isNativeImpl())
    let oldStyle = hasInitializedStyle ? style() : nil
    // FIXME: Should change the expression below to newStyle.display() == DisplayType::InlineBlock.
    setReplacedOrInlineBlock(newStyle.isDisplayInlineType())
    if oldStyle != nil {
      removePositionedObjectsIfNeeded(oldStyle: oldStyle!, newStyle: newStyle)
      if isLegend() && !oldStyle!.isFloating() && newStyle.isFloating() {
        setIsExcludedFromNormalLayout(excluded: false)
      }
    }
    super.styleWillChange(diff: diff, newStyle: newStyle)
  }

  override func styleDidChange(diff: StyleDifference, oldStyle: RenderStyleWrapper?) {
    assert(isNativeImpl())
    styleDidChangeRenderBlock(diff: diff, oldStyle: oldStyle)
  }

  func styleDidChangeRenderBlock(diff: StyleDifference, oldStyle: RenderStyleWrapper?) {
    assert(isNativeImpl())
    super.styleDidChange(diff: diff, oldStyle: oldStyle)

    if oldStyle != nil {
      adjustFragmentedFlowStateOnContainingBlockChangeIfNeeded(
        oldStyle: oldStyle!, newStyle: style())
    }

    propagateStyleToAnonymousChildren(propagationType: .BlockAndRubyChildren)

    // It's possible for our border/padding to change, but for the overall logical width of the block to
    // end up being the same. We keep track of this change so in layoutBlock, we can know to set relayoutChildren=true.
    setShouldForceRelayoutChildren(
      b: oldStyle != nil && diff == .Layout && needsLayout()
        && borderOrPaddingLogicalWidthChanged(oldStyle: oldStyle!, newStyle: style()))
  }

  func canPerformSimplifiedLayout() -> Bool {
    assert(isNativeImpl())
    return renderBlockCanPerformSimplifiedLayout()
  }

  func renderBlockCanPerformSimplifiedLayout() -> Bool {
    assert(isNativeImpl())
    if selfNeedsLayout() || normalChildNeedsLayout() || outOfFlowChildNeedsStaticPositionLayout() {
      return false
    }
    if let wasSkippedDuringLastLayout = wasSkippedDuringLastLayoutDueToContentVisibility(),
      wasSkippedDuringLastLayout
    {
      return false
    }
    return posChildNeedsLayout() || needsSimplifiedNormalFlowLayout()
  }

  func simplifiedLayout() -> Bool {
    assert(isNativeImpl())
    if !canPerformSimplifiedLayout() {
      return false
    }

    let unused = LayoutStateMaintainer(
      root: self, offset: locationOffset(),
      disablePaintOffsetCache: isTransformed() || hasReflection()
        || style().isFlippedBlocksWritingMode())
    use(unused)
    if needsPositionedMovementLayout() && !tryLayoutDoingPositionedMovementOnly() {
      return false
    }

    let canContainFixedPosObjects = canContainFixedPositionObjects()
    if isSkippedContentRootForRenderElement()
      && (posChildNeedsLayout() || canContainFixedPosObjects)
    {
      return false
    }

    // Lay out positioned descendants or objects that just need to recompute overflow.
    if needsSimplifiedNormalFlowLayout() {
      simplifiedNormalFlowLayout()
    }

    // Make sure a forced break is applied after the content if we are a flow thread in a simplified layout.
    // This ensures the size information is correctly computed for the last auto-height fragment receiving content.
    if let fragmentedFlow = self as? RenderFragmentedFlowWrapper {
      fragmentedFlow.applyBreakAfterContent(offsetBreak: clientLogicalBottom())
    }

    // Lay out our positioned objects if our positioned child bit is set.
    // Also, if an absolute position element inside a relative positioned container moves, and the absolute element has a fixed position
    // child, neither the fixed element nor its container learn of the movement since posChildNeedsLayout() is only marked as far as the
    // relative positioned container. So if we can have fixed pos objects in our positioned objects list check if any of them
    // are statically positioned and thus need to move with their absolute ancestors.
    if posChildNeedsLayout() || canContainFixedPosObjects {
      layoutPositionedObjects(
        relayoutChildren: false,
        fixedPositionObjectsOnly: !posChildNeedsLayout() && canContainFixedPosObjects)
    }

    // Recompute our overflow information.
    // FIXME: We could do better here by computing a temporary overflow object from layoutPositionedObjects and only
    // updating our overflow if we either used to have overflow or if the new temporary object has overflow.
    // For now just always recompute overflow.  This is no worse performance-wise than the old code that called rightmostPosition and
    // lowestPosition on every relayout so it's not a regression.
    // computeOverflow expects the bottom edge before we clamp our height. Since this information isn't available during
    // simplifiedLayout, we cache the value in overflow.
    let oldClientAfterEdge = overflow?.layoutClientAfterEdge ?? clientLogicalBottom()
    computeOverflow(oldClientAfterEdge: oldClientAfterEdge, recomputeFloats: true)

    updateLayerTransform()

    updateScrollInfoAfterLayout()

    clearNeedsLayout()
    return true
  }

  func simplifiedNormalFlowLayout() {
    assert(isNativeImpl())
    assert(!childrenInline())

    var box = firstChildBox()
    while box != nil {
      if !box!.isOutOfFlowPositioned() {
        box!.layoutIfNeeded()
      }
      box = box!.nextSiblingBox()
    }
  }

  func childBoxIsUnsplittableForFragmentation(child: RenderBoxWrapper) -> Bool {
    assert(isNativeImpl())
    let fragmentedFlow = enclosingFragmentedFlow()
    let checkColumnBreaks = fragmentedFlow != nil && fragmentedFlow!.shouldCheckColumnBreaks()
    let checkPageBreaks =
      !checkColumnBreaks
      && view().frameView().layoutContext().layoutState()!.pageLogicalHeight().bool()
    return child.isUnsplittableForPagination() || child.style().breakInside() == .Avoid
      || (checkColumnBreaks && child.style().breakInside() == .AvoidColumn)
      || (checkPageBreaks && child.style().breakInside() == .AvoidPage)
  }

  static func layoutOverflowLogicalBottom(renderer: RenderBlockWrapper) -> LayoutUnit {
    assert(renderer is RenderGridWrapper || renderer is RenderFlexibleBoxWrapper)
    var maxChildLogicalBottom = LayoutUnit()
    for child: RenderBoxWrapper in childrenOfType(parent: renderer) {
      if child.isOutOfFlowPositioned() {
        continue
      }
      let childLogicalBottom =
        renderer.logicalTopForChild(child: child) + renderer.logicalHeightForChild(child: child)
        + renderer.marginAfterForChild(child: child)
      maxChildLogicalBottom = max(maxChildLogicalBottom, childLogicalBottom)
    }
    return max(renderer.clientLogicalBottom(), maxChildLogicalBottom + renderer.paddingAfter())
  }

  override func debugDescription() -> StringWrapper {
    assert(isNativeImpl())
    if isViewTransitionPseudo() {
      let builder = StringBuilderWrapper()

      builder.append(
        literal: "\(renderName()) 0x\(String(UInt(bitPattern: ObjectIdentifier(self)), radix: 16))")

      builder.append(literal: " ::view-transition")
      if style().pseudoElementType() != .ViewTransition {
        builder.append(
          literal:
            "-\(style().pseudoElementType() == .ViewTransitionGroup ? "group(" : "image-pair(")")
        builder.append(string: style().pseudoElementNameArgument())
        builder.append(literal: ")")
      }
      return builder.toString(owner: false)
    }

    return super.debugDescription()
  }

  // Overflow is always relative to the border-box of the element in question.
  // Therefore, if the element has a vertical scrollbar placed on the left, an overflow rect at x=2px would conceptually intersect the scrollbar.
  func computeOverflow(oldClientAfterEdge: LayoutUnit, recomputeFloats: Bool = false) {
    assert(isNativeImpl())
    return renderBlockComputeOverflow(
      oldClientAfterEdge: oldClientAfterEdge, recomputeFloats: recomputeFloats)
  }

  private func clearLayoutOverflow() {
    assert(isNativeImpl())
    if overflow == nil {
      return
    }

    if visualOverflowRect() == borderBoxRect() {
      // FIXME: Implement complete solution for fragments overflow.
      clearOverflow()
      return
    }

    overflow!.setLayoutOverflow(borderBoxRect())
  }

  // Adjust from painting offsets to the local coords of this renderer
  func offsetForContents(_ offset: inout LayoutPointWrapper) {
    assert(isNativeImpl())
    offset = flipForWritingMode(position: offset)
    offset += toLayoutSize(point: LayoutPointWrapper(point: scrollPosition()))
    offset = flipForWritingMode(position: offset)
  }

  func renderBlockComputeOverflow(oldClientAfterEdge: LayoutUnit, recomputeFloats: Bool) {
    assert(isNativeImpl())
    clearOverflow()
    addOverflowFromChildren()

    addOverflowFromPositionedObjects()

    if hasNonVisibleOverflow() {
      includePaddingEnd()

      includePaddingAfter(oldClientAfterEdge: oldClientAfterEdge)
      overflow?.layoutClientAfterEdge = oldClientAfterEdge
    }

    // Add visual overflow from box-shadow, border-image-outset and outline.
    addVisualEffectOverflow()

    // Add visual overflow from theme.
    addVisualOverflowFromTheme()
  }

  private func includePaddingEnd() {
    assert(isNativeImpl())
    // As per https://github.com/w3c/csswg-drafts/issues/3653 padding should contribute to the scrollable overflow area.
    if !paddingEnd().bool() {
      return
    }
    // FIXME: Expand it to non-grid/flex cases when applicable.
    if !(self is RenderGridWrapper) && !(self is RenderFlexibleBoxWrapper) {
      return
    }

    var layoutOverflowRect = layoutOverflowRect()

    if isHorizontalWritingMode() {
      layoutOverflowRect.setWidth(
        width: layoutOverflowLogicalWidthIncludingPaddingEnd(layoutOverflowRect: layoutOverflowRect)
      )
    } else {
      layoutOverflowRect.setHeight(
        height: layoutOverflowLogicalWidthIncludingPaddingEnd(
          layoutOverflowRect: layoutOverflowRect))
    }
    addLayoutOverflow(rect: layoutOverflowRect)
  }

  private func layoutOverflowLogicalWidthIncludingPaddingEnd(layoutOverflowRect: LayoutRectWrapper)
    -> LayoutUnit
  {
    assert(isNativeImpl())
    if hasHorizontalLayoutOverflow() {
      return (isHorizontalWritingMode() ? layoutOverflowRect.width() : layoutOverflowRect.height())
        + paddingEnd()
    }

    // FIXME: This is not sufficient for BFC layout (missing non-formatting-context root descendants).
    var contentLogicalRight = LayoutUnit()
    for child: RenderBoxWrapper in childrenOfType(parent: self) {
      if child.isOutOfFlowPositioned() {
        continue
      }
      let childLogicalRight =
        logicalLeftForChild(child: child) + logicalWidthForChild(child: child)
        + max(LayoutUnit(value: UInt64(0)), marginEndForChild(child: child))
      contentLogicalRight = max(contentLogicalRight, childLogicalRight)
    }
    let logicalRightWithPaddingEnd = contentLogicalRight + paddingEnd()
    // Use padding box as the reference box.
    return logicalRightWithPaddingEnd - (isHorizontalWritingMode() ? borderLeft() : borderTop())
  }

  private func includePaddingAfter(oldClientAfterEdge: LayoutUnit) {
    assert(isNativeImpl())
    // When we have overflow clip, propagate the original spillout since it will include collapsed bottom margins and bottom padding.
    let clientRect = flippedClientBoxRect()
    let zero = LayoutUnit(value: UInt64(0))
    var rectToApply = clientRect
    // Set the axis we don't care about to be 1, since we want this overflow to always be considered reachable.
    if isHorizontalWritingMode() {
      rectToApply.setWidth(width: LayoutUnit(value: 1))
      rectToApply.setHeight(height: max(zero, oldClientAfterEdge - clientRect.y()))
    } else {
      rectToApply.setWidth(width: max(zero, oldClientAfterEdge - clientRect.x()))
      rectToApply.setHeight(height: LayoutUnit(value: 1))
    }
    addLayoutOverflow(rect: rectToApply)
  }

  enum FieldsetFindLegendOption {
    case FieldsetIgnoreFloatingOrOutOfFlow
    case FieldsetIncludeFloatingOrOutOfFlow
  }

  func findFieldsetLegend(option: FieldsetFindLegendOption = .FieldsetIgnoreFloatingOrOutOfFlow)
    -> RenderBoxWrapper?
  {
    assert(isNativeImpl())
    for legend: RenderBoxWrapper in childrenOfType(parent: self) {
      if option == .FieldsetIgnoreFloatingOrOutOfFlow && legend.isFloatingOrOutOfFlowPositioned() {
        continue
      }
      if legend.isLegend() {
        return legend
      }
    }
    return nil
  }

  func layoutExcludedChildren(relayoutChildren: Bool) {
    assert(isNativeImpl())
    if !isFieldset() {
      return
    }

    setIntrinsicBorderForFieldset(padding: LayoutUnit(value: 0))

    let box = findFieldsetLegend()
    if box == nil {
      return
    }

    box!.setIsExcludedFromNormalLayout(excluded: true)
    for child: RenderBoxWrapper in childrenOfType(parent: self) {
      if CPtrToInt(child.id()) == CPtrToInt(box!.id()) || !child.isLegend() {
        continue
      }
      child.setIsExcludedFromNormalLayout(excluded: false)
    }

    let legend = box!
    if relayoutChildren {
      legend.setChildNeedsLayout(markParents: .MarkOnlyThis)
    }
    legend.layoutIfNeeded()

    var logicalLeft = LayoutUnit()
    if style().isLeftToRightDirection() {
      switch legend.style().textAlign() {
      case .Center:
        logicalLeft = (logicalWidth() - logicalWidthForChild(child: legend)) / 2
      case .Right:
        logicalLeft = logicalWidth() - borderAndPaddingEnd() - logicalWidthForChild(child: legend)
      default:
        logicalLeft = borderAndPaddingStart() + marginStartForChild(child: legend)
      }
    } else {
      switch legend.style().textAlign() {
      case .Left:
        logicalLeft = borderAndPaddingStart()
      case .Center:
        // Make sure that the extra pixel goes to the end side in RTL (since it went to the end side
        // in LTR).
        let centeredWidth = logicalWidth() - logicalWidthForChild(child: legend)
        logicalLeft = centeredWidth - centeredWidth / 2
      default:
        logicalLeft =
          logicalWidth() - borderAndPaddingStart() - marginStartForChild(child: legend)
          - logicalWidthForChild(child: legend)
      }
    }

    setLogicalLeftForChild(child: legend, logicalLeft: logicalLeft)

    let fieldsetBorderBefore = borderBefore()
    let legendLogicalHeight = logicalHeightForChild(child: legend)
    let legendAfterMargin = marginAfterForChild(child: legend)
    let topPositionForLegend = max(
      LayoutUnit(value: UInt64(0)), (fieldsetBorderBefore - legendLogicalHeight) / 2)
    let bottomPositionForLegend = topPositionForLegend + legendLogicalHeight + legendAfterMargin

    // Place the legend now.
    setLogicalTopForChild(child: legend, logicalTop: topPositionForLegend)

    // If the bottom of the legend (including its after margin) is below the fieldset border,
    // then we need to add in sufficient intrinsic border to account for this gap.
    // FIXME: Should we support the before margin of the legend? Not entirely clear.
    // FIXME: Consider dropping support for the after margin of the legend. Not sure other
    // browsers support that anyway.
    if bottomPositionForLegend > fieldsetBorderBefore {
      setIntrinsicBorderForFieldset(padding: bottomPositionForLegend - fieldsetBorderBefore)
    }

    // Now that the legend is included in the border extent, we can set our logical height
    // to the borderBefore (which includes the legend and its after margin if they were bigger
    // than the actual fieldset border) and then add in our padding before.
    setLogicalHeight(size: borderAndPaddingBefore())
  }

  func computePreferredWidthsForExcludedChildren() -> (LayoutUnit, LayoutUnit)? {
    assert(isNativeImpl())
    if !isFieldset() {
      return nil
    }

    let legend = findFieldsetLegend()
    if legend == nil {
      return nil
    }

    legend!.setIsExcludedFromNormalLayout(excluded: true)

    var (minWidth, maxWidth) = computeChildPreferredLogicalWidths(child: legend!)

    // These are going to be added in later, so we subtract them out to reflect the
    // fact that the legend is outside the scrollable area.
    let scrollbarWidth = intrinsicScrollbarLogicalWidthIncludingGutter()
    minWidth -= scrollbarWidth
    maxWidth -= scrollbarWidth

    let childStyle = legend!.style()
    let startMarginLength = childStyle.marginStartUsing(otherStyle: style())
    let endMarginLength = childStyle.marginEndUsing(otherStyle: style())
    var marginStart = LayoutUnit()
    var marginEnd = LayoutUnit()
    if startMarginLength.isFixed() {
      marginStart += startMarginLength.value()
    }
    if endMarginLength.isFixed() {
      marginEnd += endMarginLength.value()
    }
    let margin = marginStart + marginEnd

    minWidth += margin
    maxWidth += margin

    return (minWidth, maxWidth)
  }

  override func adjustBorderBoxRectForPainting(paintRect: inout LayoutRectWrapper) {
    assert(isNativeImpl())
    if !isFieldset() || isSkippedContentRootForRenderElement()
      || !intrinsicBorderForFieldset().bool()
    {
      return
    }

    let legend = findFieldsetLegend()
    if legend == nil {
      return
    }

    if style().isHorizontalWritingMode() {
      let yOff = max(LayoutUnit(value: UInt64(0)), (legend!.height() - super.borderBefore()) / 2)
      paintRect.setHeight(height: paintRect.height() - yOff)
      if style().blockFlowDirection() == .TopToBottom {
        paintRect.setY(y: paintRect.y() + yOff)
      }
    } else {
      let xOff = max(LayoutUnit(value: UInt64(0)), (legend!.width() - super.borderBefore()) / 2)
      paintRect.setWidth(width: paintRect.width() - xOff)
      if style().blockFlowDirection() == .LeftToRight {
        paintRect.setX(x: paintRect.x() + xOff)
      }
    }
  }

  override final func isInlineBlockOrInlineTable() -> Bool {
    assert(isNativeImpl())
    return isInline() && isReplacedOrInlineBlock()
  }

  func isPointInOverflowControl(
    _ result: inout HitTestResultWrapper, locationInContainer: LayoutPointWrapper,
    accumulatedOffset: LayoutPointWrapper
  ) -> Bool {
    assert(isNativeImpl())
    if !scrollsOverflow() {
      return false
    }
    if let scrollableArea = layer()?.scrollableArea() {
      return scrollableArea.hitTestOverflowControls(
        &result,
        localPoint: roundedIntPoint(
          point: locationInContainer - toLayoutSize(point: accumulatedOffset)))
    }
    return false
  }

  func addOverflowFromChildren() {
    assert(isNativeImpl())
    if childrenInline() {
      addOverflowFromInlineChildren()

      // If this block is flowed inside a flow thread, make sure its overflow is propagated to the containing fragments.
      if overflow != nil, let flow = enclosingFragmentedFlow() {
        flow.addFragmentsVisualOverflow(box: self, visualOverflow: overflow!.visualOverflowRect())
      }
    } else {
      addOverflowFromBlockChildren()
    }
  }

  // FIXME-BLOCKFLOW: Remove virtualization when all callers have moved to RenderBlockFlow
  func addOverflowFromInlineChildren() {}

  private func addOverflowFromBlockChildren() {
    assert(isNativeImpl())
    var child = firstChildBox()
    while child != nil {
      if !child!.isFloatingOrOutOfFlowPositioned() {
        addOverflowFromChild(child: child!)
      }
      child = child!.nextSiblingBox()
    }
  }

  private func addOverflowFromPositionedObjects() {
    assert(isNativeImpl())
    let positionedDescendants = positionedObjects()
    if positionedDescendants == nil {
      return
    }

    let clientBoxRect = flippedClientBoxRect()
    for positionedObject in positionedDescendants! {
      // Fixed positioned elements don't contribute to layout overflow, since they don't scroll with the content.
      if positionedObject.style().position() != .Fixed {
        addOverflowFromChild(
          child: positionedObject,
          delta: LayoutSizeWrapper(width: positionedObject.x(), height: positionedObject.y()),
          flippedClientRect: clientBoxRect)
      }
    }
  }

  private func addVisualOverflowFromTheme() {
    assert(isNativeImpl())
    if !style().hasUsedAppearance() {
      return
    }

    var inflatedRect = borderBoxRect().FloatRect()
    theme().adjustRepaintRect(renderer: self, rect: &inflatedRect)
    addVisualOverflow(
      rect: LayoutRectWrapper(rect: snappedIntRect(rect: LayoutRectWrapper(r: inflatedRect))))

    if let fragmentedFlow = enclosingFragmentedFlow() {
      fragmentedFlow.addFragmentsVisualOverflowFromTheme(block: self)
    }
  }

  override func addFocusRingRects(
    rects: inout [LayoutRectWrapper], additionalOffset: LayoutPointWrapper,
    paintContainer: RenderLayerModelObjectWrapper? = nil
  ) {
    assert(isNativeImpl())
    // For blocks inside inlines, we include margins so that we run right up to the inline boxes
    // above and below us (thus getting merged with them to form a single irregular shape).
    let inlineContinuation = inlineContinuation()
    if inlineContinuation != nil {
      // FIXME: This check really isn't accurate.
      let nextInlineHasLineBox = inlineContinuation!.firstLegacyInlineBox() != nil
      // FIXME: This is wrong. The principal renderer may not be the continuation preceding this block.
      // FIXME: This is wrong for block-flows that are horizontal.
      // https://bugs.webkit.org/show_bug.cgi?id=46781
      let prevInlineHasLineBox =
        (inlineContinuation!.element()!.renderer() as! RenderInlineWrapper)
        .firstLegacyInlineBox() != nil
      let zero = LayoutUnit(value: UInt64(0))
      let topMargin = prevInlineHasLineBox ? collapsedMarginBefore() : zero
      let bottomMargin = nextInlineHasLineBox ? collapsedMarginAfter() : zero
      let rect = LayoutRectWrapper(
        x: additionalOffset.x, y: additionalOffset.y - topMargin, width: width(),
        height: height() + topMargin + bottomMargin)
      if !rect.isEmpty() {
        rects.append(rect)
      }
    } else if width().bool() && height().bool() {
      rects.append(LayoutRectWrapper(location: additionalOffset, size: size()))
    }

    if !hasNonVisibleOverflow() && !hasControlClip() {
      if childrenInline() {
        addFocusRingRectsForInlineChildren(
          rects: &rects[...], additionalOffset: additionalOffset, paintContainer: paintContainer)
      }

      for box: RenderBoxWrapper in childrenOfType(parent: self) {
        if box is RenderListMarkerWrapper {
          continue
        }

        var pos = FloatPoint()
        // FIXME: This doesn't work correctly with transforms.
        if box.layer() != nil {
          var wasFixed: Bool? = nil
          pos = box.localToContainerPoint(
            localPoint: FloatPoint(), container: paintContainer, wasFixed: &wasFixed)
        } else {
          pos = FloatPoint(
            x: (additionalOffset.x + box.x()).float(), y: (additionalOffset.y + box.y()).float())
        }
        box.addFocusRingRects(
          rects: &rects, additionalOffset: flooredLayoutPoint(p: pos),
          paintContainer: paintContainer
        )
      }
    }

    if inlineContinuation != nil {
      inlineContinuation!.addFocusRingRects(
        rects: &rects,
        additionalOffset: flooredLayoutPoint(
          p: LayoutPointWrapper(
            size: additionalOffset + inlineContinuation!.containingBlock()!.location() - location()
          ).FloatPoint()),
        paintContainer: paintContainer)
    }
  }

  func addFocusRingRectsForInlineChildren(
    rects: inout ArraySlice<LayoutRectWrapper>, additionalOffset: LayoutPointWrapper,
    paintContainer: RenderLayerModelObjectWrapper?
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func computeFragmentRangeForBoxChild(box: RenderBoxWrapper) {
    assert(isNativeImpl())
    let fragmentedFlow = enclosingFragmentedFlow()
    assert(
      canComputeFragmentRangeForBox(
        parentBlock: self, childBox: box, enclosingFragmentedFlow: fragmentedFlow))

    let offsetFromLogicalTopOfFirstFragment = box.offsetFromLogicalTopOfFirstPage()
    let startFragment = fragmentedFlow!.fragmentAtBlockOffset(
      clampBox: self, offset: offsetFromLogicalTopOfFirstFragment, extendLastFragment: true)
    var endFragment: RenderFragmentContainerWrapper? = nil
    if childBoxIsUnsplittableForFragmentation(child: box) {
      endFragment = startFragment
    } else {
      endFragment = fragmentedFlow!.fragmentAtBlockOffset(
        clampBox: self,
        offset: offsetFromLogicalTopOfFirstFragment + logicalHeightForChild(child: box),
        extendLastFragment: true)
    }

    fragmentedFlow!.setFragmentRangeForBox(
      box: box, startFragment: startFragment!, endFragment: endFragment!)
  }

  func estimateFragmentRangeForBoxChild(box: RenderBoxWrapper) {
    assert(isNativeImpl())
    let fragmentedFlow = enclosingFragmentedFlow()
    if !canComputeFragmentRangeForBox(
      parentBlock: self, childBox: box, enclosingFragmentedFlow: fragmentedFlow)
    {
      return
    }

    if childBoxIsUnsplittableForFragmentation(child: box) {
      computeFragmentRangeForBoxChild(box: box)
      return
    }

    let estimatedValues = box.computeLogicalHeight(
      logicalHeight: RenderFragmentedFlowWrapper.maxLogicalHeight(),
      logicalTop: logicalTopForChild(child: box))
    let offsetFromLogicalTopOfFirstFragment = box.offsetFromLogicalTopOfFirstPage()
    let startFragment = fragmentedFlow!.fragmentAtBlockOffset(
      clampBox: self, offset: offsetFromLogicalTopOfFirstFragment, extendLastFragment: true)
    let endFragment = fragmentedFlow!.fragmentAtBlockOffset(
      clampBox: self, offset: offsetFromLogicalTopOfFirstFragment + estimatedValues.extent,
      extendLastFragment: true)

    fragmentedFlow!.setFragmentRangeForBox(
      box: box, startFragment: startFragment!, endFragment: endFragment!)
  }

  func updateFragmentRangeForBoxChild(box: RenderBoxWrapper) -> Bool {
    assert(isNativeImpl())
    let fragmentedFlow = enclosingFragmentedFlow()
    if !canComputeFragmentRangeForBox(
      parentBlock: self, childBox: box, enclosingFragmentedFlow: fragmentedFlow)
    {
      return false
    }

    let (startFragment, endFragment) =
      fragmentedFlow!.getFragmentRangeForBox(box: box) ?? (nil, nil)

    let (newStartFragment, newEndFragment) =
      fragmentedFlow!.getFragmentRangeForBox(box: box) ?? (nil, nil)

    // Changing the start fragment means we shift everything and a relayout is needed.
    if CPtrToInt(newStartFragment?.id()) != CPtrToInt(startFragment?.id()) {
      return true
    }

    // The fragment range of the box has changed. Some boxes (e.g floats) may have been positioned assuming
    // a different range.
    if box.needsLayoutAfterFragmentRangeChange()
      && CPtrToInt(newEndFragment?.id()) != CPtrToInt(endFragment?.id())
    {
      return true
    }

    return false
  }

  func updateBlockChildDirtyBitsBeforeLayout(relayoutChildren: Bool, child: RenderBoxWrapper) {
    assert(isNativeImpl())
    if child.isOutOfFlowPositioned() {
      return
    }

    // FIXME: Technically percentage height objects only need a relayout if their percentage isn't going to be turned into
    // an auto value. Add a method to determine this, so that we can avoid the relayout.
    if relayoutChildren || (child.hasRelativeLogicalHeight() && !isRenderView()) {
      child.setChildNeedsLayout(markParents: .MarkOnlyThis)
    }

    // If relayoutChildren is set and the child has percentage padding or an embedded content box, we also need to invalidate the childs pref widths.
    if relayoutChildren && child.needsPreferredWidthsRecalculation() {
      child.setPreferredLogicalWidthsDirty(shouldBeDirty: true, markParents: .MarkOnlyThis)
    }
  }

  func preparePaginationBeforeBlockLayout(relayoutChildren: inout Bool) {
    assert(isNativeImpl())
    // Fragments changing widths can force us to relayout our children.
    if let fragmentedFlow = enclosingFragmentedFlow() {
      fragmentedFlow.logicalWidthChangedInFragmentsForBlock(
        block: self, relayoutChildren: &relayoutChildren)
    }
  }

  func computeChildPreferredLogicalWidths(child: RenderObjectWrapper) -> (LayoutUnit, LayoutUnit) {
    assert(isNativeImpl())
    if let box = child as? RenderBoxWrapper,
      box.isHorizontalWritingMode() != isHorizontalWritingMode()
    {
      // If the child is an orthogonal flow, child's height determines the width,
      // but the height is not available until layout.
      // http://dev.w3.org/csswg/css-writing-modes-3/#orthogonal-shrink-to-fit
      if !box.needsLayout() {
        let maxPreferredLogicalWidth = box.logicalHeight()
        return (maxPreferredLogicalWidth, maxPreferredLogicalWidth)
      }
      if box.shouldComputeLogicalHeightFromAspectRatio() && box.style().logicalWidth().isFixed() {
        let logicalWidth = LayoutUnit(value: box.style().logicalWidth().value())
        let maxPreferredLogicalWidth = RenderBoxWrapper.blockSizeFromAspectRatio(
          borderPaddingInlineSum: box.horizontalBorderAndPaddingExtent(),
          borderPaddingBlockSum: box.verticalBorderAndPaddingExtent(),
          aspectRatio: LayoutUnit(value: box.style().logicalAspectRatio()).double(),
          boxSizing: box.style().boxSizingForAspectRatio(),
          inlineSize: logicalWidth, aspectRatioType: style().aspectRatioType(),
          isRenderReplaced: isRenderReplaced())
        return (maxPreferredLogicalWidth, maxPreferredLogicalWidth)
      }
      let maxPreferredLogicalWidth = box.computeLogicalHeightWithoutLayout()
      return (maxPreferredLogicalWidth, maxPreferredLogicalWidth)
    }

    var (minPreferredLogicalWidth, maxPreferredLogicalWidth) = computeChildIntrinsicLogicalWidths(
      child: child)

    // For non-replaced blocks if the inline size is min|max-content or a definite
    // size the min|max-content contribution is that size plus border, padding and
    // margin https://drafts.csswg.org/css-sizing/#block-intrinsic
    if child.isRenderBlock() {
      let computedInlineSize = child.style().logicalWidth()
      if computedInlineSize.isMaxContent() {
        minPreferredLogicalWidth = maxPreferredLogicalWidth
      } else if computedInlineSize.isMinContent() {
        maxPreferredLogicalWidth = minPreferredLogicalWidth
      }
    }

    return (minPreferredLogicalWidth, maxPreferredLogicalWidth)
  }

  func computeChildIntrinsicLogicalWidths(child: RenderObjectWrapper) -> (LayoutUnit, LayoutUnit) {
    assert(isNativeImpl())
    return (child.minPreferredLogicalWidth(), child.maxPreferredLogicalWidth())
  }

  private func createAnonymousBlockWithStyleAndDisplay(
    document: Document, style: RenderStyleWrapper, display: DisplayType
  ) -> RenderBlockWrapper? {
    assert(isNativeImpl())
    // FIXME: Do we need to convert all our inline displays to block-type in the anonymous logic ?
    var newBox: RenderBlockWrapper? = nil
    if display == .Flex || display == .InlineFlex {
      newBox = CreateRenderer.RenderFlexibleBox(
        type: .FlexibleBox, document: document,
        style: RenderStyleWrapper.createAnonymousStyleWithDisplay(
          parentStyle: style, display: .Flex))
    } else {
      newBox = CreateRenderer.RenderBlockFlow(
        type: .BlockFlow, document: document,
        style: RenderStyleWrapper.createAnonymousStyleWithDisplay(
          parentStyle: style, display: .Block))
    }

    newBox!.initializeStyle()
    return newBox
  }

  func adjustLogicalRightOffsetForLine(_ offsetFromFloats: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    var right = offsetFromFloats

    if style().lineAlign() == .None {
      return right
    }

    // Push in our right offset so that it is aligned with the character grid.
    let layoutState = view().frameView().layoutContext().layoutState()
    if layoutState == nil {
      return right
    }

    let lineGrid = layoutState!.lineGrid()
    if lineGrid == nil || lineGrid!.style().writingMode() != style().writingMode() {
      return right
    }

    // FIXME: Should letter-spacing apply? This is complicated since it doesn't apply at the edge?
    let maxCharWidth = lineGrid!.style().fontCascade().primaryFont().maxCharWidth()
    if maxCharWidth == 0 {
      return right
    }

    let lineGridOffset =
      lineGrid!.isHorizontalWritingMode()
      ? layoutState!.lineGridOffset().width() : layoutState!.lineGridOffset().height()
    let layoutOffset =
      lineGrid!.isHorizontalWritingMode()
      ? layoutState!.layoutOffset().width() : layoutState!.layoutOffset().height()

    // Push in to the nearest character width (truncated so that we pixel snap right).
    // FIXME: Should be patched when subpixel layout lands, since this calculation doesn't have to pixel snap
    // any more (https://bugs.webkit.org/show_bug.cgi?id=79946).
    // FIXME: This is wrong for RTL (https://bugs.webkit.org/show_bug.cgi?id=79945).
    // FIXME: This doesn't work with columns or fragments (https://bugs.webkit.org/show_bug.cgi?id=79942).
    // FIXME: This doesn't work when the inline position of the object isn't set ahead of time.
    // FIXME: Dynamic changes to the font or to the inline position need to result in a deep relayout.
    // (https://bugs.webkit.org/show_bug.cgi?id=79944)
    let remainder = fmodf(
      fmodf((right + layoutOffset - lineGridOffset).float(), maxCharWidth), maxCharWidth)
    right -= ceilf(remainder)
    return right
  }

  func adjustLogicalLeftOffsetForLine(_ offsetFromFloats: LayoutUnit) -> LayoutUnit {
    assert(isNativeImpl())
    var left = offsetFromFloats

    if style().lineAlign() == .None {
      return left
    }

    // Push in our left offset so that it is aligned with the character grid.
    let layoutState = view().frameView().layoutContext().layoutState()
    if layoutState == nil {
      return left
    }

    let lineGrid = layoutState!.lineGrid()
    if lineGrid == nil || lineGrid!.style().writingMode() != style().writingMode() {
      return left
    }

    // FIXME: Should letter-spacing apply? This is complicated since it doesn't apply at the edge?
    let maxCharWidth = lineGrid!.style().fontCascade().primaryFont().maxCharWidth()
    if maxCharWidth == 0 {
      return left
    }

    let lineGridOffset =
      lineGrid!.isHorizontalWritingMode()
      ? layoutState!.lineGridOffset().width() : layoutState!.lineGridOffset().height()
    let layoutOffset =
      lineGrid!.isHorizontalWritingMode()
      ? layoutState!.layoutOffset().width() : layoutState!.layoutOffset().height()

    // Push in to the nearest character width (truncated so that we pixel snap left).
    // FIXME: Should be patched when subpixel layout lands, since this calculation doesn't have to pixel snap
    // any more (https://bugs.webkit.org/show_bug.cgi?id=79946).
    // FIXME: This is wrong for RTL (https://bugs.webkit.org/show_bug.cgi?id=79945).
    // FIXME: This doesn't work with columns or fragments (https://bugs.webkit.org/show_bug.cgi?id=79942).
    // FIXME: This doesn't work when the inline position of the object isn't set ahead of time.
    // FIXME: Dynamic changes to the font or to the inline position need to result in a deep relayout.
    // (https://bugs.webkit.org/show_bug.cgi?id=79944)
    let remainder = fmodf(
      maxCharWidth - fmodf((left + layoutOffset - lineGridOffset).float(), maxCharWidth),
      maxCharWidth)
    left += remainder
    return left
  }

  override func renderName() -> String {
    assert(isNativeImpl())
    if isBody() {
      return "RenderBody"  // FIXME: Temporary hack until we know that the regression tests pass.
    }
    if isFieldset() {
      return "RenderFieldSet"  // FIXME: Remove eventually, but done to keep tests from breaking.
    }
    if isFloating() {
      return "RenderBlock (floating)"
    }
    if isOutOfFlowPositioned() {
      return "RenderBlock (positioned)"
    }
    if isAnonymousBlock() {
      return "RenderBlock (anonymous)"
    }
    // FIXME: Temporary hack while the new generated content system is being implemented.
    if isPseudoElement() {
      return "RenderBlock (generated)"
    }
    if isAnonymous() {
      return "RenderBlock (generated)"
    }
    if isRelativelyPositioned() {
      return "RenderBlock (relative positioned)"
    }
    if isStickilyPositioned() {
      return "RenderBlock (sticky positioned)"
    }
    return "RenderBlock"
  }

  override func isSelfCollapsingBlock() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderBlock_isSelfCollapsingBlock(id()) }
    // We are not self-collapsing if we
    // (a) have a non-zero height according to layout (an optimization to avoid wasting time)
    // (b) are a table,
    // (c) have border/padding,
    // (d) have a min-height
    // (e) have specified that one of our margins can't collapse using a CSS extension
    if logicalHeight() > 0
      || isRenderTable() || borderAndPaddingLogicalHeight().bool()
      || style().logicalMinHeight().isPositive()
    {
      return false
    }

    let logicalHeightLength = style().logicalHeight()
    var hasAutoHeight = logicalHeightLength.isAuto()
    if logicalHeightLength.isPercentOrCalculated() && !document().inQuirksMode() {
      hasAutoHeight = true
      var cb = containingBlock()
      while cb != nil && !(cb is RenderViewWrapper) {
        if cb!.style().logicalHeight().isFixed() || cb!.isRenderTableCell() {
          hasAutoHeight = false
        }
        cb = cb!.containingBlock()
      }
    }

    // If the height is 0 or auto, then whether or not we are a self-collapsing block depends
    // on whether we have content that is all self-collapsing or not.
    if hasAutoHeight
      || ((logicalHeightLength.isFixed() || logicalHeightLength.isPercentOrCalculated())
        && logicalHeightLength.isZero())
    {
      return !createsNewFormattingContext() && !childrenPreventSelfCollapsing()
    }

    return false
  }

  func childrenPreventSelfCollapsing() -> Bool {
    assert(isNativeImpl())
    // Whether or not we collapse is dependent on whether all our normal flow children
    // are also self-collapsing.
    var child = firstChildBox()
    while child != nil {
      if child!.isFloatingOrOutOfFlowPositioned() {
        child = child!.nextSiblingBox()
        continue
      }
      if !child!.isSelfCollapsingBlock() {
        return true
      }
      child = child!.nextSiblingBox()
    }
    return false
  }

  // FIXME-BLOCKFLOW: Remove virtualizaion when all callers have moved to RenderBlockFlow
  func paintFloats(
    paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper, preservePhase: Bool = false
  ) {}

  func paintInlineChildren(paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper) {}

  private func paintContents(paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    assert(isNativeImpl())
    if isSkippedContentRootForRenderElement() {
      return
    }

    if childrenInline() {
      paintInlineChildren(paintInfo: paintInfo, paintOffset: paintOffset)
    } else {
      var newPhase = (paintInfo.phase == .ChildOutlines) ? .Outline : paintInfo.phase
      newPhase = (newPhase == .ChildBlockBackgrounds) ? .ChildBlockBackground : newPhase

      // We don't paint our own background, but we do let the kids paint their backgrounds.
      var paintInfoForChild = paintInfo.deepCopy()
      paintInfoForChild.phase = newPhase
      paintInfoForChild.updateSubtreePaintRootForChildren(renderer: self)

      if paintInfo.eventRegionContext() != nil {
        paintInfoForChild.paintBehavior.update(with: .EventRegionIncludeBackground)
      }

      // FIXME: Paint-time pagination is obsolete and is now only used by embedded WebViews inside AppKit
      // NSViews. Do not add any more code for this.
      let usePrintRect = !view().printRect().isEmpty()
      paintChildren(
        paintInfo: paintInfo, paintOffset: paintOffset, paintInfoForChild: &paintInfoForChild,
        usePrintRect: usePrintRect)
    }
  }

  func paintColumnRules(_ paintInfo: PaintInfoWrapper, _ point: LayoutPointWrapper) {}

  private func paintCaret(
    paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper, type: CaretType
  ) {
    assert(isNativeImpl())
    let shouldPaintCaret = {
      [self] (_ caretPainter: RenderBlockWrapper, _ isContentEditable: Bool) in
      if CPtrToInt(caretPainter.id()) != CPtrToInt(id()) {
        return false
      }

      return isContentEditable || settings().caretBrowsingEnabled()
    }

    switch type {
    case .CursorCaret:
      if let caretPainter = frame().selection().caretRendererWithoutUpdatingLayout() {
        let isContentEditable = frame().selection().selection().hasEditableStyle()

        if shouldPaintCaret(caretPainter, isContentEditable) {
          frame().selection().paintCaret(context: paintInfo.context(), paintOffset: paintOffset)
        }
      }
    case .DragCaret:
      if let caretPainter = page().dragCaretController().caretRenderer() {
        let isContentEditable = page().dragCaretController().isContentEditable()

        if shouldPaintCaret(caretPainter, isContentEditable) {
          page().dragCaretController().paintDragCaret(
            frame: frame(), p: paintInfo.context(), paintOffset: paintOffset)
        }
      }
    }
  }

  private func paintCarets(paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    assert(isNativeImpl())
    if paintInfo.phase == .Foreground {
      paintCaret(paintInfo: paintInfo, paintOffset: paintOffset, type: .CursorCaret)
      paintCaret(paintInfo: paintInfo, paintOffset: paintOffset, type: .DragCaret)
    }
  }

  override func nodeForHitTest() -> NodeWrapper? {
    assert(isNativeImpl())
    switch style().pseudoElementType() {
    // If we're a ::backdrop pseudo-element, we should hit-test to the element that generated it.
    // This matches the behavior that other browsers have.
    case .Backdrop:
      for element in document().topLayerElements() {
        if (*element).containerRenderer() == nil {
          continue
        }
        assert((*element).containerRenderer()!.backdropRenderer() != nil)
        if CPtrToInt((*element).containerRenderer()!.backdropRenderer()!.id()) == CPtrToInt(id()) {
          return *element
        }
      }
      fatalError("Not reached")

    // The view transition pseudo-elements should hit-test to their originating element (the document element).
    case .ViewTransition, .ViewTransitionGroup, .ViewTransitionImagePair:
      return document().documentElement()

    default:
      break
    }

    // If we are in the margins of block elements that are part of a
    // continuation we're actually still inside the enclosing element
    // that was split. Use the appropriate inner node.
    return continuation()?.element() ?? element()
  }

  // FIXME-BLOCKFLOW: Remove virtualization when all callers have moved to RenderBlockFlow
  func hitTestFloats(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ accumulatedOffset: LayoutPointWrapper
  ) -> Bool {
    assert(isNativeImpl())
    return false
  }

  func hitTestContents(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ accumulatedOffset: LayoutPointWrapper,
    _ hitTestAction: HitTestAction
  ) -> Bool {
    assert(isNativeImpl())
    if childrenInline() && !isRenderTable() {
      return hitTestInlineChildren(
        request, &result, locationInContainer, accumulatedOffset, hitTestAction)
    }

    // Hit test our children.
    let childHitTest =
      hitTestAction == .HitTestChildBlockBackgrounds ? .HitTestChildBlockBackground : hitTestAction
    var child = lastChildBox()
    while child != nil {
      let childPoint = flipForWritingModeForChild(child: child!, point: accumulatedOffset)
      if !child!.hasSelfPaintingLayer() && !child!.isFloating()
        && child!.nodeAtPoint(request, &result, locationInContainer, childPoint, childHitTest)
      {
        return true
      }
      child = child!.previousSiblingBox()
    }

    return false
  }

  func hitTestInlineChildren(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ accumulatedOffset: LayoutPointWrapper,
    _ hitTestAction: HitTestAction
  ) -> Bool {
    assert(isNativeImpl())
    return false
  }

  func hitTestChildren(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ adjustedLocation: LayoutPointWrapper,
    _ hitTestAction: HitTestAction
  ) -> Bool {
    assert(isNativeImpl())
    // Hit test descendants first.
    let localOffset = toLayoutSize(point: adjustedLocation)
    let scrolledOffset =
      localOffset - toLayoutSize(point: LayoutPointWrapper(point: scrollPosition()))

    if hitTestAction == .HitTestFloat
      && hitTestFloats(request, &result, locationInContainer, toLayoutPoint(size: scrolledOffset))
    {
      return true
    }
    if hitTestContents(
      request, &result, locationInContainer, toLayoutPoint(size: scrolledOffset), hitTestAction)
    {
      updateHitTestResult(
        result: &result,
        point: flipForWritingMode(position: locationInContainer.point() - localOffset))
      return true
    }
    return false
  }

  private func hitTestExcludedChildrenInBorder(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ accumulatedOffset: LayoutPointWrapper,
    _ hitTestAction: HitTestAction
  ) -> Bool {
    assert(isNativeImpl())
    if !isFieldset() {
      return false
    }

    guard let legend = findFieldsetLegend(),
      legend.isExcludedFromNormalLayout() && !legend.hasSelfPaintingLayer()
    else {
      return false
    }

    let childHitTest =
      hitTestAction == .HitTestChildBlockBackgrounds
      ? HitTestAction.HitTestChildBlockBackground : hitTestAction
    let childPoint = flipForWritingModeForChild(child: legend, point: accumulatedOffset)
    return legend.nodeAtPoint(request, &result, locationInContainer, childPoint, childHitTest)
  }

  func computeBlockPreferredLogicalWidths(
    minLogicalWidth: inout LayoutUnit, maxLogicalWidth: inout LayoutUnit
  ) {
    assert(isNativeImpl())
    assert(!shouldApplyInlineSizeContainment())

    let styleToUse = style()
    let nowrap =
      styleToUse.textWrapMode() == .NoWrap && styleToUse.whiteSpaceCollapse() == .Collapse

    var child = firstChild()
    let containingBlock = containingBlock()
    var floatLeftWidth = LayoutUnit()
    var floatRightWidth = LayoutUnit()

    if let (childMinWidth, childMaxWidth) = computePreferredWidthsForExcludedChildren() {
      minLogicalWidth = max(childMinWidth, minLogicalWidth)
      maxLogicalWidth = max(childMaxWidth, maxLogicalWidth)
    }

    while child != nil {
      // Positioned children don't affect the min/max width. Legends in fieldsets are skipped here
      // since they compute outside of any one layout system. Other children excluded from
      // normal layout are only used with block flows, so it's ok to calculate them here.
      if child!.isOutOfFlowPositioned() || child!.isExcludedAndPlacedInBorder() {
        child = child!.nextSibling()
        continue
      }

      let childStyle = child!.style()
      // Either the box itself of its content avoids floats.
      let childBox = child as? RenderBoxWrapper
      let childAvoidsFloats =
        childBox != nil
        ? childBox!.avoidsFloats() || (childBox!.isAnonymousBlock() && childBox!.childrenInline())
        : false
      if child!.isFloating() || childAvoidsFloats {
        let floatTotalWidth = floatLeftWidth + floatRightWidth
        let childUsedClear = RenderStyleWrapper.usedClear(renderer: child!)
        if childUsedClear == .Left || childUsedClear == .Both {
          maxLogicalWidth = max(floatTotalWidth, maxLogicalWidth)
          floatLeftWidth = LayoutUnit(value: 0)
        }
        if childUsedClear == .Right || childUsedClear == .Both {
          maxLogicalWidth = max(floatTotalWidth, maxLogicalWidth)
          floatRightWidth = LayoutUnit(value: 0)
        }
      }

      // A margin basically has three types: fixed, percentage, and auto (variable).
      // Auto and percentage margins simply become 0 when computing min/max width.
      // Fixed margins can be added in as is.
      let startMarginLength = childStyle.marginStartUsing(otherStyle: styleToUse)
      let endMarginLength = childStyle.marginEndUsing(otherStyle: styleToUse)
      var margin = LayoutUnit()
      var marginStart = LayoutUnit()
      var marginEnd = LayoutUnit()
      if startMarginLength.isFixed() {
        marginStart += startMarginLength.value()
      }
      if endMarginLength.isFixed() {
        marginEnd += endMarginLength.value()
      }
      margin = marginStart + marginEnd

      let (childMinPreferredLogicalWidth, childMaxPreferredLogicalWidth) =
        computeChildPreferredLogicalWidths(child: child!)

      var w = childMinPreferredLogicalWidth + margin
      minLogicalWidth = max(w, minLogicalWidth)

      // IE ignores tables for calculation of nowrap. Makes some sense.
      if nowrap && !child!.isRenderTable() {
        maxLogicalWidth = max(w, maxLogicalWidth)
      }

      w = childMaxPreferredLogicalWidth + margin

      if !child!.isFloating() {
        if childAvoidsFloats {
          // Determine a left and right max value based off whether or not the floats can fit in the
          // margins of the object.  For negative margins, we will attempt to overlap the float if the negative margin
          // is smaller than the float width.
          let ltr =
            containingBlock != nil
            ? containingBlock!.style().isLeftToRightDirection()
            : styleToUse.isLeftToRightDirection()
          let marginLogicalLeft = ltr ? marginStart : marginEnd
          let marginLogicalRight = ltr ? marginEnd : marginStart
          let maxLeft =
            marginLogicalLeft > 0
            ? max(floatLeftWidth, marginLogicalLeft) : floatLeftWidth + marginLogicalLeft
          let maxRight =
            marginLogicalRight > 0
            ? max(floatRightWidth, marginLogicalRight) : floatRightWidth + marginLogicalRight
          w = childMaxPreferredLogicalWidth + maxLeft + maxRight
          w = max(w, floatLeftWidth + floatRightWidth)
        } else {
          maxLogicalWidth = max(floatLeftWidth + floatRightWidth, maxLogicalWidth)
        }
        floatLeftWidth = LayoutUnit(value: 0)
        floatRightWidth = LayoutUnit(value: 0)
      }

      if child!.isFloating() {
        if RenderStyleWrapper.usedFloat(renderer: child!) == .Left {
          floatLeftWidth += w
        } else {
          floatRightWidth += w
        }
      } else {
        maxLogicalWidth = max(w, maxLogicalWidth)
      }

      child = child!.nextSibling()
    }

    // Always make sure these values are non-negative.
    minLogicalWidth = max(LayoutUnit(value: 0), minLogicalWidth)
    maxLogicalWidth = max(LayoutUnit(value: 0), maxLogicalWidth)

    maxLogicalWidth = max(floatLeftWidth + floatRightWidth, maxLogicalWidth)
  }

  func scrollbarsChanged(_ horizontalScrollbarChanged: Bool, _ verticalScrollbarChanged: Bool) {
    assert(isNativeImpl())
  }

  override func absoluteQuads(_ quads: inout [FloatQuad], _ wasFixed: inout Bool?) {
    assert(isNativeImpl())
    if continuation() == nil {
      absoluteQuadsIgnoringContinuation(
        FloatRectWrapper(location: FloatPoint(), size: size().FloatSize()), &quads, &wasFixed)
      return
    }
    // For blocks inside inlines, we include margins so that we run right up to the inline boxes
    // above and below us (thus getting merged with them to form a single irregular shape).
    let logicalRect = FloatRectWrapper(
      x: 0, y: -collapsedMarginBefore().toFloat(), width: width().toFloat(),
      height: (height() + collapsedMarginBefore() + collapsedMarginAfter()).toFloat())
    absoluteQuadsIgnoringContinuation(logicalRect, &quads, &wasFixed)
    collectAbsoluteQuadsForContinuation(&quads, &wasFixed)
  }

  override final func absoluteQuadsIgnoringContinuation(
    _ logicalRect: FloatRectWrapper, _ quads: inout [FloatQuad], _ wasFixed: inout Bool?
  ) {
    assert(isNativeImpl())
    // FIXME: This is wrong for block-flows that are horizontal.
    // https://bugs.webkit.org/show_bug.cgi?id=46781
    let fragmentedFlow = enclosingFragmentedFlow()
    if fragmentedFlow == nil || !fragmentedFlow!.absoluteQuadsForBox(&quads, &wasFixed, self) {
      quads.append(localToAbsoluteQuad(FloatQuad(inRect: logicalRect), .UseTransforms, &wasFixed))
    }
  }

  override final func rectWithOutlineForRepaint(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ outlineWidth: LayoutUnit
  ) -> LayoutRectWrapper {
    assert(isNativeImpl())
    var r = super.rectWithOutlineForRepaint(repaintContainer, outlineWidth)
    if isContinuation() {
      r.inflateY(dy: collapsedMarginBefore())  // FIXME: This is wrong for block-flows that are horizontal.
    }
    return r
  }

  override final func outlineStyleForRepaint() -> RenderStyleWrapper {
    if let continuation = continuation() {
      return continuation.style()
    }
    return super.outlineStyleForRepaint()
  }

  override final func shouldPaintSelectionGaps() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderBlock_shouldPaintSelectionGaps(id()) }
    return selectionState() != .None && style().usedVisibility() == .Visible && isSelectionRoot()
  }

  private func paintContinuationOutlines(info: PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    assert(isNativeImpl())
    guard let continuations = continuationOutlineTable.removeValue(forKey: CPtrToInt(id())) else {
      return
    }

    var accumulatedPaintOffset = paintOffset
    // Paint each continuation outline.
    for flow in continuations {
      // Need to add in the coordinates of the intervening blocks.
      var block = flow.containingBlock()
      while block != nil && CPtrToInt(block!.id()) != CPtrToInt(id()) {
        accumulatedPaintOffset.moveBy(offset: block!.location())
        block = block!.containingBlock()
      }
      assert(block != nil)
      flow.paintOutline(paintInfo: info, paintOffset: accumulatedPaintOffset)
    }
  }

  // FIXME-BLOCKFLOW: Remove virtualizaion when all callers have moved to RenderBlockFlow
  func positionForPointWithInlineChildren(
    _ pointInLogicalContents: LayoutPointWrapper, _ source: HitTestSource,
    _ fragment: RenderFragmentContainerWrapper?
  ) -> VisiblePosition {
    fatalError("Not reached")
  }

  private func removePositionedObjectsIfNeeded(
    oldStyle: RenderStyleWrapper, newStyle: RenderStyleWrapper
  ) {
    assert(isNativeImpl())
    let hadTransform = oldStyle.hasTransformRelatedProperty()
    let willHaveTransform = newStyle.hasTransformRelatedProperty()
    let hadLayoutContainment = oldStyle.containsLayout()
    let willHaveLayoutContainment = newStyle.containsLayout()
    if oldStyle.position() == newStyle.position() && hadTransform == willHaveTransform
      && hadLayoutContainment == willHaveLayoutContainment
    {
      return
    }

    // We are no longer the containing block for out-of-flow descendants.
    var outOfFlowDescendantsHaveNewContainingBlock =
      (hadTransform && !willHaveTransform) || (newStyle.position() == .Static && !willHaveTransform)
    if hadLayoutContainment != willHaveLayoutContainment {
      outOfFlowDescendantsHaveNewContainingBlock =
        hadLayoutContainment && !willHaveLayoutContainment
    }
    if outOfFlowDescendantsHaveNewContainingBlock {
      // Our out-of-flow descendants will be inserted into a new containing block's positioned objects list during the next layout.
      removePositionedObjects(
        newContainingBlockCandidate: nil, containingBlockState: .NewContainingBlock)
      return
    }

    // We are a new containing block.
    if oldStyle.position() == .Static && !hadTransform {
      // Remove our absolutely positioned descendants from their current containing block.
      // They will be inserted into our positioned objects list during layout.
      var containingBlock = parent()
      while containingBlock != nil && !(containingBlock is RenderViewWrapper)
        && (containingBlock!.style().position() == .Static
          || (containingBlock!.isInline() && !containingBlock!.isReplacedOrInlineBlock()))
      {
        if containingBlock!.style().position() == .Relative && containingBlock!.isInline()
          && !containingBlock!.isReplacedOrInlineBlock()
        {
          containingBlock = containingBlock!.containingBlock()
          break
        }
        containingBlock = containingBlock!.parent()
      }
      if let renderBlock = containingBlock as? RenderBlockWrapper {
        renderBlock.removePositionedObjects(
          newContainingBlockCandidate: self, containingBlockState: .NewContainingBlock)
      }
    }
  }

  private func paintDebugBoxShadowIfApplicable(
    context: GraphicsContextWrapper, paintRect: LayoutRectWrapper
  ) {
    assert(isNativeImpl())
    // FIXME: Use a more generic, modern-layout wide setting instead.
    if !settings().legacyLineLayoutVisualCoverageEnabled() {
      return
    }

    guard let flexBox = self as? RenderFlexibleBoxWrapper else { return }

    let shadowExtent: UInt64 = 3
    let stateSaver = GraphicsContextStateSaver(context: context)
    use(stateSaver)

    var shadowRect = paintRect
    shadowRect.inflate(d: shadowExtent)
    context.clip(rect: shadowRect.FloatRect())
    context.setDropShadow(
      dropShadow: GraphicsDropShadow(
        offset: FloatSize(width: -shadowRect.width().float(), height: 0), radius: 30,
        color: flexBox.hasModernLayout()
          ? ColorWrapper(SRGBA(red: 0, green: 180, blue: 230, alpha: 200))
          : ColorWrapper(SRGBA(red: 200, green: 100, blue: 100, alpha: 200)),
        radiusMode: .Default))
    context.clipOut(rect: paintRect.FloatRect())
    shadowRect.move(dx: shadowRect.width(), dy: 0)
    context.fillRect(rect: shadowRect.FloatRect(), color: ColorWrapper.black)
  }

  func dirtyForLayoutFromPercentageHeightDescendants() {
    assert(isNativeImpl())
    if percentHeightDescendantsMap == nil {
      return
    }

    let descendants = percentHeightDescendantsMap!.get(self, nil)
    if descendants == nil {
      return
    }

    for descendant in descendants! {
      // Let's not dirty the height perecentage descendant when it has an absolutely positioned containing block ancestor. We should be able to dirty such boxes through the regular invalidation logic.
      var descendantNeedsLayout = true
      var ancestor = descendant.containingBlock()
      while ancestor != nil && CPtrToInt(ancestor!.id()) != CPtrToInt(id()) {
        if ancestor!.isOutOfFlowPositioned() {
          descendantNeedsLayout = false
          break
        }
        ancestor = ancestor!.containingBlock()
      }
      if !descendantNeedsLayout {
        continue
      }

      var renderer: RenderElementWrapper = descendant
      while CPtrToInt(renderer.id()) != CPtrToInt(id()) {
        if renderer.normalChildNeedsLayout() {
          break
        }
        renderer.setChildNeedsLayout(markParents: .MarkOnlyThis)

        // If the width of an image is affected by the height of a child (e.g., an image with an aspect ratio),
        // then we have to dirty preferred widths, since even enclosing blocks can become dirty as a result.
        // (A horizontal flexbox that contains an inline image wrapped in an anonymous block for example.)
        if renderer.hasIntrinsicAspectRatio() || renderer.style().hasAspectRatio() {
          renderer.setPreferredLogicalWidthsDirty(shouldBeDirty: true)
        }
        renderer = renderer.container()!
      }
    }
  }

  private func getBlockRareData() -> RenderBlockRareData? {
    assert(isNativeImpl())
    if !renderBlockHasRareData {
      return nil
    }
    return RenderBlockWrapper.rareDataMap[ObjectIdentifier(self)]
  }

  func ensureBlockRareData() -> RenderBlockRareData {
    assert(isNativeImpl())
    if let rareData = RenderBlockWrapper.rareDataMap[ObjectIdentifier(self)] {
      return rareData
    }
    renderBlockHasRareData = true
    let rareData = RenderBlockRareData()
    RenderBlockWrapper.rareDataMap[ObjectIdentifier(self)] = rareData
    return rareData
  }

  func recomputeLogicalWidth() -> Bool {
    assert(isNativeImpl())
    let oldWidth = logicalWidth()

    updateLogicalWidth()

    let hasBorderOrPaddingLogicalWidthChanged = hasBorderOrPaddingLogicalWidthChanged()
    setShouldForceRelayoutChildren(b: false)

    return oldWidth != logicalWidth() || hasBorderOrPaddingLogicalWidthChanged
  }

  override func offsetFromLogicalTopOfFirstPage() -> LayoutUnit {
    assert(isNativeImpl())
    let layoutState = view().frameView().layoutContext().layoutState()
    if layoutState != nil && !layoutState!.isPaginated() {
      return LayoutUnit(value: 0)
    }

    if let fragmentedFlow = enclosingFragmentedFlow() {
      return fragmentedFlow.offsetFromLogicalTopOfFirstFragment(currentBlock: self)
    }

    if layoutState != nil {
      assert(CPtrToInt(layoutState!.renderer()?.id()) == CPtrToInt(id()))

      let offsetDelta = layoutState!.layoutOffset() - layoutState!.pageOffset()
      return isHorizontalWritingMode() ? offsetDelta.height() : offsetDelta.width()
    }

    fatalError("Not reached")
  }

  func fragmentAtBlockOffset(blockOffset: LayoutUnit) -> RenderFragmentContainerWrapper? {
    assert(isNativeImpl())
    if let fragmentedFlow = enclosingFragmentedFlow(), fragmentedFlow.hasValidFragmentInfo() {
      return fragmentedFlow.fragmentAtBlockOffset(
        clampBox: self, offset: offsetFromLogicalTopOfFirstPage() + blockOffset,
        extendLastFragment: true)
    }
    return nil
  }

  deinit {
    // Blocks can be added to the rare data map during willBeDestroyed(), so this code can't move
    // there.
    if renderBlockHasRareData {
      RenderBlockWrapper.rareDataMap.removeValue(forKey: ObjectIdentifier(self))
    }
  }

  // Used to store state between styleWillChange and styleDidChange
  static var canPropagateFloatIntoSibling = false

  private static var rareDataMap = [ObjectIdentifier: RenderBlockRareData]()

  func clipOutFloatingObjects(
    _ arg0: RenderBlockWrapper, _ arg1: PaintInfoWrapper?, _ arg2: LayoutPointWrapper,
    _ arg3: LayoutSizeWrapper
  ) {
  }

  func inlineSelectionGaps(
    rootBlock: RenderBlockWrapper, rootBlockPhysicalPosition: LayoutPointWrapper,
    offsetFromRootBlock: LayoutSizeWrapper, lastLogicalTop: inout LayoutUnit,
    lastLogicalLeft: inout LayoutUnit, lastLogicalRight: inout LayoutUnit,
    _ arg6: LogicalSelectionOffsetCaches, _ arg7: PaintInfoWrapper?
  ) -> GapRects {
    assert(isNativeImpl())
    assertionFailure()
    return GapRects()
  }
}

// Generated by Tools/Scripts/scion-translate.
extension RenderBlockWrapper {
  func selectionGapRectsForRepaint(repaintContainer: RenderLayerModelObjectWrapper?) -> GapRects {
    assert(isNativeImpl())
    assert(!needsLayout())
    if !shouldPaintSelectionGaps() {
      return GapRects()
    }
    let containerPoint = localToContainerPoint(
      localPoint: FloatPoint(), container: repaintContainer, mode: [.UseTransforms])
    let offsetFromRepaintContainer = LayoutPointWrapper(
      size: containerPoint - toFloatSize(a: FloatPoint(p: scrollPosition())))
    let cache = LogicalSelectionOffsetCaches(rootBlock: self)
    var lastTop = LayoutUnit()
    var lastLeft = logicalLeftSelectionOffset(rootBlock: self, position: lastTop, cache: cache)
    var lastRight = logicalRightSelectionOffset(rootBlock: self, position: lastTop, cache: cache)
    return selectionGaps(
      rootBlock: self, rootBlockPhysicalPosition: offsetFromRepaintContainer,
      offsetFromRootBlock: LayoutSizeWrapper(size: IntSize()), lastLogicalTop: &lastTop,
      lastLogicalLeft: &lastLeft, lastLogicalRight: &lastRight, cache: cache)
  }

  func paintSelection(paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    assert(isNativeImpl())
    if shouldPaintSelectionGaps() && paintInfo.phase == .Foreground {
      let cache = LogicalSelectionOffsetCaches(rootBlock: self)
      var lastTop = LayoutUnit()
      var lastLeft = logicalLeftSelectionOffset(rootBlock: self, position: lastTop, cache: cache)
      var lastRight = logicalRightSelectionOffset(rootBlock: self, position: lastTop, cache: cache)
      let stateSaver = GraphicsContextStateSaver(context: paintInfo.context())
      defer { use(stateSaver) }
      var gapRectsBounds =
        (selectionGaps(
          rootBlock: self, rootBlockPhysicalPosition: paintOffset,
          offsetFromRootBlock: LayoutSizeWrapper(), lastLogicalTop: &lastTop,
          lastLogicalLeft: &lastLeft, lastLogicalRight: &lastRight, cache: cache,
          paintInfo: paintInfo)).toLayoutRect()
      if !gapRectsBounds.isEmpty() {
        if let layer = enclosingLayer() {
          gapRectsBounds.moveBy(offset: -paintOffset)
          if !hasLayer() {
            var localBounds = gapRectsBounds
            flipForWritingMode(rect: &localBounds)
            gapRectsBounds = LayoutRectWrapper(
              rect: localToContainerQuad(
                localQuad: FloatQuad(inRect: localBounds.FloatRect()), container: layer.renderer()
              ).enclosingBoundingBox())
            if layer.renderer().isRenderBox() {
              gapRectsBounds.moveBy(
                offset: LayoutPointWrapper(point: layer.renderBox()!.scrollPosition()))
            }
          }
          layer.addBlockSelectionGapsBounds(gapRectsBounds)
        }
      }
    }
  }

  func logicalRectToPhysicalRect(
    rootBlockPhysicalPosition: LayoutPointWrapper, logicalRect: LayoutRectWrapper
  ) -> LayoutRectWrapper {
    assert(isNativeImpl())
    var result = LayoutRectWrapper()
    if isHorizontalWritingMode() {
      result = logicalRect
    } else {
      result = LayoutRectWrapper(
        x: logicalRect.y(), y: logicalRect.x(), width: logicalRect.height(),
        height: logicalRect.width())
    }
    flipForWritingMode(rect: &result)
    result.moveBy(offset: rootBlockPhysicalPosition)
    return result
  }

  func selectionGaps(
    rootBlock: RenderBlockWrapper, rootBlockPhysicalPosition: LayoutPointWrapper,
    offsetFromRootBlock: LayoutSizeWrapper, lastLogicalTop: inout LayoutUnit,
    lastLogicalLeft: inout LayoutUnit, lastLogicalRight: inout LayoutUnit,
    cache: LogicalSelectionOffsetCaches, paintInfo: PaintInfoWrapper? = nil
  ) -> GapRects {
    assert(isNativeImpl())
    // IMPORTANT: Callers of this method that intend for painting to happen need to do a save/restore.
    // Clip out floating and positioned objects when painting selection gaps.
    if paintInfo != nil {
      // Note that we don't clip out overflow for positioned objects.  We just stick to the border box.
      var flippedBlockRect = LayoutRectWrapper(
        x: offsetFromRootBlock.width(), y: offsetFromRootBlock.height(), width: width(),
        height: height())
      rootBlock.flipForWritingMode(rect: &flippedBlockRect)
      flippedBlockRect.moveBy(offset: rootBlockPhysicalPosition)
      clipOutPositionedObjects(
        paintInfo: paintInfo, offset: flippedBlockRect.location(),
        positionedObjects: positionedObjects())
      if isBody() || isDocumentElementRenderer() {
        // The <body> must make sure to examine its containingBlock's positioned objects.
        var cb: RenderBlockWrapper? = containingBlock()
        while cb != nil && !(cb! is RenderViewWrapper) {
          clipOutPositionedObjects(
            paintInfo: paintInfo, offset: LayoutPointWrapper(x: cb!.x(), y: cb!.y()),
            positionedObjects: cb!.positionedObjects())
          cb = cb!.containingBlock()
        }
        // FIXME: Not right for flipped writing modes.
      }
      clipOutFloatingObjects(rootBlock, paintInfo, rootBlockPhysicalPosition, offsetFromRootBlock)
    }
    // FIXME: overflow: auto/scroll fragments need more math here, since painting in the border box is different from painting in the padding box (one is scrolled, the other is
    // fixed).
    var result = GapRects()
    if !isRenderBlockFlow() {
      return result
    }
    if isTransformed() || style().columnSpan() == .All || isRenderFragmentedFlow() {
      // FIXME: We should learn how to gap fill multiple columns and transforms eventually.
      lastLogicalTop =
        blockDirectionOffset(rootBlock: rootBlock, offsetFromRootBlock: offsetFromRootBlock)
        + logicalHeight()
      lastLogicalLeft = logicalLeftSelectionOffset(
        rootBlock: rootBlock, position: logicalHeight(), cache: cache)
      lastLogicalRight = logicalRightSelectionOffset(
        rootBlock: rootBlock, position: logicalHeight(), cache: cache)
      return result
    }
    if childrenInline() {
      result = inlineSelectionGaps(
        rootBlock: rootBlock, rootBlockPhysicalPosition: rootBlockPhysicalPosition,
        offsetFromRootBlock: offsetFromRootBlock, lastLogicalTop: &lastLogicalTop,
        lastLogicalLeft: &lastLogicalLeft, lastLogicalRight: &lastLogicalRight, cache, paintInfo)
    } else {
      result = blockSelectionGaps(
        rootBlock: rootBlock, rootBlockPhysicalPosition: rootBlockPhysicalPosition,
        offsetFromRootBlock: offsetFromRootBlock, lastLogicalTop: &lastLogicalTop,
        lastLogicalLeft: &lastLogicalLeft, lastLogicalRight: &lastLogicalRight, cache: cache,
        paintInfo: paintInfo)
    }
    // Fill the vertical gap all the way to the bottom of our block if the selection extends past our block.
    if CPtrToInt(rootBlock.id()) == CPtrToInt(self.id())
      && (selectionState() != .Both && selectionState() != .End)
    {
      result.uniteCenter(
        r: blockSelectionGap(
          rootBlock: rootBlock, rootBlockPhysicalPosition: rootBlockPhysicalPosition,
          offsetFromRootBlock: offsetFromRootBlock, lastLogicalTop: lastLogicalTop,
          lastLogicalLeft: lastLogicalLeft, lastLogicalRight: lastLogicalRight,
          logicalBottom: logicalHeight(), cache: cache, paintInfo: paintInfo))
    }
    return result
  }

  func blockSelectionGaps(
    rootBlock: RenderBlockWrapper, rootBlockPhysicalPosition: LayoutPointWrapper,
    offsetFromRootBlock: LayoutSizeWrapper, lastLogicalTop: inout LayoutUnit,
    lastLogicalLeft: inout LayoutUnit, lastLogicalRight: inout LayoutUnit,
    cache: LogicalSelectionOffsetCaches, paintInfo: PaintInfoWrapper?
  ) -> GapRects {
    assert(isNativeImpl())
    var result = GapRects()
    // Jump right to the first block child that contains some selected objects.
    var curr: RenderBoxWrapper?
    curr = firstChildBox()
    while curr != nil && curr!.selectionState() == .None {
      curr = curr!.nextSiblingBox()
    }
    if curr == nil {
      return result
    }
    let childCache = LogicalSelectionOffsetCaches(block: self, cache: cache)
    var sawSelectionEnd: Bool = false
    while curr != nil && !sawSelectionEnd {
      var childState = curr!.selectionState()
      if childState == .Both || childState == .End {
        sawSelectionEnd = true
      }
      if curr!.isFloatingOrOutOfFlowPositioned() {
        curr = curr!.nextSiblingBox()
        continue
      }
      // We must be a normal flow object in order to even be considered.
      if curr!.isInFlowPositioned() && curr!.hasLayer() {
        // If the relposition offset is anything other than 0, then treat this just like an absolute positioned element.
        // Just disregard it completely.
        let relOffset = curr!.layer()!.offsetForInFlowPosition()
        if relOffset.width().bool() || relOffset.height().bool() {
          curr = curr!.nextSiblingBox()
          continue
        }
      }
      let paintsOwnSelection: Bool = curr!.shouldPaintSelectionGaps() || curr!.isRenderTable()
      // FIXME: Eventually we won't special-case table like this.
      let fillBlockGaps: Bool =
        paintsOwnSelection || (curr!.canBeSelectionLeaf() && childState != .None)
      if fillBlockGaps {
        // We need to fill the vertical gap above this object.
        if childState == .End || childState == .Inside {
          // Fill the gap above the object.
          result.uniteCenter(
            r: blockSelectionGap(
              rootBlock: rootBlock, rootBlockPhysicalPosition: rootBlockPhysicalPosition,
              offsetFromRootBlock: offsetFromRootBlock, lastLogicalTop: lastLogicalTop,
              lastLogicalLeft: lastLogicalLeft, lastLogicalRight: lastLogicalRight,
              logicalBottom: curr!.logicalTop(), cache: cache, paintInfo: paintInfo))
        }
        // Only fill side gaps for objects that paint their own selection if we know for sure the selection is going to extend all the way *past*
        // our object.  We know this if the selection did not end inside our object.
        if paintsOwnSelection && (childState == .Start || sawSelectionEnd) {
          childState = .None
        }
        // Fill side gaps on this object based off its state.
        var leftGap: Bool = false
        var rightGap: Bool = false
        getSelectionGapInfo(state: childState, leftGap: &leftGap, rightGap: &rightGap)
        if leftGap {
          result.uniteLeft(
            r: logicalLeftSelectionGap(
              rootBlock: rootBlock, rootBlockPhysicalPosition: rootBlockPhysicalPosition,
              offsetFromRootBlock: offsetFromRootBlock, selObj: self,
              logicalLeft: curr!.logicalLeft(), logicalTop: curr!.logicalTop(),
              logicalHeight: curr!.logicalHeight(), cache: cache, paintInfo: paintInfo))
        }
        if rightGap {
          result.uniteRight(
            r: logicalRightSelectionGap(
              rootBlock: rootBlock, rootBlockPhysicalPosition: rootBlockPhysicalPosition,
              offsetFromRootBlock: offsetFromRootBlock, selObj: self,
              logicalRight: curr!.logicalRight(), logicalTop: curr!.logicalTop(),
              logicalHeight: curr!.logicalHeight(), cache: cache, paintInfo: paintInfo))
        }
        // Update lastLogicalTop to be just underneath the object.  lastLogicalLeft and lastLogicalRight extend as far as
        // they can without bumping into floating or positioned objects.  Ideally they will go right up
        // to the border of the root selection block.
        lastLogicalTop =
          blockDirectionOffset(rootBlock: rootBlock, offsetFromRootBlock: offsetFromRootBlock)
          + curr!.logicalBottom()
        lastLogicalLeft = logicalLeftSelectionOffset(
          rootBlock: rootBlock, position: curr!.logicalBottom(), cache: cache)
        lastLogicalRight = logicalRightSelectionOffset(
          rootBlock: rootBlock, position: curr!.logicalBottom(), cache: cache)
      } else if childState != .None {
        if let renderBlock = curr! as? RenderBlockWrapper {
          // We must be a block that has some selected object inside it, so recur.
          result.unite(
            o: renderBlock.selectionGaps(
              rootBlock: rootBlock, rootBlockPhysicalPosition: rootBlockPhysicalPosition,
              offsetFromRootBlock: LayoutSizeWrapper(
                width: offsetFromRootBlock.width() + curr!.x(),
                height: offsetFromRootBlock.height() + curr!.y()), lastLogicalTop: &lastLogicalTop,
              lastLogicalLeft: &lastLogicalLeft, lastLogicalRight: &lastLogicalRight,
              cache: childCache, paintInfo: paintInfo))
        }
      }
      curr = curr!.nextSiblingBox()
    }
    return result
  }

  func blockSelectionGap(
    rootBlock: RenderBlockWrapper, rootBlockPhysicalPosition: LayoutPointWrapper,
    offsetFromRootBlock: LayoutSizeWrapper, lastLogicalTop: LayoutUnit, lastLogicalLeft: LayoutUnit,
    lastLogicalRight: LayoutUnit, logicalBottom: LayoutUnit, cache: LogicalSelectionOffsetCaches,
    paintInfo: PaintInfoWrapper?
  ) -> LayoutRectWrapper {
    assert(isNativeImpl())
    let logicalTop = lastLogicalTop
    let logicalHeight =
      blockDirectionOffset(rootBlock: rootBlock, offsetFromRootBlock: offsetFromRootBlock)
      + logicalBottom - logicalTop
    if logicalHeight <= Int32(0) {
      return LayoutRectWrapper()
    }
    // Get the selection offsets for the bottom of the gap
    let logicalLeft = max(
      lastLogicalLeft,
      logicalLeftSelectionOffset(rootBlock: rootBlock, position: logicalBottom, cache: cache))
    let logicalRight = min(
      lastLogicalRight,
      logicalRightSelectionOffset(rootBlock: rootBlock, position: logicalBottom, cache: cache))
    let logicalWidth = logicalRight - logicalLeft
    if logicalWidth <= Int32(0) {
      return LayoutRectWrapper()
    }
    let gapRect = rootBlock.logicalRectToPhysicalRect(
      rootBlockPhysicalPosition: rootBlockPhysicalPosition,
      logicalRect: LayoutRectWrapper(
        x: logicalLeft, y: logicalTop, width: logicalWidth, height: logicalHeight))
    if paintInfo != nil {
      paintInfo!.context().fillRect(
        rect: snapRectToDevicePixels(
          rect: gapRect, pixelSnappingFactor: document().deviceScaleFactor()),
        color: selectionBackgroundColor())
    }
    return gapRect
  }

  func logicalLeftSelectionGap(
    rootBlock: RenderBlockWrapper, rootBlockPhysicalPosition: LayoutPointWrapper,
    offsetFromRootBlock: LayoutSizeWrapper, selObj: RenderElementWrapper?, logicalLeft: LayoutUnit,
    logicalTop: LayoutUnit, logicalHeight: LayoutUnit, cache: LogicalSelectionOffsetCaches,
    paintInfo: PaintInfoWrapper?
  ) -> LayoutRectWrapper {
    assert(isNativeImpl())
    let rootBlockLogicalTop =
      blockDirectionOffset(rootBlock: rootBlock, offsetFromRootBlock: offsetFromRootBlock)
      + logicalTop
    let rootBlockLogicalLeft = max(
      logicalLeftSelectionOffset(rootBlock: rootBlock, position: logicalTop, cache: cache),
      logicalLeftSelectionOffset(
        rootBlock: rootBlock, position: logicalTop + logicalHeight, cache: cache))
    let rootBlockLogicalRight = min(
      inlineDirectionOffset(rootBlock: rootBlock, offsetFromRootBlock: offsetFromRootBlock)
        + logicalLeft,
      min(
        logicalRightSelectionOffset(rootBlock: rootBlock, position: logicalTop, cache: cache),
        logicalRightSelectionOffset(
          rootBlock: rootBlock, position: logicalTop + logicalHeight, cache: cache)))
    let rootBlockLogicalWidth = rootBlockLogicalRight - rootBlockLogicalLeft
    if rootBlockLogicalWidth <= Int32(0) {
      return LayoutRectWrapper()
    }
    let gapRect = rootBlock.logicalRectToPhysicalRect(
      rootBlockPhysicalPosition: rootBlockPhysicalPosition,
      logicalRect: LayoutRectWrapper(
        x: rootBlockLogicalLeft, y: rootBlockLogicalTop, width: rootBlockLogicalWidth,
        height: logicalHeight))
    if paintInfo != nil {
      paintInfo!.context().fillRect(
        rect: snapRectToDevicePixels(
          rect: gapRect, pixelSnappingFactor: document().deviceScaleFactor()),
        color: selObj!.selectionBackgroundColor())
    }
    return gapRect
  }

  func logicalRightSelectionGap(
    rootBlock: RenderBlockWrapper, rootBlockPhysicalPosition: LayoutPointWrapper,
    offsetFromRootBlock: LayoutSizeWrapper, selObj: RenderElementWrapper?, logicalRight: LayoutUnit,
    logicalTop: LayoutUnit, logicalHeight: LayoutUnit, cache: LogicalSelectionOffsetCaches,
    paintInfo: PaintInfoWrapper?
  ) -> LayoutRectWrapper {
    assert(isNativeImpl())
    let rootBlockLogicalTop =
      blockDirectionOffset(rootBlock: rootBlock, offsetFromRootBlock: offsetFromRootBlock)
      + logicalTop
    let rootBlockLogicalLeft = max(
      inlineDirectionOffset(rootBlock: rootBlock, offsetFromRootBlock: offsetFromRootBlock)
        + logicalRight,
      max(
        logicalLeftSelectionOffset(rootBlock: rootBlock, position: logicalTop, cache: cache),
        logicalLeftSelectionOffset(
          rootBlock: rootBlock, position: logicalTop + logicalHeight, cache: cache)))
    let rootBlockLogicalRight = min(
      logicalRightSelectionOffset(rootBlock: rootBlock, position: logicalTop, cache: cache),
      logicalRightSelectionOffset(
        rootBlock: rootBlock, position: logicalTop + logicalHeight, cache: cache))
    let rootBlockLogicalWidth = rootBlockLogicalRight - rootBlockLogicalLeft
    if rootBlockLogicalWidth <= Int32(0) {
      return LayoutRectWrapper()
    }
    let gapRect = rootBlock.logicalRectToPhysicalRect(
      rootBlockPhysicalPosition: rootBlockPhysicalPosition,
      logicalRect: LayoutRectWrapper(
        x: rootBlockLogicalLeft, y: rootBlockLogicalTop, width: rootBlockLogicalWidth,
        height: logicalHeight))
    if paintInfo != nil {
      paintInfo!.context().fillRect(
        rect: snapRectToDevicePixels(
          rect: gapRect, pixelSnappingFactor: document().deviceScaleFactor()),
        color: selObj!.selectionBackgroundColor())
    }
    return gapRect
  }

  func getSelectionGapInfo(
    state: RenderObjectWrapper.HighlightState, leftGap: inout Bool, rightGap: inout Bool
  ) {
    assert(isNativeImpl())
    let ltr: Bool = style().isLeftToRightDirection()
    leftGap = (state == .Inside) || (state == .End && ltr) || (state == .Start && !ltr)
    rightGap = (state == .Inside) || (state == .Start && ltr) || (state == .End && !ltr)
  }

  func logicalLeftSelectionOffset(
    rootBlock: RenderBlockWrapper, position: LayoutUnit, cache: LogicalSelectionOffsetCaches
  ) -> LayoutUnit {
    assert(isNativeImpl())
    var logicalLeft = logicalLeftOffsetForLine(position: position)
    if logicalLeft == logicalLeftOffsetForContent() {
      if CPtrToInt(rootBlock.id()) != CPtrToInt(self.id()) {
        var containingBlockInfo = cache.containingBlockInfo(block: self)
        return containingBlockInfo.logicalLeftSelectionOffset(
          rootBlock: rootBlock, position: position + logicalTop())
      }
      return logicalLeft
    }
    var cb: RenderBlockWrapper? = self
    var currentCache: LogicalSelectionOffsetCaches? = cache
    while CPtrToInt(cb?.id()) != CPtrToInt(rootBlock.id()) {
      logicalLeft += cb!.logicalLeft()
      assert(currentCache != nil)
      let info = currentCache!.containingBlockInfo(block: cb!)
      cb = info.block()
      if cb == nil {
        break
      }
      currentCache = info.cache()
    }
    return logicalLeft
  }

  func logicalRightSelectionOffset(
    rootBlock: RenderBlockWrapper, position: LayoutUnit, cache: LogicalSelectionOffsetCaches
  ) -> LayoutUnit {
    assert(isNativeImpl())
    var logicalRight = logicalRightOffsetForLine(position: position)
    if logicalRight == logicalRightOffsetForContent() {
      if CPtrToInt(rootBlock.id()) != CPtrToInt(self.id()) {
        var containingBlockInfo = cache.containingBlockInfo(block: self)
        return containingBlockInfo.logicalRightSelectionOffset(
          rootBlock: rootBlock, position: position + logicalTop())
      }
      return logicalRight
    }
    var cb: RenderBlockWrapper? = self
    var currentCache: LogicalSelectionOffsetCaches? = cache
    while CPtrToInt(cb?.id()) != CPtrToInt(rootBlock.id()) {
      logicalRight += cb!.logicalLeft()
      assert(currentCache != nil)
      let info = currentCache!.containingBlockInfo(block: cb!)
      cb = info.block()
      if cb == nil {
        break
      }
      currentCache = info.cache()
    }
    return logicalRight
  }

}

private func clipOutPositionedObjects(
  paintInfo: PaintInfoWrapper?, offset: LayoutPointWrapper,
  positionedObjects: TrackedRendererListHashSet?
) {
  if positionedObjects == nil {
    return
  }
  for renderer in positionedObjects! {
    paintInfo!.context().clipOut(
      rect: FloatRectWrapper(
        r: IntRect(
          x: (offset.x + renderer.x()).int(), y: (offset.y + renderer.y()).int(),
          width: renderer.width().int(), height: renderer.height().int())))
  }
}

func blockDirectionOffset(rootBlock: RenderBlockWrapper, offsetFromRootBlock: LayoutSizeWrapper)
  -> LayoutUnit
{
  return rootBlock.isHorizontalWritingMode()
    ? offsetFromRootBlock.height() : offsetFromRootBlock.width()
}

func inlineDirectionOffset(rootBlock: RenderBlockWrapper, offsetFromRootBlock: LayoutSizeWrapper)
  -> LayoutUnit
{
  return rootBlock.isHorizontalWritingMode()
    ? offsetFromRootBlock.width() : offsetFromRootBlock.height()
}
