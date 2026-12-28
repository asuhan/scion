/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 *           (C) 2004 Allan Sandfeld Jensen (kde@carewolf.com)
 * Copyright (C) 2003-2022 Apple Inc. All rights reserved.
 * Copyright (C) 2009 Google Inc. All rights reserved.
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
 *
 */

import wk_interop

enum RepaintRectCalculation: UInt8 {
  case Fast
  case Accurate
}

enum RepaintOutlineBounds {
  case No
  case Yes
}

enum RequiresFullRepaint {
  case No
  case Yes
}

private func objectIsRelayoutBoundary(object: RenderElementWrapper) -> Bool {
  // FIXME: In future it may be possible to broaden these conditions in order to improve performance.
  if object.isRenderView() {
    return true
  }

  if let textControl = object as? RenderTextControlWrapper {
    if !textControl.isFlexItem() && !textControl.isGridItem() {
      // Flexing type of layout systems may compute different size than what input's preferred width is which won't happen unless they run their layout as well.
      return true
    }
  }

  if object.shouldApplyLayoutContainment() && object.shouldApplySizeContainment() {
    return true
  }

  if object.isRenderOrLegacyRenderSVGRoot() {
    return true
  }

  if !object.hasNonVisibleOverflow() {
    return false
  }

  if object.document().settings().layerBasedSVGEngineEnabled() && object.isSVGLayerAwareRenderer() {
    return false
  }

  if object.style().width().isIntrinsicOrAuto() || object.style().height().isIntrinsicOrAuto()
    || object.style().height().isPercentOrCalculated()
  {
    return false
  }

  // Table parts can't be relayout roots since the table is responsible for layouting all the parts.
  if object.isTablePart() {
    return false
  }

  return true
}

private func setIsSimplifiedLayoutRootForLayerIfApplicable(renderElement: RenderElementWrapper) {
  assert(renderElement.isOutOfFlowPositioned())

  if !renderElement.normalChildNeedsLayout() {
    return
  }

  if let renderer = renderElement as? RenderLayerModelObjectWrapper, let layer = renderer.layer() {
    return layer.setIsSimplifiedLayoutRoot()
  }

  fatalError("Not reached")
}

private func nearestNonAnonymousContainingBlockIncludingSelf(renderer: RenderElementWrapper?)
  -> RenderBlockWrapper?
{
  var renderer = renderer
  while renderer != nil && (!(renderer is RenderBlockWrapper) || renderer!.isAnonymousBlock()) {
    renderer = renderer!.containingBlock()
  }
  return renderer as! RenderBlockWrapper?
}

private func canRelyOnAncestorLayerFullRepaint(
  _ rendererToRepaint: RenderObjectWrapper, _ ancestorLayer: RenderLayerWrapper
) -> Bool {
  if let renderElement = rendererToRepaint as? RenderElementWrapper,
    renderElement.hasSelfPaintingLayer()
  {
    return ancestorLayer.renderer().hasNonVisibleOverflow()
  }
  return true
}

private func fullRepaintIsScheduled(_ renderer: RenderObjectWrapper) -> Bool {
  if !renderer.view().usesCompositing() && renderer.document().ownerElement() == nil {
    return false
  }
  var ancestorLayer = renderer.enclosingLayer()
  while ancestorLayer != nil {
    if ancestorLayer!.needsFullRepaint() {
      return canRelyOnAncestorLayerFullRepaint(renderer, ancestorLayer!)
    }
    ancestorLayer = ancestorLayer!.paintOrderParent()
  }
  return false
}

private func containerForElement(
  renderer: RenderObjectWrapper, repaintContainer: RenderLayerModelObjectWrapper?,
  repaintContainerSkipped: inout Bool?
) -> RenderElementWrapper? {
  // This method is extremely similar to containingBlock(), but with a few notable
  // exceptions.
  // (1) For normal flow elements, it just returns the parent.
  // (2) For absolute positioned elements, it will return a relative positioned inline, while
  // containingBlock() skips to the non-anonymous containing block.
  // This does mean that computePositionedLogicalWidth and computePositionedLogicalHeight have to use container().
  // FIXME: See https://bugs.webkit.org/show_bug.cgi?id=270977 for RenderLineBreak special treatment.
  if !(renderer is RenderElementWrapper) || (renderer is RenderTextWrapper)
    || (renderer is RenderLineBreakWrapper)
  {
    return renderer.parent()
  }

  let renderElement = renderer as! RenderElementWrapper

  let updateRepaintContainerSkippedFlagIfApplicable = { (repaintContainerSkipped: inout Bool?) in
    if repaintContainerSkipped == nil {
      return
    }
    repaintContainerSkipped = false
    if CPtrToInt(repaintContainer?.id()) == CPtrToInt(renderElement.view().id()) {
      return
    }
    for ancestor: RenderElementWrapper in ancestorsOfType(descendant: renderElement) {
      if CPtrToInt(repaintContainer?.id()) == CPtrToInt(ancestor.id()) {
        repaintContainerSkipped = true
        break
      }
    }
  }

  if isInTopLayerOrBackdrop(style: renderElement.style(), element: renderElement.element()) {
    updateRepaintContainerSkippedFlagIfApplicable(&repaintContainerSkipped)
    return renderElement.view()
  }
  let position = renderElement.style().position()
  if position == .Static || position == .Relative || position == .Sticky {
    return renderElement.parent()
  }
  var parent = renderElement.parent()
  if position == .Absolute {
    while parent != nil && !parent!.canContainAbsolutelyPositionedObjects() {
      if repaintContainerSkipped != nil
        && CPtrToInt(repaintContainer?.id()) == CPtrToInt(parent?.id())
      {
        repaintContainerSkipped = true
      }
      parent = parent!.parent()
    }
    return parent
  }

  while parent != nil && !parent!.canContainFixedPositionObjects() {
    if isInTopLayerOrBackdrop(style: parent!.style(), element: parent!.element()) {
      updateRepaintContainerSkippedFlagIfApplicable(&repaintContainerSkipped)
      return renderElement.view()
    }
    if repaintContainerSkipped != nil
      && CPtrToInt(repaintContainer?.id()) == CPtrToInt(parent?.id())
    {
      repaintContainerSkipped = true
    }
    parent = parent!.parent()
  }
  return parent
}

class RenderObjectWrapper: CachedImageClientWrapper {
  enum `Type` {
    case BlockFlow
    case Button
    case CombineText
    case Counter
    case DeprecatedFlexibleBox
    case DetailsMarker
    case EmbeddedObject
    case FileUploadControl
    case FlexibleBox
    case Frame
    case FrameSet
    case Grid
    case HTMLCanvas
    case IFrame
    case Image
    case Inline
    case LineBreak
    case ListBox
    case ListItem
    case ListMarker
    case Media
    case MenuList
    case Meter
    case MultiColumnFlow
    case MultiColumnSet
    case MultiColumnSpannerPlaceholder
    case Progress
    case Quote
    case Replica
    case ScrollbarPart
    case SearchField
    case Slider
    case SliderContainer
    case Table
    case TableCaption
    case TableCell
    case TableCol
    case TableRow
    case TableSection
    case Text
    case TextControlInnerBlock
    case TextControlInnerContainer
    case TextControlMultiLine
    case TextControlSingleLine
    case TextFragment
    case VTTCue
    case Video
    case View
    case ViewTransitionCapture
    case MathMLBlock
    case MathMLFenced
    case MathMLFencedOperator
    case MathMLFraction
    case MathMLMath
    case MathMLMenclose
    case MathMLOperator
    case MathMLPadded
    case MathMLRoot
    case MathMLRow
    case MathMLScripts
    case MathMLSpace
    case MathMLTable
    case MathMLToken
    case MathMLUnderOver
    case SVGEllipse
    case SVGForeignObject
    case SVGGradientStop
    case SVGHiddenContainer
    case SVGImage
    case SVGInline
    case SVGInlineText
    case SVGPath
    case SVGRect
    case SVGResourceClipper
    case SVGResourceFilter
    case SVGResourceFilterPrimitive
    case SVGResourceLinearGradient
    case SVGResourceMarker
    case SVGResourceMasker
    case SVGResourcePattern
    case SVGResourceRadialGradient
    case SVGRoot
    case SVGTSpan
    case SVGText
    case SVGTextPath
    case SVGTransformableContainer
    case SVGViewportContainer
    case LegacySVGEllipse
    case LegacySVGForeignObject
    case LegacySVGHiddenContainer
    case LegacySVGImage
    case LegacySVGPath
    case LegacySVGRect
    case LegacySVGResourceClipper
    case LegacySVGResourceFilter
    case LegacySVGResourceFilterPrimitive
    case LegacySVGResourceLinearGradient
    case LegacySVGResourceMarker
    case LegacySVGResourceMasker
    case LegacySVGResourcePattern
    case LegacySVGResourceRadialGradient
    case LegacySVGRoot
    case LegacySVGTransformableContainer
    case LegacySVGViewportContainer
  }

  struct TypeFlag: OptionSet {
    let rawValue: UInt8

    static let IsAnonymous = TypeFlag(rawValue: 1 << 0)
    static let IsText = TypeFlag(rawValue: 1 << 1)
    static let IsBox = TypeFlag(rawValue: 1 << 2)
    static let IsBoxModelObject = TypeFlag(rawValue: 1 << 3)
    static let IsLayerModelObject = TypeFlag(rawValue: 1 << 4)
    static let IsRenderInline = TypeFlag(rawValue: 1 << 5)
    static let IsRenderBlock = TypeFlag(rawValue: 1 << 6)
    static let IsFlexibleBox = TypeFlag(rawValue: 1 << 7)
  }

  // Type Specific Flags

  struct BlockFlowFlag: OptionSet {
    let rawValue: UInt8

    static let IsFragmentContainer = BlockFlowFlag(rawValue: 1 << 0)
    static let IsFragmentedFlow = BlockFlowFlag(rawValue: 1 << 1)
    static let IsTextControl = BlockFlowFlag(rawValue: 1 << 2)
    static let IsSVGBlock = BlockFlowFlag(rawValue: 1 << 3)
    static let IsViewTransitionContainer = BlockFlowFlag(rawValue: 1 << 4)
  }

  struct LineBreakFlag: OptionSet {
    let rawValue: UInt8

    static let IsWBR = LineBreakFlag(rawValue: 1 << 0)
  }

  struct ReplacedFlag: OptionSet {
    let rawValue: UInt8

    static let IsImage = ReplacedFlag(rawValue: 1 << 0)
    static let IsMedia = ReplacedFlag(rawValue: 1 << 1)
    static let IsWidget = ReplacedFlag(rawValue: 1 << 2)
    static let IsViewTransitionCapture = ReplacedFlag(rawValue: 1 << 3)
    static let UsesBoundaryCaching = ReplacedFlag(rawValue: 1 << 5)
  }

  struct SVGModelObjectFlag: OptionSet {
    let rawValue: UInt8

    static let IsLegacy = SVGModelObjectFlag(rawValue: 1 << 0)
    static let IsContainer = SVGModelObjectFlag(rawValue: 1 << 1)
    static let IsHiddenContainer = SVGModelObjectFlag(rawValue: 1 << 2)
    static let IsResourceContainer = SVGModelObjectFlag(rawValue: 1 << 3)
    static let IsShape = SVGModelObjectFlag(rawValue: 1 << 4)
    static let UsesBoundaryCaching = SVGModelObjectFlag(rawValue: 1 << 5)
  }

  struct TypeSpecificFlags {
    enum Kind: UInt8 {
      case Invalid = 0
      case BlockFlow
      case LineBreak
      case Replaced
      case SVGModelObject
    }

    init() {
      self.kind = .Invalid
      self.flags = 0
    }

    init(_ flags: RenderObjectWrapper.BlockFlowFlag) {
      self.kind = .BlockFlow
      self.flags = flags.rawValue
    }

    init(_ flags: RenderObjectWrapper.LineBreakFlag) {
      self.kind = .LineBreak
      self.flags = flags.rawValue
    }

    init(_ flags: RenderObjectWrapper.ReplacedFlag) {
      self.kind = .Replaced
      self.flags = flags.rawValue
    }

    func blockFlowFlags() -> BlockFlowFlag {
      return BlockFlowFlag(rawValue: valueForKind(.BlockFlow))
    }

    func lineBreakFlags() -> LineBreakFlag {
      return LineBreakFlag(rawValue: valueForKind(.LineBreak))
    }

    func replacedFlags() -> ReplacedFlag {
      return ReplacedFlag(rawValue: valueForKind(.Replaced))
    }

    func svgFlags() -> SVGModelObjectFlag {
      return SVGModelObjectFlag(rawValue: valueForKind(.SVGModelObject))
    }

    private func valueForKind(_ kind: Kind) -> UInt8 {
      return self.kind == kind ? flags : 0
    }

    let kind: Kind
    let flags: UInt8
  }

  init(p: UnsafeMutableRawPointer) {
    self.pInterop = p
    m_node = nil
    m_typeFlags = []
    m_type = .BlockFlow
    m_typeSpecificFlags = TypeSpecificFlags()
  }

  init(
    _ type: `Type`, _ node: NodeWrapper, _ typeFlags: TypeFlag,
    _ typeSpecificFlags: TypeSpecificFlags
  ) {
    self.pInterop = nil
    // TODO(asuhan): add fields for assertions
    m_node = node
    m_typeFlags = node.isDocumentNode() ? typeFlags.union(.IsAnonymous) : typeFlags
    m_type = type
    m_typeSpecificFlags = typeSpecificFlags
    assert(!typeFlags.contains(.IsAnonymous))
    if let renderView = node.document().renderView() {
      renderView.didCreateRenderer()
    }
    // TODO(asuhan): add leak counter
  }

  func type() -> `Type` {
    assert(isNativeImpl())
    return m_type
  }

  func layoutBox() -> BoxWrapper? {
    if isNativeImpl() { return m_layoutBox }
    guard let unwrapped = wk_interop.RenderObject_layoutBox(id()) else { return nil }
    return RenderObjectWrapper.createLayoutBoxWrapper(unwrapped)
  }

  static func createLayoutBoxWrapper(_ unwrapped: UnsafeRawPointer) -> BoxWrapper {
    let styleUnwrapped = wk_interop.Box_style(unwrapped)!
    let style = convert_render_style(p: styleUnwrapped)
    if wk_interop.Box_isInlineTextBox(unwrapped) {
      let box = convert_inline_text_box(p: unwrapped)
      box.p = UnsafeRawPointer(unwrapped)
      return box
    }
    if wk_interop.Box_isInitialContainingBlock(unwrapped) {
      let box = InitialContainingBlock(wrapperStyle: style)
      box.p = UnsafeRawPointer(unwrapped)
      return box
    }
    if wk_interop.Box_isElementBox(unwrapped) {
      let box = ElementBoxWrapper(wrapperStyle: style)
      box.p = UnsafeRawPointer(unwrapped)
      return box
    }
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setLayoutBox(_ box: BoxWrapper) {
    assert(isNativeImpl())
    m_layoutBox = box
    m_layoutBox!.setRendererForIntegration(self)
  }

  func clearLayoutBox() {
    assert(isNativeImpl())
    guard let layoutBox = m_layoutBox else { return }
    assert(CPtrToInt(m_layoutBox!.rendererForIntegration()!.id()) == CPtrToInt(id()))
    layoutBox.setRendererForIntegration(nil)
    m_layoutBox = nil
  }

  func theme() -> RenderTheme {
    assert(isNativeImpl())
    return RenderTheme.singleton()
  }

  func renderName() -> String { fatalError("Not reached") }

  func parent() -> RenderElementWrapper? {
    if !isNativeImpl() {
      guard let raw = wk_interop.RenderObject_parent(id()) else {
        // TODO(asuhan): implement this
        fatalError("Not implemented")
      }
      return createRenderObjectWrapperOrNative(raw) as! RenderElementWrapper?
    }
    return m_parent
  }

  func isDescendantOf(ancestor: RenderObjectWrapper?) -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isDescendantOf(id(), wkRenderObject(ancestor))
    }
    var renderer: RenderObjectWrapper? = self
    while renderer != nil {
      if CPtrToInt(renderer!.id()) == CPtrToInt(ancestor?.id()) {
        return true
      }
      // Interop ancestors don't maintain m_parent, parent() routes for them.
      renderer = renderer!.parent()
    }
    return false
  }

  func previousSibling() -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let previousSiblingRaw = wk_interop.RenderObject_previousSibling(id()) else {
        return nil
      }
      return createRenderObjectWrapperOrNative(previousSiblingRaw)
    }
    return m_previous
  }

  func nextSibling() -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let nextSiblingRaw = wk_interop.RenderObject_nextSibling(id()) else { return nil }
      return createRenderObjectWrapperOrNative(nextSiblingRaw)
    }
    return m_next
  }

  func previousInFlowSibling() -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let previousSiblingRaw = wk_interop.RenderObject_previousInFlowSibling(id()) else {
        return nil
      }
      return createRenderObjectWrapperOrNative(previousSiblingRaw)
    }
    var previousSibling = self.previousSibling()
    while previousSibling != nil && !previousSibling!.isInFlow() {
      previousSibling = previousSibling!.previousSibling()
    }
    return previousSibling
  }

  func nextInFlowSibling() -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let nextSiblingRaw = wk_interop.RenderObject_nextInFlowSibling(id()) else { return nil }
      return createRenderObjectWrapperOrNative(nextSiblingRaw)
    }
    var nextSibling = self.nextSibling()
    while nextSibling != nil && !nextSibling!.isInFlow() {
      nextSibling = nextSibling!.nextSibling()
    }
    return nextSibling
  }

  // Use RenderElement versions instead.
  func firstChildSlow() -> RenderObjectWrapper? {
    // NB(asuhan): this returns nil for both native and interop paths, we can skip the check
    return nil
  }

  func lastChildSlow() -> RenderObjectWrapper? {
    // NB(asuhan): this returns nil for both native and interop paths, we can skip the check
    return nil
  }

  func nextInPreOrder() -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let next = wk_interop.RenderObject_nextInPreOrder(id(), nil) else {
        return nil
      }
      return createRenderObjectWrapperOrNative(next)
    }
    if let o = firstChildSlow() {
      return o
    }

    return nextInPreOrderAfterChildren()
  }

  func nextInPreOrder(stayWithin: RenderObjectWrapper?) -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let next = wk_interop.RenderObject_nextInPreOrder(id(), wkRenderObject(stayWithin))
      else {
        return nil
      }
      return createRenderObjectWrapperOrNative(next)
    }
    if let o = firstChildSlow() {
      return o
    }

    return nextInPreOrderAfterChildren(stayWithin)
  }

  func nextInPreOrderAfterChildren() -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let next = wk_interop.RenderObject_nextInPreOrderAfterChildren(id()) else {
        return nil
      }
      return createRenderObjectWrapperOrNative(next)
    }
    if let o = nextSibling() {
      return o
    }
    var o = parent()
    while o != nil && o!.nextSibling() == nil {
      o = o!.parent()
    }
    return o?.nextSibling()
  }

  func nextInPreOrderAfterChildren(_ stayWithin: RenderObjectWrapper?) -> RenderObjectWrapper? {
    assert(isNativeImpl())
    if CPtrToInt(id()) == CPtrToInt(stayWithin?.id()) {
      return nil
    }

    var current: RenderObjectWrapper? = self
    var next: RenderObjectWrapper? = nil
    while true {
      next = current!.nextSibling()
      if next != nil {
        break
      }
      current = current!.parent()
      if current == nil || CPtrToInt(current!.id()) == CPtrToInt(stayWithin?.id()) {
        return nil
      }
    }
    return next
  }

  func previousInPreOrder() -> RenderObjectWrapper? {
    if !isNativeImpl() {
      guard let raw = wk_interop.RenderObject_previousInPreOrder(id()) else { return nil }
      return createRenderObjectWrapperOrNative(raw)
    }
    if var o = previousSibling() {
      while let last = o.lastChildSlow() {
        o = last
      }
      return o
    }

    return parent()
  }

  func previousInPreOrder(stayWithin: RenderObjectWrapper?) -> RenderObjectWrapper? {
    assert(isNativeImpl())
    if CPtrToInt(id()) == CPtrToInt(stayWithin?.id()) {
      return nil
    }
    return previousInPreOrder()
  }

  func childAt(_ index: UInt32) -> RenderObjectWrapper? {
    assert(isNativeImpl())
    var child = firstChildSlow()
    for _ in 0..<index {
      if child == nil {
        break
      }
      child = child!.nextSibling()
    }
    return child
  }

  func firstLeafChild() -> RenderObjectWrapper? {
    assert(isNativeImpl())
    var r = firstChildSlow()
    while r != nil {
      if let n = r!.firstChildSlow() {
        r = n
      } else {
        break
      }
    }
    return r
  }

  func lastLeafChild() -> RenderObjectWrapper? {
    assert(isNativeImpl())
    var r = lastChildSlow()
    while r != nil {
      if let n = r!.lastChildSlow() {
        r = n
      } else {
        break
      }
    }
    return r
  }

  func firstNonAnonymousAncestor() -> RenderElementWrapper? {
    assert(isNativeImpl())
    var ancestor = parent()
    while ancestor != nil && ancestor!.isAnonymous() {
      ancestor = ancestor!.parent()
    }
    return ancestor
  }

  func enclosingLayer() -> RenderLayerWrapper? {
    if !isNativeImpl() {
      return RenderLayerWrapper(p: wk_interop.RenderObject_enclosingLayer(id()))
    }
    for renderer in RenderAncestorIteratorAdapter<RenderLayerModelObjectWrapper>.lineageOfType(
      first: self)
    {
      if renderer.hasLayer() {
        return renderer.layer()
      }
    }
    return nil
  }

  func enclosingBox() -> RenderBoxWrapper {
    if !isNativeImpl() {
      return createRenderObjectWrapperOrNative(wk_interop.RenderObject_enclosingBox(id()))
        as! RenderBoxWrapper
    }
    return RenderAncestorIteratorAdapter<RenderBoxWrapper>.lineageOfType(first: self).first()!
  }

  func enclosingBoxModelObject() -> RenderBoxModelObjectWrapper {
    if !isNativeImpl() {
      return createRenderObjectWrapperOrNative(
        wk_interop.RenderObject_enclosingBoxModelObject(id()))
        as! RenderBoxModelObjectWrapper
    }
    return RenderAncestorIteratorAdapter<RenderBoxModelObjectWrapper>.lineageOfType(first: self)
      .first()!
  }

  func enclosingScrollableContainer() -> RenderBoxWrapper? {
    assert(isNativeImpl())
    // Walk up the container chain to find the scrollable container that contains
    // this RenderObject. The important thing here is that `container()` respects
    // the containing block chain for positioned elements. This is important because
    // scrollable overflow does not establish a new containing block for children.
    var candidate = container()
    while candidate != nil {
      // Currently the RenderView can look like it has scrollable overflow, but we never
      // want to return this as our container. Instead we should use the root element.
      if candidate!.isRenderView() {
        break
      }
      if candidate!.hasPotentiallyScrollableOverflow() {
        return (candidate as! RenderBoxWrapper)
      }
      candidate = candidate!.container()
    }

    // If we reach the root, then the root element is the scrolling container.
    return document().documentElement()?.renderBox()
  }

  func styleColorOptions() -> StyleColorOptions {
    return document().styleColorOptions(style: style())
  }

  // Return our enclosing flow thread if we are contained inside one. Follows the containing block chain.
  func enclosingFragmentedFlow() -> RenderFragmentedFlowWrapper? {
    if !isNativeImpl() {
      guard let fragmentedFlowRaw = wk_interop.RenderObject_enclosingFragmentedFlow(id()) else {
        return nil
      }
      return createRenderObjectWrapperOrNative(fragmentedFlowRaw) as? RenderFragmentedFlowWrapper
    }
    if fragmentedFlowState() == .NotInsideFlow {
      return nil
    }
    return locateEnclosingFragmentedFlow()
  }

  func locateEnclosingFragmentedFlow() -> RenderFragmentedFlowWrapper? {
    assert(isNativeImpl())
    return containingBlock()?.enclosingFragmentedFlow()
  }

  func useDarkAppearance() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_useDarkAppearance(id())
    }
    return document().useDarkAppearance(style())
  }

  // RenderObject tree manipulation
  //////////////////////////////////////////
  func canHaveChildren() -> Bool { fatalError("Not reached") }

  // We only create "generated" child renderers like one for first-letter if:
  // - the firstLetterBlock can have children in the DOM and
  // - the block doesn't have any special assumption on its text children.
  // This correctly prevents form controls from having such renderers.
  func canHaveGeneratedChildren() -> Bool {
    assert(isNativeImpl())
    return canHaveChildren()
  }

  func createsAnonymousWrapper() -> Bool { return false }
  //////////////////////////////////////////

  func isPseudoElement() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isPseudoElement(id()) }
    return node()?.isPseudoElement() ?? false
  }

  func isRenderElement() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderElement(id()) }
    return !isRenderText()
  }

  func isRenderReplaced() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderReplaced(id()) }
    return m_typeSpecificFlags.kind == .Replaced
  }

  func isRenderBoxModelObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderBoxModelObject(id()) }
    return m_typeFlags.contains(.IsBoxModelObject)
  }

  func isRenderBlock() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderBlock(id()) }
    return m_typeFlags.contains(.IsRenderBlock)
  }

  func isRenderBlockFlow() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderBlockFlow(id()) }
    return m_typeSpecificFlags.kind == .BlockFlow
  }

  func isRenderInline() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderInline(id()) }
    return m_typeFlags.contains(.IsRenderInline)
  }

  func isRenderLayerModelObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderLayerModelObject(id()) }
    return m_typeFlags.contains(.IsLayerModelObject)
  }

  func isAtomicInlineLevelBox() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isAtomicInlineLevelBox(id()) }
    return style().isDisplayInlineType()
      && !(style().display() == .Inline && !isReplacedOrInlineBlock())
  }

  func isRenderQuote() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderQuote(id()) }
    return type() == .Quote
  }

  func isRenderCounter() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderCounter(id()) }
    return type() == .Counter
  }

  func isRenderDetailsMarker() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderDetailsMarker(id()) }
    return type() == .DetailsMarker
  }

  func isRenderEmbeddedObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderEmbeddedObject(id()) }
    return type() == .EmbeddedObject
  }

  func isFieldset() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isFieldset(id())
    }
    return node()?.hasFieldsetTagName() ?? false
  }

  func isRenderFileUploadControl() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderFileUploadControl(id()) }
    return type() == .FileUploadControl
  }

  func isRenderMultiColumnSpannerPlaceholder() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isRenderMultiColumnSpannerPlaceholder(id())
    }
    return type() == .MultiColumnSpannerPlaceholder
  }

  func isRenderFrame() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderFrame(id()) }
    return type() == .Frame
  }

  func isRenderFrameSet() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderFrameSet(id()) }
    return type() == .FrameSet
  }

  func isImage() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isImage(id())
    }
    return false
  }

  func isInlineBlockOrInlineTable() -> Bool { return false }

  func isRenderListBox() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderListBox(id()) }
    return type() == .ListBox
  }

  func isRenderListItem() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderListItem(id()) }
    return type() == .ListItem
  }

  func isRenderListMarker() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderListMarker(id()) }
    return type() == .ListMarker
  }

  func isRenderMedia() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderMedia(id()) }
    return isRenderReplaced() && m_typeSpecificFlags.replacedFlags().contains(.IsMedia)
  }

  func isRenderMenuList() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderMenuList(id()) }
    return type() == .MenuList
  }

  func isRenderMeter() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderMeter(id()) }
    return type() == .Meter
  }

  func isRenderButton() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderButton(id()) }
    return type() == .Button
  }

  func isRenderIFrame() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderIFrame(id()) }
    return type() == .IFrame
  }

  func isRenderImage() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderImage(id()) }
    return isRenderReplaced() && m_typeSpecificFlags.replacedFlags().contains(.IsImage)
  }

  func isRenderTextFragment() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTextFragment(id()) }
    return type() == .TextFragment
  }

  func isRenderFragmentContainer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderFragmentContainer(id()) }
    return isRenderBlockFlow()
      && m_typeSpecificFlags.blockFlowFlags().contains(.IsFragmentContainer)
  }

  func isRenderViewTransitionContainer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderViewTransitionContainer(id()) }
    return isRenderBlockFlow()
      && m_typeSpecificFlags.blockFlowFlags().contains(.IsViewTransitionContainer)
  }

  func isRenderReplica() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderReplica(id()) }
    return type() == .Replica
  }

  func isRenderTable() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTable(id()) }
    // TODO(asuhan): handle MathMLTable as well
    return type() == .Table
  }

  func isRenderTableCell() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isRenderTableCell(id())
    }
    return type() == .TableCell
  }

  func isRenderTableCol() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTableCol(id()) }
    return type() == .TableCol
  }

  func isRenderTableCaption() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTableCaption(id()) }
    return type() == .TableCaption
  }

  func isRenderTableSection() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTableSection(id()) }
    return type() == .TableSection
  }

  func isRenderTextControl() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTextControl(id()) }
    return isRenderBlockFlow() && m_typeSpecificFlags.blockFlowFlags().contains(.IsTextControl)
  }

  func isRenderTextControlMultiLine() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTextControlMultiLine(id()) }
    return type() == .TextControlMultiLine
  }

  func isRenderTextControlSingleLine() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTextControlSingleLine(id()) }
    return isRenderTextControl() && !isRenderTextControlMultiLine()
  }

  func isRenderSearchField() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSearchField(id()) }
    return type() == .SearchField
  }

  func isRenderVideo() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderVideo(id()) }
    return type() == .Video
  }

  func isRenderTextControlInnerBlock() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTextControlInnerBlock(id()) }
    return type() == .TextControlInnerBlock
  }

  func isRenderViewTransitionCapture() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderViewTransitionCapture(id()) }
    return isRenderReplaced()
      && m_typeSpecificFlags.replacedFlags().contains(.IsViewTransitionCapture)
  }

  func isRenderWidget() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderWidget(id()) }
    return isRenderReplaced() && m_typeSpecificFlags.replacedFlags().contains(.IsWidget)
  }

  func isRenderHTMLCanvas() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderHTMLCanvas(id()) }
    return type() == .HTMLCanvas
  }

  func isRenderGrid() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderGrid(id()) }
    return type() == .Grid
  }

  func isRenderMultiColumnSet() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isRenderMultiColumnSet(id())
    }
    return type() == .MultiColumnSet
  }

  func isRenderMultiColumnFlow() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderMultiColumnFlow(id()) }
    return type() == .MultiColumnFlow
  }

  func isRenderScrollbarPart() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderScrollbarPart(id()) }
    return type() == .ScrollbarPart
  }

  func isDocumentElementRenderer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isDocumentElementRenderer(id()) }
    return CPtrToInt(document().documentElement()?.p) == CPtrToInt(m_node?.p)
  }

  func isBody() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isBody(id()) }
    return node()?.hasBodyTagName() ?? false
  }

  func isHR() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isHR(id()) }
    return node()?.hasHRTagName() ?? false
  }

  func isLegend() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isLegend(id()) }
    return node()?.hasLegendTagName() ?? false
  }

  func isHTMLMarquee() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isHTMLMarquee(id()) }
    return CPtrToInt(node()?.renderer()?.id()) == CPtrToInt(id())
      && (node()?.hasMarqueeTagName() ?? false)
  }

  func isTablePart() -> Bool {
    assert(isNativeImpl())
    return isRenderTableCell() || isRenderTableCol() || isRenderTableCaption() || isRenderTableRow()
      || isRenderTableSection()
  }

  func isViewTransitionPseudo() -> Bool {
    assert(isNativeImpl())
    return isRenderViewTransitionCapture() || isRenderViewTransitionContainer()
  }

  func isBeforeContent() -> Bool {
    assert(isNativeImpl())
    // Text nodes don't have their own styles, so ignore the style on a text node.
    if isRenderText() {
      return false
    }
    if style().pseudoElementType() != .Before {
      return false
    }
    return true
  }

  func isAfterContent() -> Bool {
    assert(isNativeImpl())
    // Text nodes don't have their own styles, so ignore the style on a text node.
    if isRenderText() {
      return false
    }
    if style().pseudoElementType() != .After {
      return false
    }
    return true
  }

  func isBeforeOrAfterContent() -> Bool {
    assert(isNativeImpl())
    return isBeforeContent() || isAfterContent()
  }

  func isAfterContent(obj: RenderObjectWrapper?) -> Bool {
    assert(isNativeImpl())
    return obj?.isAfterContent() ?? false
  }

  func beingDestroyed() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_beingDestroyed(id()) }
    return m_stateBitfields.hasFlag(.BeingDestroyed)
  }

  // Whether the C++ renderer is gone. Upstream, weak pointers to the renderer go null at that
  // point; Swift references to renderers are strong, so the fields that are weak pointers upstream
  // check this instead.
  func wasDeleted() -> Bool {
    assert(isNativeImpl())
    return m_wasDeleted
  }

  func setWasDeleted() {
    assert(isNativeImpl())
    m_wasDeleted = true
  }

  func everHadLayout() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_everHadLayout(id()) }
    return m_stateBitfields.hasFlag(.EverHadLayout)
  }

  func wasSkippedDuringLastLayoutDueToContentVisibility() -> Bool? {
    assert(isNativeImpl())
    return everHadLayout()
      ? m_stateBitfields.hasFlag(.WasSkippedDuringLastLayoutDueToContentVisibility) : nil
  }

  static func searchParentChainForScrollAnchoringController(_ renderer: RenderObjectWrapper)
    -> ScrollAnchoringControllerWrapper?
  {
    if renderer.hasLayer() {
      if let scrollableArea = (renderer as! RenderLayerModelObjectWrapper).layer()!.scrollableArea()
      {
        if let controller = scrollableArea.scrollAnchoringController(),
          controller.hasAnchorElement()
        {
          return controller
        }
      }
    }
    var enclosingLayer = renderer.enclosingLayer()
    while let layer = enclosingLayer {
      if let scrollableArea = layer.scrollableArea() {
        if let controller = scrollableArea.scrollAnchoringController(),
          controller.hasAnchorElement()
        {
          return controller
        }
      }
      enclosingLayer = layer.parent()
    }
    return renderer.view().frameView().scrollAnchoringController()
  }

  func childrenInline() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_childrenInline(id()) }
    return m_stateBitfields.hasFlag(.ChildrenInline)
  }

  func setChildrenInline(b: Bool) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.ChildrenInline, b)
  }

  enum FragmentedFlowState {
    case NotInsideFlow
    case InsideFlow
  }

  enum SkipDescendentFragmentedFlow {
    case No
    case Yes
  }

  func setFragmentedFlowStateIncludingDescendants(
    state: FragmentedFlowState, skipDescendentFragmentedFlow: SkipDescendentFragmentedFlow = .Yes
  ) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setFragmentedFlowStateIncludingDescendants(
        id(), state == .InsideFlow, skipDescendentFragmentedFlow == .Yes)
      return
    }
    setFragmentedFlowState(state)

    guard let renderElement = self as? RenderElementWrapper else { return }

    for child: RenderObjectWrapper in childrenOfType(parent: renderElement) {
      // If the child is a fragmentation context it already updated the descendants flag accordingly.
      if child.isRenderFragmentedFlow() && skipDescendentFragmentedFlow == .Yes {
        continue
      }
      if child.isOutOfFlowPositioned() {
        // Fragmented status propagation stops at out-of-flow boundary.
        let isInsideMulticolumnFlow = { () in
          guard let containingBlock = child.containingBlock() else {
            fatalError("Not reached")
          }
          return containingBlock.fragmentedFlowState() == .InsideFlow
        }
        if !isInsideMulticolumnFlow() {
          continue
        }
      }
      assert(skipDescendentFragmentedFlow == .No || state != child.fragmentedFlowState())
      child.setFragmentedFlowStateIncludingDescendants(
        state: state, skipDescendentFragmentedFlow: skipDescendentFragmentedFlow)
    }
  }

  func fragmentedFlowState() -> FragmentedFlowState {
    if !isNativeImpl() {
      return wk_interop.RenderObject_fragmentedFlowState(id()) ? .InsideFlow : .NotInsideFlow
    }
    return m_stateBitfields.fragmentedFlowState()
  }

  func setFragmentedFlowState(_ state: FragmentedFlowState) {
    assert(isNativeImpl())
    m_stateBitfields.setFragmentedFlowState(state)
  }

  func canUpdateSelectionOnRootLineBoxes() -> Bool {
    assert(isNativeImpl())
    if needsLayout() {
      return false
    }

    guard let containingBlock = containingBlock() else { return true }
    return !containingBlock.needsLayout()
  }

  func setSelectionState(_ state: HighlightState) {
    assert(isNativeImpl())
    m_stateBitfields.setSelectionState(state)
  }

  final func setSelectionStateIfNeeded(_ state: HighlightState) {
    assert(isNativeImpl())
    if selectionState() == state {
      return
    }

    setSelectionState(state)
  }

  func isRenderMathMLFenced() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderMathMLFenced(id()) }
    return type() == .MathMLFenced
  }

  private func isLegacyRenderSVGModelObject() -> Bool {
    assert(isNativeImpl())
    return m_typeSpecificFlags.kind == .SVGModelObject
      && m_typeSpecificFlags.svgFlags().contains(.IsLegacy)
  }

  func isRenderSVGModelObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGModelObject(id()) }
    return m_typeSpecificFlags.kind == .SVGModelObject
      && !m_typeSpecificFlags.svgFlags().contains(.IsLegacy)
  }

  func isRenderSVGBlock() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGBlock(id()) }
    return isRenderBlockFlow() && m_typeSpecificFlags.blockFlowFlags().contains(.IsSVGBlock)
  }

  func isLegacyRenderSVGRoot() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isLegacyRenderSVGRoot(id()) }
    return type() == .LegacySVGRoot
  }

  func isRenderSVGRoot() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGRoot(id()) }
    return type() == .SVGRoot
  }

  func isRenderSVGContainer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGContainer(id()) }
    return isRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(.IsContainer)
  }

  func isLegacyRenderSVGContainer() -> Bool {
    assert(isNativeImpl())
    return isLegacyRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(.IsContainer)
  }

  func isRenderSVGViewportContainer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGViewportContainer(id()) }
    return type() == .SVGViewportContainer
  }

  func isRenderSVGShape() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGShape(id()) }
    return isRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(.IsShape)
  }

  func isLegacyRenderSVGShape() -> Bool {
    assert(isNativeImpl())
    return isLegacyRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(.IsShape)
  }

  func isRenderSVGText() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGText(id()) }
    return type() == .SVGText
  }

  func isRenderSVGTextPath() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGTextPath(id()) }
    return type() == .SVGTextPath
  }

  func isRenderSVGInline() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGInline(id()) }
    return type() == .SVGInline || type() == .SVGTSpan || type() == .SVGTextPath
  }

  func isRenderSVGInlineText() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGInlineText(id()) }
    return type() == .SVGInlineText
  }

  func isLegacyRenderSVGImage() -> Bool {
    assert(isNativeImpl())
    return type() == .LegacySVGImage
  }

  func isRenderSVGForeignObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGForeignObject(id()) }
    return type() == .SVGForeignObject
  }

  func isLegacyRenderSVGResourceContainer() -> Bool {
    assert(isNativeImpl())
    return isLegacyRenderSVGModelObject()
      && m_typeSpecificFlags.svgFlags().contains(.IsResourceContainer)
  }

  private func isRenderSVGResourceContainer() -> Bool {
    assert(isNativeImpl())
    return isRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(.IsResourceContainer)
  }

  func isRenderSVGGradientStop() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGGradientStop(id()) }
    return type() == .SVGGradientStop
  }

  func isLegacyRenderSVGResourceFilterPrimitive() -> Bool {
    assert(isNativeImpl())
    return type() == .LegacySVGResourceFilterPrimitive
  }

  func isLegacyRenderSVGHiddenContainer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isLegacyRenderSVGHiddenContainer(id()) }
    return type() == .LegacySVGHiddenContainer || isLegacyRenderSVGResourceContainer()
  }

  func isRenderSVGHiddenContainer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGHiddenContainer(id()) }
    return type() == .SVGHiddenContainer || isRenderSVGResourceContainer()
      || isRenderSVGResourceFilterPrimitive()
  }

  func isLegacyRenderSVGForeignObject() -> Bool {
    assert(isNativeImpl())
    return type() == .LegacySVGForeignObject
  }

  private func isRenderSVGResourceFilterPrimitive() -> Bool {
    assert(isNativeImpl())
    return type() == .SVGResourceFilterPrimitive
  }

  func isRenderSVGResourceMarker() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderSVGResourceMarker(id()) }
    return type() == .SVGResourceMarker
  }

  func isRenderOrLegacyRenderSVGRoot() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderOrLegacyRenderSVGRoot(id()) }
    return isRenderSVGRoot() || isLegacyRenderSVGRoot()
  }

  func isRenderOrLegacyRenderSVGShape() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderOrLegacyRenderSVGShape(id()) }
    return isRenderSVGShape() || isLegacyRenderSVGShape()
  }

  func isRenderOrLegacyRenderSVGForeignObject() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isRenderOrLegacyRenderSVGForeignObject(id())
    }
    return isRenderSVGForeignObject() || isLegacyRenderSVGForeignObject()
  }

  func isRenderOrLegacyRenderSVGModelObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderOrLegacyRenderSVGModelObject(id()) }
    return isRenderSVGModelObject() || isLegacyRenderSVGModelObject()
  }

  func isSVGLayerAwareRenderer() -> Bool {
    assert(isNativeImpl())
    return isRenderSVGRoot() || isRenderSVGModelObject() || isRenderSVGText() || isRenderSVGInline()
      || isRenderSVGForeignObject()
  }

  func isSVGRenderer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isSVGRenderer(id()) }
    return isRenderOrLegacyRenderSVGRoot() || isRenderOrLegacyRenderSVGModelObject()
      || isRenderSVGBlock() || isRenderSVGInline()
  }

  // FIXME: Those belong into a SVG specific base-class for all renderers (see above)
  // Unfortunately we don't have such a class yet, because it's not possible for all renderers
  // to inherit from RenderSVGObject -> RenderObject (some need RenderBlock inheritance for instance)
  func invalidateCachedBoundaries() {
    if !isNativeImpl() {
      wk_interop.RenderObject_invalidateCachedBoundaries(id())
      return
    }
    var renderer: RenderObjectWrapper? = self
    while renderer != nil && renderer!.isSVGRenderer() {
      if renderer!.usesBoundaryCaching() {
        renderer!.setNeedsBoundariesUpdate()
        break
      }
      renderer = renderer!.parent()
    }
  }

  func usesBoundaryCaching() -> Bool {
    assert(isNativeImpl())
    // Use the same bit for UsesBoundaryCaching so that compiler can collapse two comparisons into one.
    assert(
      ReplacedFlag.UsesBoundaryCaching.rawValue == SVGModelObjectFlag.UsesBoundaryCaching.rawValue)
    return
      (m_typeSpecificFlags.kind == .Replaced
      && m_typeSpecificFlags.replacedFlags().contains(.UsesBoundaryCaching))
      || (m_typeSpecificFlags.kind == .SVGModelObject
        && m_typeSpecificFlags.svgFlags().contains(.UsesBoundaryCaching))
  }

  func setNeedsBoundariesUpdate() {}

  func setNeedsTransformUpdate() {
    if !isNativeImpl() {
      wk_interop.RenderObject_setNeedsTransformUpdate(id())
    }
  }

  // Per SVG 1.1 objectBoundingBox ignores clipping, masking, filter effects, opacity and stroke-width.
  // This is used for all computation of objectBoundingBox relative units and by SVGLocatable::getBBox().
  // NOTE: Markers are not specifically ignored here by SVG 1.1 spec, but we ignore them
  // since stroke-width is ignored (and marker size can depend on stroke-width).
  // objectBoundingBox is returned local coordinates.
  // The name objectBoundingBox is taken from the SVG 1.1 spec.
  func objectBoundingBox() -> FloatRectWrapper {
    if !isNativeImpl() {
      var r = [Float32](repeating: 0, count: 4)
      wk_interop.RenderObject_objectBoundingBox(id(), &r)
      return FloatRectWrapper(x: r[0], y: r[1], width: r[2], height: r[3])
    }
    fatalError("Not reached")
  }

  func strokeBoundingBox() -> FloatRectWrapper {
    if !isNativeImpl() {
      var r = [Float32](repeating: 0, count: 4)
      wk_interop.RenderObject_strokeBoundingBox(id(), &r)
      return FloatRectWrapper(x: r[0], y: r[1], width: r[2], height: r[3])
    }
    fatalError("Not reached")
  }

  // Returns the smallest rectangle enclosing all of the painted content
  // respecting clipping, masking, filters, opacity, stroke-width and markers
  // This returns approximate rectangle for SVG renderers when RepaintRectCalculation.Fast is specified.
  func repaintRectInLocalCoordinates(_ repaintRectCalculation: RepaintRectCalculation = .Fast)
    -> FloatRectWrapper
  {
    if !isNativeImpl() {
      var r = [Float32](repeating: 0, count: 4)
      wk_interop.RenderObject_repaintRectInLocalCoordinates(
        id(), repaintRectCalculation == .Accurate, &r)
      return FloatRectWrapper(x: r[0], y: r[1], width: r[2], height: r[3])
    }
    fatalError("Not reached")
  }

  // This only returns the transform="" value from the element
  // most callsites want localToParentTransform() instead.
  func localTransform() -> AffineTransform {
    if !isNativeImpl() {
      var t = [Float64](repeating: 0, count: 6)
      wk_interop.RenderObject_localTransform(id(), &t)
      return AffineTransform(a: t[0], b: t[1], c: t[2], d: t[3], e: t[4], f: t[5])
    }
    return AffineTransform()
  }

  // Returns the full transform mapping from local coordinates to local coords for the parent SVG renderer
  // This includes any viewport transforms and x/y offsets as well as the transform="" value off the element.
  func localToParentTransform() -> AffineTransform {
    if !isNativeImpl() {
      var t = [Float64](repeating: 0, count: 6)
      wk_interop.RenderObject_localToParentTransform(id(), &t)
      return AffineTransform(a: t[0], b: t[1], c: t[2], d: t[3], e: t[4], f: t[5])
    }
    return AffineTransform.identity
  }

  func hasIntrinsicAspectRatio() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasIntrinsicAspectRatio(id()) }
    return isReplacedOrInlineBlock()
      && (isImage() || isRenderVideo() || isRenderHTMLCanvas() || isRenderViewTransitionCapture())
  }

  func isAnonymous() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isAnonymous(id()) }
    return m_typeFlags.contains(.IsAnonymous)
  }

  func isAnonymousBlock() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isAnonymousBlock(id()) }
    // This function must be kept in sync with anonymous block creation conditions in RenderBlock::createAnonymousBlock().
    // FIXME: That seems difficult. Can we come up with a simpler way to make behavior correct?
    // FIXME: Does this relatively long function benefit from being inlined?
    return isAnonymous()
      && (style().display() == .Block || style().display() == .Box)
      && style().pseudoElementType() == .None
      && isRenderBlock()
      && !isRenderListMarker()
      && !isRenderFragmentedFlow()
      && !isRenderMultiColumnSet()
      && !isRenderView()
  }

  func isAnonymousForPercentageResolution() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isAnonymousForPercentageResolution(id()) }
    return isAnonymous() && !isViewTransitionPseudo()
  }

  func isBlockBox() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isBlockBox(id()) }
    // A block-level box that is also a block container.
    return isBlockLevelBox() && isBlockContainer()
  }

  func isBlockLevelBox() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isBlockLevelBox(id()) }
    return style().isDisplayBlockLevel()
  }

  func isBlockContainer() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isBlockContainer(id()) }
    let display = style().display()
    return
      (display == .Block
      || display == .InlineBlock
      || display == .FlowRoot
      || display == .ListItem
      || display == .TableCell
      || display == .TableCaption) && !isRenderReplaced()
  }

  func isFloating() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isFloating(id())
    }
    return m_stateBitfields.hasFlag(.Floating)
  }

  func isPositioned() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isPositioned(id()) }
    return m_stateBitfields.isPositioned()
  }

  func isInFlowPositioned() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isInFlowPositioned(id()) }
    return m_stateBitfields.isRelativelyPositioned() || m_stateBitfields.isStickilyPositioned()
  }

  func isOutOfFlowPositioned() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isOutOfFlowPositioned(id())
    }
    return m_stateBitfields.isOutOfFlowPositioned()  // absolute or fixed positioning
  }

  func isFixedPositioned() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isFixedPositioned(id())
    }
    return isOutOfFlowPositioned() && style().position() == .Fixed
  }

  func isAbsolutelyPositioned() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isAbsolutelyPositioned(id()) }
    return isOutOfFlowPositioned() && style().position() == .Absolute
  }

  func isRelativelyPositioned() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRelativelyPositioned(id()) }
    return m_stateBitfields.isRelativelyPositioned()
  }

  func isStickilyPositioned() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isStickilyPositioned(id()) }
    return m_stateBitfields.isStickilyPositioned()
  }

  func shouldUsePositionedClipping() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_shouldUsePositionedClipping(id()) }
    return isAbsolutelyPositioned() || isRenderSVGForeignObject()
  }

  func isRenderText() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderText(id()) }
    return m_typeFlags.contains(.IsText)
  }

  func isRenderLineBreak() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderLineBreak(id()) }
    return type() == .LineBreak
  }

  func isBRForRenderObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isBR(id()) }
    return isRenderLineBreak() && !hasWBRLineBreakFlag()
  }

  private func isWBR() -> Bool {
    assert(isNativeImpl())
    return isRenderLineBreak() && hasWBRLineBreakFlag()
  }

  func isLineBreakOpportunity() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isLineBreakOpportunity(id()) }
    return isRenderLineBreak() && isWBR()
  }

  func isRenderTextOrLineBreak() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTextOrLineBreak(id()) }
    return isRenderText() || isRenderLineBreak()
  }

  func isRenderBox() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isRenderBox(id())
    }
    return m_typeFlags.contains(.IsBox)
  }

  func isRenderTableRow() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderTableRow(id()) }
    return type() == .TableRow
  }

  func isRenderView() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isRenderView(id())
    }
    return type() == .View
  }

  func isInline() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isInline(id())
    }
    return !m_stateBitfields.hasFlag(.IsBlock)
  }

  func isReplacedOrInlineBlock() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isReplacedOrInlineBlock(id()) }
    return m_stateBitfields.hasFlag(.IsReplacedOrInlineBlock)
  }

  func isHorizontalWritingMode() -> Bool {
    if isNativeImpl() { return !m_stateBitfields.hasFlag(.VerticalWritingMode) }
    return wk_interop.RenderObject_isHorizontalWritingMode(id())
  }

  func hasReflection() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasReflection(id()) }
    return hasRareData() && rareData().hasReflection
  }

  func isRenderFragmentedFlow() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderFragmentedFlow(id()) }
    return isRenderBlockFlow() && m_typeSpecificFlags.blockFlowFlags().contains(.IsFragmentedFlow)
  }

  func hasOutlineAutoAncestor() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasOutlineAutoAncestor(id()) }
    return hasRareData() && rareData().hasOutlineAutoAncestor
  }

  func paintContainmentApplies() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_paintContainmentApplies(id()) }
    return m_stateBitfields.hasFlag(.PaintContainmentApplies)
  }

  func hasSVGTransform() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasSVGTransform(id()) }
    return m_stateBitfields.hasFlag(.HasSVGTransform)
  }

  func isExcludedFromNormalLayout() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isExcludedFromNormalLayout(id())
    }
    return m_stateBitfields.hasFlag(.IsExcludedFromNormalLayout)
  }

  func setIsExcludedFromNormalLayout(excluded: Bool) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.IsExcludedFromNormalLayout, excluded)
  }

  func isExcludedAndPlacedInBorder() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isExcludedAndPlacedInBorder(id())
    }
    return isExcludedFromNormalLayout() && isLegend()
  }

  func hasLayer() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_hasLayer(id())
    }
    return m_stateBitfields.hasFlag(.HasLayer)
  }

  enum BoxDecorationState {
    case None
    case InvalidObscurationStatus
    case IsKnownToBeObscured
    case MayBeVisible
  }

  func hasVisibleBoxDecorations() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasVisibleBoxDecorations(id()) }
    return m_stateBitfields.boxDecorationState != .None
  }

  func backgroundIsKnownToBeObscured(paintOffset: LayoutPointWrapper) -> Bool {
    assert(isNativeImpl())
    if m_stateBitfields.boxDecorationState == .InvalidObscurationStatus {
      let boxDecorationState: BoxDecorationState =
        computeBackgroundIsKnownToBeObscured(paintOffset) ? .IsKnownToBeObscured : .MayBeVisible
      m_stateBitfields.boxDecorationState = boxDecorationState
    }
    return m_stateBitfields.boxDecorationState == .IsKnownToBeObscured
  }

  func needsLayout() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_needsLayout(id()) }
    return selfNeedsLayout()
      || normalChildNeedsLayout()
      || posChildNeedsLayout()
      || needsSimplifiedNormalFlowLayout()
      || needsPositionedMovementLayout()
  }

  func selfNeedsLayout() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_selfNeedsLayout(id())
    }
    return m_stateBitfields.hasFlag(.NeedsLayout)
  }

  func needsPositionedMovementLayout() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_needsPositionedMovementLayout(id()) }
    return m_stateBitfields.hasFlag(.NeedsPositionedMovementLayout)
  }

  func needsPositionedMovementLayoutOnly() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_needsPositionedMovementLayoutOnly(id())
    }
    return needsPositionedMovementLayout()
      && !selfNeedsLayout()
      && !normalChildNeedsLayout()
      && !posChildNeedsLayout()
      && !needsSimplifiedNormalFlowLayout()
  }

  func posChildNeedsLayout() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_posChildNeedsLayout(id()) }
    return m_stateBitfields.hasFlag(.PosChildNeedsLayout)
  }

  func needsSimplifiedNormalFlowLayout() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_needsSimplifiedNormalFlowLayout(id()) }
    return m_stateBitfields.hasFlag(.NeedsSimplifiedNormalFlowLayout)
  }

  func needsSimplifiedNormalFlowLayoutOnly() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_needsSimplifiedNormalFlowLayoutOnly(id()) }
    return needsSimplifiedNormalFlowLayout() && !selfNeedsLayout() && !normalChildNeedsLayout()
      && !posChildNeedsLayout() && !needsPositionedMovementLayout()
  }

  func normalChildNeedsLayout() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_normalChildNeedsLayout(id())
    }
    return m_stateBitfields.hasFlag(.NormalChildNeedsLayout)
  }

  func outOfFlowChildNeedsStaticPositionLayout() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_outOfFlowChildNeedsStaticPositionLayout(id())
    }
    return m_stateBitfields.hasFlag(.OutOfFlowChildNeedsStaticPositionLayout)
  }

  func preferredLogicalWidthsDirty() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_preferredLogicalWidthsDirty(id())
    }
    return m_stateBitfields.hasFlag(.PreferredLogicalWidthsDirty)
  }

  func isSelectionBorder() -> Bool {
    assert(isNativeImpl())
    let st = selectionState()
    return st == .Start
      || st == .End
      || st == .Both
      || CPtrToInt(view().selection().start()?.id()) == CPtrToInt(id())
      || CPtrToInt(view().selection().end()?.id()) == CPtrToInt(id())
  }

  func hasNonVisibleOverflow() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_hasNonVisibleOverflow(id())
    }
    return m_stateBitfields.hasFlag(.HasNonVisibleOverflow)
  }

  func hasPotentiallyScrollableOverflow() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasPotentiallyScrollableOverflow(id()) }
    // We only need to test one overflow dimension since 'visible' and 'clip' always get accompanied
    // with 'clip' or 'visible' in the other dimension (see Style::Adjuster::adjust).
    return hasNonVisibleOverflow() && style().overflowX() != .Clip
      && style().overflowX() != .Visible
  }

  func hasTransformRelatedProperty() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasTransformRelatedProperty(id()) }
    return m_stateBitfields.hasFlag(.HasTransformRelatedProperty)  // Transform, perspective or transform-style: preserve-3d.
  }

  func isTransformed() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isTransformed(id()) }
    return hasTransformRelatedProperty() && (style().affectsTransform() || hasSVGTransform())
  }

  func hasTransformOrPerspective() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_hasTransformOrPerspective(id()) }
    return hasTransformRelatedProperty() && (isTransformed() || style().hasPerspective())
  }

  func capturedInViewTransition() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_capturedInViewTransition(id()) }
    return m_stateBitfields.hasFlag(.CapturedInViewTransition)
  }

  func setCapturedInViewTransition(_ captured: Bool) {
    assert(isNativeImpl())
    if capturedInViewTransition() == captured {
      return
    }

    var layerToInvalidate: RenderLayerWrapper? = nil
    if isDocumentElementRenderer() {
      layerToInvalidate = view().layer()
    } else if hasLayer() {
      layerToInvalidate = (self as! RenderLayerModelObjectWrapper).layer()
    }

    layerToInvalidate?.setNeedsPostLayoutCompositingUpdate()

    // Invalidate transform applied by `RenderLayerBacking::updateTransform`.
    layerToInvalidate?.setNeedsCompositingGeometryUpdate()
  }

  // When the document element is captured, the captured contents uses the RenderView
  // instead. Returns the capture state with this adjustment applied.
  func effectiveCapturedInViewTransition() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_effectiveCapturedInViewTransition(id()) }
    if isDocumentElementRenderer() {
      return false
    }
    if isRenderView() {
      return document().activeViewTransitionCapturedDocumentElement()
    }
    return capturedInViewTransition()
  }

  func preservesNewline() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_preservesNewline(id()) }
    return !isRenderSVGInlineText() && style().preserveNewline()
  }

  func view() -> RenderViewWrapper {
    if !isNativeImpl() {
      let viewRaw = wk_interop.RenderObject_view(id())
      guard let scionViewRaw = wk_interop.RenderObject_scion(viewRaw) else {
        return RenderViewWrapper(p: viewRaw!)
      }
      return Unmanaged<RenderViewWrapper>.fromOpaque(scionViewRaw).takeUnretainedValue()
    }
    return document().renderView()!
  }

  func checkedView() -> RenderViewWrapper {
    assert(isNativeImpl())
    return view()  // TODO(asuhan): just remove this wrapper, not needed in Swift
  }

  // Returns true if this renderer is rooted.
  func isRooted() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRooted(id()) }
    return isDescendantOf(ancestor: view())
  }

  func node() -> NodeWrapper? {
    if !isNativeImpl() {
      guard let raw = wk_interop.RenderObject_node(id()) else { return nil }
      return createNodeWrapper(raw)
    }
    if isAnonymous() {
      return nil
    }
    return m_node
  }

  func protectedNode() -> NodeWrapper? {
    assert(isNativeImpl())
    return node()
  }

  // Returns the styled node that caused the generation of this renderer.
  // This is the same as node() except for renderers of :before and :after
  // pseudo elements for which their parent node is returned.
  func generatingNode() -> NodeWrapper? {
    assert(isNativeImpl())
    return isPseudoElement() ? generatingPseudoHostElement() : node()
  }

  func generatingPseudoHostElement() -> NodeWrapper? {
    assert(isNativeImpl())
    return (node() as! PseudoElementWrapper).hostElement()
  }

  func nonPseudoNode() -> NodeWrapper? {
    if !isNativeImpl() {
      guard let raw = wk_interop.RenderObject_nonPseudoNode(id()) else { return nil }
      return createNodeWrapper(raw)
    }
    return isPseudoElement() ? nil : node()
  }

  func document() -> Document {
    if !isNativeImpl() {
      return Document(wk_interop.RenderObject_document(id()))
    }
    return m_node!.document()
  }

  func protectedDocument() -> Document {
    assert(isNativeImpl())
    return document()  // TODO(asuhan): just remove this wrapper, not needed in Swift
  }

  func treeScopeForSVGReferences() -> TreeScopeWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func frame() -> LocalFrameWrapper {
    if !isNativeImpl() {
      return LocalFrameWrapper(wk_interop.RenderObject_frame(id()))
    }
    return document().frame()!
  }

  func protectedFrame() -> LocalFrameWrapper {
    assert(isNativeImpl())
    return frame()
  }  // TODO(asuhan): just remove this wrapper, not needed in Swift

  func page() -> PageWrapper {
    if !isNativeImpl() {
      return PageWrapper(wk_interop.RenderObject_page(id()))
    }
    // The render tree will always be torn down before Frame is disconnected from Page,
    // so it's safe to assume Frame::page() is non-null as long as there are live RenderObjects.
    return frame().page()!
  }

  func settings() -> SettingsWrapper {
    if !isNativeImpl() { return SettingsWrapper(wk_interop.RenderObject_settings(id())) }
    return page().settings()
  }

  // Returns the object containing this one. Can be different from parent for positioned elements.
  // If repaintContainer and repaintContainerSkipped are not null, on return *repaintContainerSkipped
  // is true if the renderer returned is an ancestor of repaintContainer.
  func container() -> RenderElementWrapper? {
    if !isNativeImpl() {
      return createRenderObjectWrapperOrNative(wk_interop.RenderObject_container(id()))
        as! RenderElementWrapper?
    }
    var repaintContainerSkipped: Bool? = nil
    return containerForElement(
      renderer: self, repaintContainer: nil, repaintContainerSkipped: &repaintContainerSkipped)
  }

  func container(_ repaintContainer: RenderLayerModelObjectWrapper?) -> (
    RenderElementWrapper?, Bool
  ) {
    assert(isNativeImpl())
    var repaintContainerSkipped: Bool? = false
    let element = containerForElement(
      renderer: self, repaintContainer: repaintContainer,
      repaintContainerSkipped: &repaintContainerSkipped)
    return (element, repaintContainerSkipped!)
  }

  func offsetParent() -> RenderBoxModelObjectWrapper? {
    assert(isNativeImpl())
    // If any of the following holds true return null and stop this algorithm:
    // A is the root element.
    // A is the HTML body element.
    // The computed value of the position property for element A is fixed.
    if isDocumentElementRenderer() || isBody() || isFixedPositioned() {
      return nil
    }

    // If A is an area HTML element which has a map HTML element somewhere in the ancestor
    // chain return the nearest ancestor map HTML element and stop this algorithm.
    // FIXME: Implement!

    // Return the nearest ancestor element of A for which at least one of the following is
    // true and stop this algorithm if such an ancestor is found:
    //     * The element is a containing block of absolutely-positioned descendants (regardless
    //       of whether there are any absolutely-positioned descendants).
    //     * It is the HTML body element.
    //     * The computed value of the position property of A is static and the ancestor
    //       is one of the following HTML elements: td, th, or table.
    //     * Our own extension: if there is a difference in the effective zoom

    let skipTables = isPositioned()
    var currZoom = style().usedZoom()
    var current = parent()
    while current != nil
      && (current!.element() == nil
        || (!current!.canContainAbsolutelyPositionedObjects() && !current!.isBody()))
    {
      let element = current!.element()
      if !skipTables && element != nil
        && ((element! is HTMLTableElementWrapper) || (element! is HTMLTableCellElementWrapper))
      {
        break
      }

      let newZoom = current!.style().usedZoom()
      if currZoom != newZoom {
        break
      }
      currZoom = newZoom
      current = current!.parent()
    }

    return current as? RenderBoxModelObjectWrapper
  }

  func setPreferredLogicalWidthsDirty(
    shouldBeDirty: Bool, markParents: MarkingBehavior = .MarkContainingBlockChain
  ) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setPreferredLogicalWidthsDirty(
        id(), shouldBeDirty, markParents == .MarkContainingBlockChain)
      return
    }
    let alreadyDirty = preferredLogicalWidthsDirty()
    m_stateBitfields.setFlag(.PreferredLogicalWidthsDirty, shouldBeDirty)
    if shouldBeDirty && !alreadyDirty && markParents == .MarkContainingBlockChain
      && (isRenderText() || !style().hasOutOfFlowPosition())
    {
      invalidateContainerPreferredLogicalWidths()
    }
  }

  func invalidateContainerPreferredLogicalWidths() {
    assert(isNativeImpl())
    // In order to avoid pathological behavior when inlines are deeply nested, we do include them
    // in the chain that we mark dirty (even though they're kind of irrelevant).
    var ancestor = isRenderTableCell() ? containingBlock() : container()
    while ancestor != nil && !ancestor!.preferredLogicalWidthsDirty() {
      // Don't invalidate the outermost object of an unrooted subtree. That object will be
      // invalidated when the subtree is added to the document.
      let container =
        ancestor!.isRenderTableCell() ? ancestor!.containingBlock() : ancestor!.container()
      if container == nil && !ancestor!.isRenderView() {
        break
      }

      ancestor!.m_stateBitfields.setFlag(.PreferredLogicalWidthsDirty, true)
      if ancestor!.style().hasOutOfFlowPosition() {
        // A positioned object has no effect on the min/max width of its containing block ever.
        // We can optimize this case and not go up any further.
        break
      }
      ancestor = container
    }
  }

  func setHasOutlineAutoAncestor(hasOutlineAutoAncestor: Bool = true) {
    assert(isNativeImpl())
    if hasOutlineAutoAncestor || hasRareData() {
      ensureRareData().hasOutlineAutoAncestor = hasOutlineAutoAncestor
    }
  }

  func setPaintContainmentApplies(_ value: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.PaintContainmentApplies, value)
  }

  func setHasSVGTransform(_ value: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.HasSVGTransform, value)
  }

  func isComposited() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isComposited(id()) }
    return hasLayer() && (self as! RenderLayerModelObjectWrapper).layer()!.isComposited()
  }

  func hitTest(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ accumulatedOffset: LayoutPointWrapper,
    _ hitTestFilter: HitTestFilter = .HitTestAll
  ) -> Bool {
    if !isNativeImpl() {
      return hitTestWk(
        self, request, &result, locationInContainer, accumulatedOffset, hitTestFilter)
    }
    var inside = false
    if hitTestFilter != .HitTestSelf {
      // First test the foreground layer (lines and inlines).
      inside = nodeAtPoint(
        request, &result, locationInContainer, accumulatedOffset, .HitTestForeground)

      // Test floats next.
      if !inside {
        inside = nodeAtPoint(
          request, &result, locationInContainer, accumulatedOffset, .HitTestFloat)
      }

      // Finally test to see if the mouse is in the background (within a child block's background).
      if !inside {
        inside = nodeAtPoint(
          request, &result, locationInContainer, accumulatedOffset, .HitTestChildBlockBackgrounds)
      }
    }

    // See if the mouse is inside us but not any of our descendants
    if hitTestFilter != .HitTestDescendants && !inside {
      inside = nodeAtPoint(
        request, &result, locationInContainer, accumulatedOffset, .HitTestBlockBackground)
    }

    return inside
  }

  func nodeForHitTest() -> NodeWrapper? {
    assert(isNativeImpl())
    var node = self.node()
    // If we hit the anonymous renderers inside generated content we should
    // actually hit the generated content so walk up to the PseudoElement.
    if node == nil && (parent()?.isBeforeOrAfterContent() ?? false) {
      var renderer = parent()
      while renderer != nil && node == nil {
        node = renderer!.element()
        renderer = renderer!.parent()
      }
    }
    return node
  }

  func nodeAtPoint(
    _ request: HitTestRequestWrapper, _ result: inout HitTestResultWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ accumulatedOffset: LayoutPointWrapper,
    _ action: HitTestAction
  ) -> Bool {
    return false
  }

  // Convert a local quad to absolute coordinates, taking transforms into account.
  func localToAbsoluteQuad(_ quad: FloatQuad, _ mode: MapCoordinatesMode, _ wasFixed: inout Bool?)
    -> FloatQuad
  {
    assert(isNativeImpl())
    return localToContainerQuad(localQuad: quad, container: nil, mode: mode, wasFixed: &wasFixed)
  }

  func absoluteToLocal(_ containerPoint: FloatPoint, _ mode: MapCoordinatesMode = []) -> FloatPoint
  {
    assert(isNativeImpl())
    let transformState = TransformState(.UnapplyInverseTransformDirection, containerPoint)
    mapAbsoluteToLocalPoint(mode, transformState)
    transformState.flatten()

    return transformState.lastPlanarPoint()
  }

  func absoluteToLocalQuad(_ quad: FloatQuad, _ mode: MapCoordinatesMode = .UseTransforms)
    -> FloatQuad
  {
    assert(isNativeImpl())
    let transformState = TransformState(
      .UnapplyInverseTransformDirection, quad.boundingBox().center(), quad)
    mapAbsoluteToLocalPoint(mode, transformState)
    transformState.flatten()
    return transformState.lastPlanarQuad()
  }

  // Convert a local quad into the coordinate system of container, taking transforms into account.
  func localToContainerQuad(
    localQuad: FloatQuad, container: RenderLayerModelObjectWrapper?,
    mode: MapCoordinatesMode = [.UseTransforms]
  ) -> FloatQuad {
    assert(isNativeImpl())
    var wasFixed: Bool? = nil
    return localToContainerQuad(
      localQuad: localQuad, container: container, mode: mode, wasFixed: &wasFixed)
  }

  func localToContainerQuad(
    localQuad: FloatQuad, container: RenderLayerModelObjectWrapper?, mode: MapCoordinatesMode,
    wasFixed: inout Bool?
  ) -> FloatQuad {
    assert(isNativeImpl())
    // Track the point at the center of the quad's bounding box. As mapLocalToContainer() calls offsetFromContainer(),
    // it will use that point as the reference point to decide which column's transform to apply in multiple-column blocks.
    let transformState = TransformState(
      .ApplyTransformDirection, localQuad.boundingBox().center(), localQuad)
    mapLocalToContainer(container, transformState, mode.union(.ApplyContainerFlip), &wasFixed)
    transformState.flatten()

    return transformState.lastPlanarQuad()
  }

  func localToContainerPoint(
    localPoint: FloatPoint, container: RenderLayerModelObjectWrapper?, wasFixed: inout Bool?,
    mode: MapCoordinatesMode = .UseTransforms
  ) -> FloatPoint {
    assert(isNativeImpl())
    let transformState = TransformState(.ApplyTransformDirection, localPoint)
    mapLocalToContainer(container, transformState, mode.union(.ApplyContainerFlip), &wasFixed)
    transformState.flatten()

    return transformState.lastPlanarPoint()
  }

  func localToContainerPoint(
    localPoint: FloatPoint, container: RenderLayerModelObjectWrapper?,
    mode: MapCoordinatesMode = .UseTransforms
  ) -> FloatPoint {
    assert(isNativeImpl())
    var wasFixed: Bool? = nil
    return localToContainerPoint(
      localPoint: localPoint, container: container, wasFixed: &wasFixed, mode: mode)
  }

  // Return the offset from the container() renderer (excluding transforms). In multi-column layout,
  // different offsets apply at different points, so return the offset that applies to the given point.
  func offsetFromContainer(
    _ container: RenderElementWrapper, _ physicalPoint: LayoutPointWrapper,
    _ offsetDependsOnPoint: inout Bool?
  ) -> LayoutSizeWrapper {
    assert(isNativeImpl())
    assert(CPtrToInt(container.id()) == CPtrToInt(self.container()?.id()))

    var offset = LayoutSizeWrapper()
    if let box = container as? RenderBoxWrapper {
      offset -= toLayoutSize(point: LayoutPointWrapper(point: box.scrollPosition()))
    }

    if offsetDependsOnPoint != nil {
      offsetDependsOnPoint = container is RenderFragmentedFlowWrapper
    }

    return offset
  }

  // Return the offset from an object up the container() chain. Asserts that none of the intermediate objects have transforms.
  func offsetFromAncestorContainer(_ container: RenderElementWrapper) -> LayoutSizeWrapper {
    assert(isNativeImpl())
    var offset = LayoutSizeWrapper()
    var referencePoint = LayoutPointWrapper()
    var currentContainer = self
    repeat {
      let nextContainer = currentContainer.container()!
      assert(!currentContainer.isTransformed())
      var unused: Bool? = nil
      let currentOffset = currentContainer.offsetFromContainer(
        nextContainer, referencePoint, &unused)
      offset += currentOffset
      referencePoint.move(s: currentOffset)
      currentContainer = nextContainer
    } while CPtrToInt(currentContainer.id()) != CPtrToInt(container.id())

    return offset
  }

  func minPreferredLogicalWidth() -> LayoutUnit {
    assert(!isNativeImpl())
    return LayoutUnit.fromRawValue(
      value: wk_interop.RenderObject_minPreferredLogicalWidth(id()))
  }

  func maxPreferredLogicalWidth() -> LayoutUnit {
    assert(!isNativeImpl())
    return LayoutUnit.fromRawValue(
      value: wk_interop.RenderObject_maxPreferredLogicalWidth(id()))
  }

  func markContainingBlocksForLayout(layoutRoot: RenderElementWrapper? = nil)
    -> RenderElementWrapper?
  {
    assert(isNativeImpl())
    assert(!isSetNeedsLayoutForbidden())
    if self is RenderViewWrapper {
      return self as! RenderElementWrapper?
    }

    var ancestor = container()

    var simplifiedNormalFlowLayout =
      needsSimplifiedNormalFlowLayout() && !selfNeedsLayout() && !normalChildNeedsLayout()
    var hasOutOfFlowPosition = isOutOfFlowPositioned()

    while ancestor != nil {
      // TODO(asuhan): SetLayoutNeededForbiddenScope

      // Don't mark the outermost object of an unrooted subtree. That object will be
      // marked when the subtree is added to the document.
      var container = ancestor!.container()
      if container == nil && !ancestor!.isRenderView() {
        // Internal render tree shuffle.
        return nil
      }

      if hasOutOfFlowPosition {
        let willSkipRelativelyPositionedInlines =
          !ancestor!.isRenderBlock() || ancestor!.isAnonymousBlock()
        // Skip relatively positioned inlines and anonymous blocks to get to the enclosing RenderBlock.
        while ancestor != nil && (!ancestor!.isRenderBlock() || ancestor!.isAnonymousBlock()) {
          ancestor = ancestor!.container()
        }
        if ancestor == nil || ancestor!.posChildNeedsLayout() {
          return nil
        }
        if willSkipRelativelyPositionedInlines {
          container = ancestor!.container()
        }
        ancestor!.setPosChildNeedsLayoutBit(b: true)
        simplifiedNormalFlowLayout = true
      } else if simplifiedNormalFlowLayout {
        if ancestor!.needsSimplifiedNormalFlowLayout() {
          return nil
        }
        ancestor!.setNeedsSimplifiedNormalFlowLayoutBit(b: true)
      } else {
        if ancestor!.normalChildNeedsLayout() {
          return nil
        }
        ancestor!.setNormalChildNeedsLayoutBit(b: true)
      }
      assert(!ancestor!.isSetNeedsLayoutForbidden())

      if layoutRoot != nil {
        // Having a valid layout root also mean we should not stop at layout boundaries.
        if CPtrToInt(ancestor!.id()) == CPtrToInt(layoutRoot!.id()) {
          return layoutRoot
        }
      } else if objectIsRelayoutBoundary(object: ancestor!) {
        return ancestor
      }

      hasOutOfFlowPosition = ancestor!.isOutOfFlowPositioned()
      if hasOutOfFlowPosition {
        setIsSimplifiedLayoutRootForLayerIfApplicable(renderElement: ancestor!)
      }
      ancestor = container
    }
    return nil
  }

  func setNeedsLayout(markParents: MarkingBehavior = .MarkContainingBlockChain) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setNeedsLayout(id(), markParents.rawValue)
      return
    }
    assert(!isSetNeedsLayoutForbidden())
    if selfNeedsLayout() {
      return
    }
    m_stateBitfields.setFlag(.NeedsLayout)
    if markParents == .MarkContainingBlockChain {
      scheduleLayout(layoutRoot: markContainingBlocksForLayout())
    }
    if hasLayer() {
      setLayerNeedsFullRepaint()
    }
  }

  enum HadSkippedLayout {
    case No
    case Yes
  }

  func clearNeedsLayout(hadSkippedLayout: HadSkippedLayout = .No) {
    if !isNativeImpl() {
      wk_interop.RenderObject_clearNeedsLayout(id(), hadSkippedLayout == .Yes)
      return
    }
    // FIXME: Consider not setting the "ever had layout" bit to true when "hadSkippedLayout"
    setEverHadLayout()
    setHadSkippedLayout(hadSkippedLayout == .Yes)

    if let renderElement = self as? RenderElementWrapper {
      renderElement.setLayoutIdentifier(
        renderElement.view().frameView().layoutContext().layoutIdentifier())
    }
    m_stateBitfields.clearFlag(.NeedsLayout)
    setPosChildNeedsLayoutBit(b: false)
    setNeedsSimplifiedNormalFlowLayoutBit(b: false)
    setNormalChildNeedsLayoutBit(b: false)
    setOutOfFlowChildNeedsStaticPositionLayoutBit(b: false)
    setNeedsPositionedMovementLayoutBit(b: false)
    #if ASSERT_ENABLED
      checkBlockPositionedObjectsNeedLayout()
    #endif
  }

  func setNeedsLayoutAndPrefWidthsRecalc() {
    assert(isNativeImpl())
    setNeedsLayout()
    setPreferredLogicalWidthsDirty(shouldBeDirty: true)
  }

  func setPositionState(_ position: PositionType) {
    assert(isNativeImpl())
    assert((position != .Absolute && position != .Fixed) || isRenderBox())
    m_stateBitfields.setPositionedState(position)
  }

  func clearPositionedState() {
    assert(isNativeImpl())
    m_stateBitfields.clearPositionedState()
  }

  func setFloating(_ b: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.Floating, b)
  }

  func setInline(_ b: Bool) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.IsBlock, !b)
  }

  func setHasVisibleBoxDecorations(_ b: Bool = true) {
    assert(isNativeImpl())
    if !b {
      m_stateBitfields.setBoxDecorationState(.None)
      return
    }
    if hasVisibleBoxDecorations() {
      return
    }
    m_stateBitfields.setBoxDecorationState(.InvalidObscurationStatus)
  }

  func invalidateBackgroundObscurationStatus() {
    assert(isNativeImpl())
    if !hasVisibleBoxDecorations() {
      return
    }
    m_stateBitfields.setBoxDecorationState(.InvalidObscurationStatus)
  }

  func computeBackgroundIsKnownToBeObscured(_ paintOffset: LayoutPointWrapper) -> Bool {
    return false
  }

  func setReplacedOrInlineBlock(_ b: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.IsReplacedOrInlineBlock, b)
  }

  func setHorizontalWritingMode(_ b: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.VerticalWritingMode, !b)
  }

  func setHasNonVisibleOverflow(_ b: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.HasNonVisibleOverflow, b)
  }

  func setHasLayer(_ b: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.HasLayer, b)
  }

  func setHasTransformRelatedProperty(_ b: Bool = true) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.HasTransformRelatedProperty, b)
  }

  func setHasReflection(_ hasReflection: Bool = true) {
    assert(isNativeImpl())
    if hasReflection || hasRareData() {
      ensureRareData().hasReflection = hasReflection
    }
  }

  func protectedNodeForHitTest() -> NodeWrapper? {
    assert(isNativeImpl())
    return nodeForHitTest()
  }

  func updateHitTestResult(result: inout HitTestResultWrapper, point: LayoutPointWrapper) {
    assert(isNativeImpl())
    if result.innerNode() != nil {
      return
    }

    if let node = nodeForHitTest() {
      result.setInnerNode(node)
      if result.innerNonSharedNode() == nil {
        result.setInnerNonSharedNode(node)
      }
      result.setLocalPoint(point)
    }
  }

  func positionForPoint(_ point: LayoutPointWrapper, _ source: HitTestSource) -> Position {
    assert(isNativeImpl())
    // FIXME: This should just create a Position object instead (webkit.org/b/168566).
    return positionForPoint(point, source, nil).deepEquivalent()
  }

  func positionForPoint(
    _ point: LayoutPointWrapper, _ source: HitTestSource,
    _ fragment: RenderFragmentContainerWrapper?
  ) -> VisiblePosition {
    assert(isNativeImpl())
    return createVisiblePosition(caretMinOffset(), .Downstream)
  }

  func createVisiblePosition(_ offset: Int32, _ affinity: Affinity) -> VisiblePosition {
    assert(isNativeImpl())
    // If this is a non-anonymous renderer in an editable area, then it's simple.
    if let node = nonPseudoNode() {
      if !node.hasEditableStyle() {
        // If it can be found, we prefer a visually equivalent position that is editable.
        let position = makeDeprecatedLegacyPosition(node, UInt32(offset))
        var candidate = position.downstream(.CanCrossEditingBoundary)
        if candidate.deprecatedNode()!.hasEditableStyle() {
          return VisiblePosition(candidate, affinity)
        }
        candidate = position.upstream(.CanCrossEditingBoundary)
        if candidate.deprecatedNode()!.hasEditableStyle() {
          return VisiblePosition(candidate, affinity)
        }
      }
      // FIXME: Eliminate legacy editing positions
      return VisiblePosition(makeDeprecatedLegacyPosition(node, UInt32(offset)), affinity)
    }

    // We don't want to cross the boundary between editable and non-editable
    // regions of the document, but that is either impossible or at least
    // extremely unlikely in any normal case because we stop as soon as we
    // find a single non-anonymous renderer.

    // Find a nearby non-anonymous renderer.
    var child: RenderObjectWrapper? = self
    while true {
      let parent = child!.parent()
      if parent == nil {
        break
      }
      // Find non-anonymous content after.
      var renderer = child
      while true {
        renderer = renderer!.nextInPreOrder(stayWithin: parent)
        if renderer == nil {
          break
        }
        if let node = renderer!.nonPseudoNode() {
          return VisiblePosition(firstPositionInOrBeforeNode(node))
        }
      }

      // Find non-anonymous content before.
      renderer = child
      while true {
        renderer = renderer!.previousInPreOrder()
        if renderer == nil || CPtrToInt(renderer!.id()) == CPtrToInt(parent!.id()) {
          break
        }
        if let node = renderer!.nonPseudoNode() {
          return VisiblePosition(lastPositionInOrAfterNode(node))
        }
      }

      // Use the parent itself unless it too is anonymous.
      if let element = parent!.nonPseudoElement() {
        return VisiblePosition(firstPositionInOrBeforeNode(element))
      }

      // Repeat at the next level up.
      child = parent
    }

    // Everything was anonymous. Give up.
    return VisiblePosition()
  }

  func createVisiblePosition(_ position: Position) -> VisiblePosition {
    assert(isNativeImpl())
    if position.isNotNull() {
      return VisiblePosition(position)
    }

    assert(node() == nil)
    return createVisiblePosition(0, .Downstream)
  }

  func containingBlock() -> RenderBlockWrapper? {
    if !isNativeImpl() {
      if let unwrapped = wk_interop.RenderObject_containingBlock(id()) {
        if let nativeBlock = createRenderObjectWrapperOrNative(unwrapped) as? RenderBlockWrapper,
          nativeBlock.isNativeImpl()
        {
          return nativeBlock
        }
        // TODO(asuhan): decide the type correctly
        if wk_interop.RenderObject_isRenderListItem(unwrapped) {
          return RenderListItemWrapper(p: unwrapped)
        }
        return RenderBlockWrapper(p: unwrapped)
      }
      return nil
    }
    // FIXME: See https://bugs.webkit.org/show_bug.cgi?id=270977 for RenderLineBreak special treatment.
    if self is RenderTextWrapper || self is RenderLineBreakWrapper {
      return RenderObjectWrapper.containingBlockForPositionType(
        positionType: .Static, renderer: self)
    }

    let containingBlockForRenderer = { (renderer: RenderElementWrapper) -> RenderBlockWrapper? in
      if isInTopLayerOrBackdrop(style: renderer.style(), element: renderer.element()) {
        return renderer.view()
      }
      return RenderObjectWrapper.containingBlockForPositionType(
        positionType: renderer.style().position(), renderer: renderer)
    }

    if parent() == nil, let part = self as? RenderScrollbarPartWrapper {
      if let scrollbarPart = part.rendererOwningScrollbar() {
        return containingBlockForRenderer(scrollbarPart)
      }
      return nil
    }
    return containingBlockForRenderer(self as! RenderElementWrapper)
  }

  static func containingBlockForPositionType(
    positionType: PositionType, renderer: RenderObjectWrapper
  )
    -> RenderBlockWrapper?
  {
    if positionType == .Static || positionType == .Relative || positionType == .Sticky {
      var ancestor = renderer.parent()
      while ancestor != nil
        && ((ancestor!.isInline() && !ancestor!.isReplacedOrInlineBlock())
          || !ancestor!.isRenderBlock())
      {
        ancestor = ancestor!.parent()
      }
      return ancestor as! RenderBlockWrapper?
    }

    if positionType == .Absolute {
      if renderer is RenderInlineWrapper && renderer.style().position() == .Relative {
        // A relatively positioned RenderInline forwards its absolute positioned descendants to
        // its nearest non-anonymous containing block (to avoid having positioned objects list in RenderInlines).
        return nearestNonAnonymousContainingBlockIncludingSelf(renderer: renderer.parent())
      }
      var ancestor = renderer.parent()
      while ancestor != nil && !ancestor!.canContainAbsolutelyPositionedObjects() {
        ancestor = ancestor!.parent()
      }
      // Make sure we only return non-anonymous RenderBlock as containing block.
      return nearestNonAnonymousContainingBlockIncludingSelf(renderer: ancestor)
    }

    if positionType == .Fixed {
      var ancestor = renderer.parent()
      while ancestor != nil && !ancestor!.canContainFixedPositionObjects() {
        if isInTopLayerOrBackdrop(style: ancestor!.style(), element: ancestor!.element()) {
          return renderer.view()
        }
        ancestor = ancestor!.parent()
      }
      return nearestNonAnonymousContainingBlockIncludingSelf(renderer: ancestor)
    }

    fatalError("Not reached")
  }

  // Build an array of quads in absolute coords for line boxes
  func absoluteQuads(_ quads: inout [FloatQuad], _ wasFixed: inout Bool?) {}

  func absoluteQuads(_ quads: inout [FloatQuad]) {
    var unused: Bool? = nil
    absoluteQuads(&quads, &unused)
  }

  func absoluteBoundingBoxRect(_ useTransforms: Bool = true) -> IntRect {
    var unused: Bool? = nil
    return absoluteBoundingBoxRect(useTransforms, &unused)
  }

  func absoluteBoundingBoxRect(_ useTransforms: Bool, _ wasFixed: inout Bool?) -> IntRect {
    assert(isNativeImpl())
    if useTransforms {
      var quads: [FloatQuad] = []
      absoluteQuads(&quads, &wasFixed)
      return enclosingIntRect(rect: unitedBoundingBoxes(quads))
        .toRectWithExtentsClippedToNumericLimits()
    }

    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // Convert the given local point to absolute coordinates. If OptionSet<MapCoordinatesMode> includes UseTransforms, take transforms into account.
  func localToAbsolute(
    localPoint: FloatPoint = FloatPoint(), mode: MapCoordinatesMode = MapCoordinatesMode()
  ) -> FloatPoint {
    assert(isNativeImpl())
    var unused: Bool? = nil
    return localToAbsolute(localPoint, mode, &unused)
  }

  func localToAbsolute(
    _ localPoint: FloatPoint, _ mode: MapCoordinatesMode, _ wasFixed: inout Bool?
  ) -> FloatPoint {
    assert(isNativeImpl())
    let transformState = TransformState(.ApplyTransformDirection, localPoint)
    mapLocalToContainer(nil, transformState, mode.union(.ApplyContainerFlip), &wasFixed)
    transformState.flatten()

    return transformState.lastPlanarPoint()
  }

  func style() -> RenderStyleWrapper {
    if !isNativeImpl() {
      return convert_render_style(p: wk_interop.RenderObject_style(id()))
    }
    if isRenderText() {
      return m_parent!.style()
    }
    return (self as! RenderElementWrapper).elementStyle()
  }

  func firstLineStyle() -> RenderStyleWrapper {
    assert(isNativeImpl())
    if isRenderText() {
      return m_parent!.elementFirstLineStyle()
    }
    return (self as! RenderElementWrapper).elementFirstLineStyle()
  }

  // Anonymous blocks that are part of of a continuation chain will return their inline continuation's outline style instead.
  // This is typically only relevant when repainting.
  func outlineStyleForRepaint() -> RenderStyleWrapper {
    assert(isNativeImpl())
    return style()
  }

  // Return the RenderLayerModelObject in the container chain which is responsible for painting this object, or nullptr
  // if painting is root-relative. This is the container that should be passed to the 'forRepaint' functions.
  struct RepaintContainerStatus {
    let fullRepaintIsScheduled: Bool  // Either the repaint container or a layer in-between has already been scheduled for full repaint.
    let renderer: RenderLayerModelObjectWrapper?
  }

  func containerForRepaint() -> RepaintContainerStatus {
    assert(isNativeImpl())
    var repaintContainer: RenderLayerModelObjectWrapper? = nil
    var fullRepaintAlreadyScheduled = false

    if view().usesCompositing(), let parentLayer = enclosingLayer() {
      let compLayerStatus = parentLayer.enclosingCompositingLayerForRepaint()
      if compLayerStatus.layer != nil {
        repaintContainer = compLayerStatus.layer!.renderer()
        fullRepaintAlreadyScheduled =
          compLayerStatus.fullRepaintAlreadyScheduled
          && canRelyOnAncestorLayerFullRepaint(self, compLayerStatus.layer!)
      }
    }
    if view().hasSoftwareFilters(), let parentLayer = enclosingLayer(),
      let enclosingFilterLayer = parentLayer.enclosingFilterLayer()
    {
      fullRepaintAlreadyScheduled =
        parentLayer.needsFullRepaint() && canRelyOnAncestorLayerFullRepaint(self, parentLayer)
      return RepaintContainerStatus(
        fullRepaintIsScheduled: fullRepaintAlreadyScheduled,
        renderer: enclosingFilterLayer.renderer())
    }

    // If we have a flow thread, then we need to do individual repaints within the RenderFragmentContainers instead.
    // Return the flow thread as a repaint container in order to create a chokepoint that allows us to change
    // repainting to do individual region repaints.
    if let parentRenderFragmentedFlow = enclosingFragmentedFlow() {
      // If we have already found a repaint container then we will repaint into that container only if it is part of the same
      // flow thread. Otherwise we will need to catch the repaint call and send it to the flow thread.
      let repaintContainerFragmentedFlow = repaintContainer?.enclosingFragmentedFlow()
      if repaintContainerFragmentedFlow == nil
        || CPtrToInt(repaintContainerFragmentedFlow!.id())
          != CPtrToInt(parentRenderFragmentedFlow.id())
      {
        repaintContainer = parentRenderFragmentedFlow
      }
    }
    return RepaintContainerStatus(
      fullRepaintIsScheduled: fullRepaintAlreadyScheduled, renderer: repaintContainer)
  }

  // Actually do the repaint of rect r for this object which has been computed in the coordinate space
  // of repaintContainer. If repaintContainer is nullptr, repaint via the view.
  func repaintUsingContainer(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ r: LayoutRectWrapper,
    _ shouldClipToLayer: Bool = true
  ) {
    assert(isNativeImpl())
    if r.isEmpty() {
      return
    }

    var repaintContainer = repaintContainer
    if repaintContainer == nil {
      repaintContainer = view()
    }

    if let fragmentedFlow = repaintContainer as? RenderFragmentedFlowWrapper {
      fragmentedFlow.repaintRectangleInFragments(r)
      return
    }

    propagateRepaintToParentWithOutlineAutoIfNeeded(repaintContainer!, r)

    if repaintContainer!.hasFilter() && repaintContainer!.layer() != nil
      && repaintContainer!.layer()!.requiresFullLayerImageForFilters()
    {
      repaintContainer!.checkedLayer()!.setFilterBackendNeedsRepaintingInRect(r)
      return
    }

    if repaintContainer!.isRenderView() {
      let view = view()
      assert(CPtrToInt(repaintContainer!.id()) == CPtrToInt(view.id()))
      let viewHasCompositedLayer = view.isComposited()
      if !viewHasCompositedLayer || view.layer()!.backing()!.paintsIntoWindow() {
        var rect = r
        if viewHasCompositedLayer && view.layer()!.transform != nil {
          rect = LayoutRectWrapper(
            r: view.layer()!.transform!.mapRect(
              snapRectToDevicePixels(
                rect: rect, pixelSnappingFactor: document().deviceScaleFactor())))
        }
        view.repaintViewRectangle(rect)
        return
      }
    }

    if view().usesCompositing() {
      assert(repaintContainer!.isComposited())
      repaintContainer!.checkedLayer()!.setBackingNeedsRepaintInRect(
        r: r, shouldClip: shouldClipToLayer ? .ClipToLayer : .DoNotClipToLayer)
    }
  }

  // Repaint the entire object.  Called when, e.g., the color of a border changes, or when a border
  // style changes.
  enum ForceRepaint {
    case No
    case Yes
  }

  func repaint(forceRepaint: ForceRepaint = .No) {
    if !isNativeImpl() {
      wk_interop.RenderObject_repaint(id(), forceRepaint == .Yes)
      return
    }
    assert(
      isDescendantOf(ancestor: view()) || self is RenderScrollbarPartWrapper
        || self is RenderReplicaWrapper)

    if view().printing() {
      return
    }
    issueRepaint(nil, .No, forceRepaint)
  }

  // Repaint a specific subrectangle within a given object. The rect |r| is in the object's coordinate space.
  func repaintRectangle(repaintRect: LayoutRectWrapper, shouldClipToLayer: Bool = true) {
    assert(isNativeImpl())
    assert(isDescendantOf(ancestor: view()) || self is RenderScrollbarPartWrapper)
    return repaintRectangle(repaintRect, shouldClipToLayer ? .Yes : .No, .No)
  }

  enum ClipRepaintToLayer {
    case No
    case Yes
  }

  private func repaintRectangle(
    _ repaintRect: LayoutRectWrapper, _ shouldClipToLayer: ClipRepaintToLayer,
    _ forceRepaint: ForceRepaint, _ additionalRepaintOutsets: LayoutBoxExtent? = nil
  ) {
    assert(isNativeImpl())
    assert(
      isDescendantOf(ancestor: view()) || self is RenderScrollbarPartWrapper
        || self is RenderReplicaWrapper)

    if view().printing() {
      return
    }
    // FIXME: layoutDelta needs to be applied in parts before/after transforms and
    // repaint containers. https://bugs.webkit.org/show_bug.cgi?id=23308
    var dirtyRect = repaintRect
    dirtyRect.move(size: view().frameView().layoutContext().layoutDelta())
    issueRepaint(dirtyRect, shouldClipToLayer, forceRepaint, additionalRepaintOutsets)
  }

  struct VisibleRectContextOption: OptionSet {
    let rawValue: UInt8

    static let UseEdgeInclusiveIntersection = VisibleRectContextOption(rawValue: 1 << 0)
    static let ApplyCompositedClips = VisibleRectContextOption(rawValue: 1 << 1)
    static let ApplyCompositedContainerScrolls = VisibleRectContextOption(rawValue: 1 << 2)
    static let ApplyContainerClip = VisibleRectContextOption(rawValue: 1 << 3)
    static let CalculateAccurateRepaintRect = VisibleRectContextOption(rawValue: 1 << 4)
  }

  struct VisibleRectContext {
    init(
      hasPositionFixedDescendant: Bool = false, dirtyRectIsFlipped: Bool = false,
      _ options: VisibleRectContextOption = []
    ) {
      self.hasPositionFixedDescendant = hasPositionFixedDescendant
      self.dirtyRectIsFlipped = dirtyRectIsFlipped
      self.options = options
    }

    func repaintRectCalculation() -> RepaintRectCalculation {
      return options.contains(.CalculateAccurateRepaintRect) ? .Accurate : .Fast
    }

    var hasPositionFixedDescendant: Bool
    var dirtyRectIsFlipped: Bool
    var descendantNeedsEnclosingIntRect = false
    var options: VisibleRectContextOption
  }

  struct RepaintRects: Equatable {
    var clippedOverflowRect: LayoutRectWrapper  // Some rect (normally the visual overflow rect) mapped up to the repaint container, respecting clipping.
    var outlineBoundsRect: LayoutRectWrapper?  // A rect repsenting the extent of outlines and shadows, mapped to the repaint container, but not clipped.

    init(rect: LayoutRectWrapper = LayoutRectWrapper(), outlineBounds: LayoutRectWrapper? = nil) {
      clippedOverflowRect = rect
      outlineBoundsRect = outlineBounds
    }

    mutating func move(_ size: LayoutSizeWrapper) {
      clippedOverflowRect.move(size: size)
      outlineBoundsRect?.move(size: size)
    }

    mutating func moveBy(_ size: LayoutPointWrapper) {
      clippedOverflowRect.moveBy(offset: size)
      outlineBoundsRect?.moveBy(offset: size)
    }

    mutating func expand(_ size: LayoutSizeWrapper) {
      clippedOverflowRect.expand(size: size)
      outlineBoundsRect?.expand(size: size)
    }

    mutating func encloseToIntRects() {
      clippedOverflowRect = LayoutRectWrapper(rect: enclosingIntRect(rect: clippedOverflowRect))
      if outlineBoundsRect != nil {
        outlineBoundsRect = LayoutRectWrapper(rect: enclosingIntRect(rect: outlineBoundsRect!))
      }
    }

    mutating func unite(_ other: RepaintRects) {
      clippedOverflowRect.unite(other: other.clippedOverflowRect)
      if outlineBoundsRect != nil && other.outlineBoundsRect != nil {
        outlineBoundsRect!.unite(other: other.outlineBoundsRect!)
      }
    }

    mutating func flipForWritingMode(
      _ containerSize: LayoutSizeWrapper, _ isHorizontalWritingMode: Bool
    ) {
      if isHorizontalWritingMode {
        clippedOverflowRect.setY(y: containerSize.height() - clippedOverflowRect.maxY())
        if outlineBoundsRect != nil {
          outlineBoundsRect!.setY(y: containerSize.height() - outlineBoundsRect!.maxY())
        }
      } else {
        clippedOverflowRect.setX(x: containerSize.width() - clippedOverflowRect.maxX())
        if outlineBoundsRect != nil {
          outlineBoundsRect!.setX(x: containerSize.width() - outlineBoundsRect!.maxX())
        }
      }
    }

    // Returns true if intersecting (clippedOverflowRect remains non-empty).
    mutating func intersect(_ clipRect: LayoutRectWrapper) -> Bool {
      // Note the we only intersect clippedOverflowRect.
      clippedOverflowRect.intersect(other: clipRect)
      return !clippedOverflowRect.isEmpty()
    }

    // Returns true if intersecting (clippedOverflowRect remains non-empty).
    mutating func edgeInclusiveIntersect(_ clipRect: LayoutRectWrapper) -> Bool {
      // Note the we only intersect clippedOverflowRect.
      return clippedOverflowRect.edgeInclusiveIntersect(clipRect)
    }

    mutating func transform(_ matrix: TransformationMatrix) {
      clippedOverflowRect = matrix.mapRect(clippedOverflowRect)
      if outlineBoundsRect != nil {
        outlineBoundsRect = matrix.mapRect(outlineBoundsRect!)
      }
    }

    mutating func transform(_ matrix: TransformationMatrix, _ deviceScaleFactor: Float32) {
      let identicalRects = outlineBoundsRect != nil && outlineBoundsRect! == clippedOverflowRect
      clippedOverflowRect = LayoutRectWrapper(
        r: encloseRectToDevicePixels(
          rect: matrix.mapRect(clippedOverflowRect), pixelSnappingFactor: deviceScaleFactor))
      if identicalRects {
        outlineBoundsRect = clippedOverflowRect
      } else if outlineBoundsRect != nil {
        outlineBoundsRect = LayoutRectWrapper(
          r: encloseRectToDevicePixels(
            rect: matrix.mapRect(outlineBoundsRect!), pixelSnappingFactor: deviceScaleFactor))
      }
    }
  }

  // Returns the rect that should be repainted whenever this object changes. The rect is in the view's
  // coordinate space. This method deals with outlines and overflow.
  func absoluteClippedOverflowRectForRepaint() -> LayoutRectWrapper {
    if !isNativeImpl() {
      return convertLayoutRect(
        wk_interop.RenderObject_absoluteClippedOverflowRectForRepaint(id()))
    }
    return clippedOverflowRect(nil, RenderObjectWrapper.visibleRectContextForRepaint)
  }

  func clippedOverflowRect(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ context: VisibleRectContext
  ) -> LayoutRectWrapper {
    if !isNativeImpl() { return clippedOverflowRectInterop(self, repaintContainer, context) }
    let repaintRects = localRectsForRepaint(.No)
    if repaintRects.clippedOverflowRect.isEmpty() {
      return LayoutRectWrapper()
    }

    return computeRects(repaintRects, repaintContainer, context).clippedOverflowRect
  }

  func clippedOverflowRectForRepaint(_ repaintContainer: RenderLayerModelObjectWrapper?)
    -> LayoutRectWrapper
  {
    assert(isNativeImpl())
    return clippedOverflowRect(repaintContainer, RenderObjectWrapper.visibleRectContextForRepaint)
  }

  func rectWithOutlineForRepaint(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ outlineWidth: LayoutUnit
  ) -> LayoutRectWrapper {
    assert(isNativeImpl())
    var r = clippedOverflowRectForRepaint(repaintContainer)
    r.inflate(d: outlineWidth)
    return r
  }

  func outlineBoundsForRepaint(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ geometryMap: RenderGeometryMap? = nil
  )
    -> LayoutRectWrapper
  {
    assert(isNativeImpl())
    return LayoutRectWrapper()
  }

  // Given a rect in the object's coordinate space, compute a rect  in the coordinate space
  // of repaintContainer suitable for the given VisibleRectContext.
  func computeRects(
    _ rects: RepaintRects, _ repaintContainer: RenderLayerModelObjectWrapper?,
    _ context: VisibleRectContext
  ) -> RepaintRects {
    assert(isNativeImpl())
    return computeVisibleRectsInContainer(rects, repaintContainer, context)!
  }

  func computeRectForRepaint(
    rect: LayoutRectWrapper, repaintContainer: RenderLayerModelObjectWrapper?
  ) -> LayoutRectWrapper {
    assert(isNativeImpl())
    let repaintRects = RepaintRects(rect: rect)
    return computeRects(
      repaintRects, repaintContainer, RenderObjectWrapper.visibleRectContextForRepaint
    ).clippedOverflowRect
  }

  func computeFloatRectForRepaint(
    _ rect: FloatRectWrapper, _ repaintContainer: RenderLayerModelObjectWrapper?
  ) -> FloatRectWrapper {
    assert(isNativeImpl())
    return computeFloatVisibleRectInContainer(
      rect, repaintContainer, RenderObjectWrapper.visibleRectContextForRepaint)!
  }

  func rectsForRepaintingAfterLayout(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ repaintOutlineBounds: RepaintOutlineBounds
  ) -> RepaintRects {
    assert(isNativeImpl())
    let localRects = localRectsForRepaint(repaintOutlineBounds)
    if localRects.clippedOverflowRect.isEmpty() {
      return RepaintRects()
    }

    var result = computeRects(
      localRects, repaintContainer, RenderObjectWrapper.visibleRectContextForRepaint)
    if result.outlineBoundsRect != nil {
      result.outlineBoundsRect = LayoutRectWrapper(
        r: snapRectToDevicePixels(
          rect: result.outlineBoundsRect!, pixelSnappingFactor: document().deviceScaleFactor()))
    }

    return result
  }

  // Given a rect in the object's coordinate space, compute the location in container space where this rect is visible,
  // when clipping and scrolling as specified by the context. When using edge-inclusive intersection, return std::nullopt
  // rather than an empty rect if the rect is completely clipped out in container space.
  func computeVisibleRectsInContainer(
    _ rects: RepaintRects, _ container: RenderLayerModelObjectWrapper?,
    _ context: VisibleRectContext
  ) -> RepaintRects? {
    if !isNativeImpl() {
      return computeVisibleRectsInContainerInterop(self, rects, container, context)
    }
    if CPtrToInt(container?.id()) == CPtrToInt(id()) {
      return rects
    }

    guard let parent = parent() else { return rects }

    var adjustedRects = rects
    if parent.hasNonVisibleOverflow() {
      let isEmpty = !(parent as! RenderLayerModelObjectWrapper).applyCachedClipAndScrollPosition(
        &adjustedRects, container, context)
      if isEmpty {
        if context.options.contains(.UseEdgeInclusiveIntersection) {
          return nil
        }
        return adjustedRects
      }
    }
    return parent.computeVisibleRectsInContainer(adjustedRects, container, context)
  }

  func computeFloatVisibleRectInContainer(
    _ rect: FloatRectWrapper, _ container: RenderLayerModelObjectWrapper?,
    _ context: VisibleRectContext
  ) -> FloatRectWrapper? {
    fatalError("Not reached")
  }

  func isFloatingOrOutOfFlowPositioned() -> Bool { return isFloating() || isOutOfFlowPositioned() }

  func isInFlow() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isInFlow(id()) }
    return !isFloatingOrOutOfFlowPositioned()
  }

  struct BoundingRectBehavior: OptionSet {
    let rawValue: UInt8

    static let RespectClipping = BoundingRectBehavior(rawValue: 1 << 0)
    static let UseVisibleBounds = BoundingRectBehavior(rawValue: 1 << 1)
    static let IgnoreTinyRects = BoundingRectBehavior(rawValue: 1 << 2)
    static let IgnoreEmptyTextSelections = BoundingRectBehavior(rawValue: 1 << 3)
    static let UseSelectionHeight = BoundingRectBehavior(rawValue: 1 << 4)
    static let ComputeIndividualCharacterRects = BoundingRectBehavior(rawValue: 1 << 5)
  }

  enum HighlightState: UInt8 {
    case None  // The object is not selected.
    case Start  // The object either contains the start of a selection run or is the start of a run
    case Inside  // The object is fully encompassed by a selection run
    case End  // The object either contains the end of a selection run or is the end of a run
    case Both  // The object contains an entire run or is the sole selected object in that run
  }

  // The current selection state for an object.  For blocks, the state refers to the state of the leaf
  // descendants (as described above in the HighlightState enum declaration).
  func selectionState() -> HighlightState {
    if !isNativeImpl() {
      return HighlightState(rawValue: wk_interop.RenderObject_selectionState(id()))!
    }
    return m_stateBitfields.selectionState()
  }

  func canBeSelectionLeaf() -> Bool { return false }

  // Whether or not a given block needs to paint selection gaps.
  func shouldPaintSelectionGaps() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_shouldPaintSelectionGaps(id()) }
    return false
  }

  // When performing a global document tear-down, or when going into the back/forward cache, the renderer of the document is cleared.
  func renderTreeBeingDestroyed() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_renderTreeBeingDestroyed(id()) }
    return document().renderTreeBeingDestroyed()
  }

  func destroy() {
    assert(isNativeImpl())
    assert(m_parent == nil)
    assert(m_next == nil)
    assert(m_previous == nil)
    assert(!m_stateBitfields.hasFlag(.BeingDestroyed))

    m_stateBitfields.setFlag(.BeingDestroyed)

    willBeDestroyed()
  }

  // Virtual function helpers for the deprecated Flexible Box Layout (display: -webkit-box).
  func isRenderDeprecatedFlexibleBox() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderDeprecatedFlexibleBox(id()) }
    return m_type == .DeprecatedFlexibleBox
  }

  // Virtual function helper for the new FlexibleBox Layout (display: -webkit-flex).
  func isRenderFlexibleBox() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderFlexibleBox(id()) }
    return m_typeFlags.contains(.IsFlexibleBox)
  }

  func isFlexibleBoxIncludingDeprecated() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isFlexibleBoxIncludingDeprecated(id()) }
    return isRenderFlexibleBox() || isRenderDeprecatedFlexibleBox()
  }

  func isRenderCombineText() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isRenderCombineText(id()) }
    return type() == .CombineText
  }

  func previousOffset(_ current: Int32) -> Int32 {
    assert(isNativeImpl())
    return current - 1
  }

  func previousOffsetForBackwardDeletion(_ current: Int32) -> Int32 {
    assert(isNativeImpl())
    return current - 1
  }

  func imageChanged(cachedImage: CachedImageWrapper?, _ rect: IntRect? = nil) {
    assert(isNativeImpl())
    imageChanged(UnsafeRawPointer(cachedImage?.p), rect)
  }

  func imageChanged(_ image: UnsafeRawPointer?, _ rect: IntRect? = nil) {}

  func nextOffset(_ current: Int32) -> Int32 {
    assert(isNativeImpl())
    return current + 1
  }

  func caretMinOffset() -> Int32 { return 0 }

  func caretMaxOffset() -> Int32 {
    assert(isNativeImpl())
    if isReplacedOrInlineBlock() {
      return node() != nil ? Int32(max(1, node()!.countChildNodes())) : 1
    }
    if isHR() {
      return 1
    }
    return 0
  }

  // Map points and quads through elements, potentially via 3d transforms. You should never need to call these directly; use
  // localToAbsolute/absoluteToLocal methods instead.
  func mapLocalToContainer(
    _ ancestorContainer: RenderLayerModelObjectWrapper?, _ transformState: TransformState,
    _ mode: MapCoordinatesMode, _ wasFixed: inout Bool?
  ) {
    assert(isNativeImpl())
    if CPtrToInt(ancestorContainer?.id()) == CPtrToInt(id()) {
      return
    }

    guard let parent = parent() else { return }

    // FIXME: this should call offsetFromContainer to share code, but I'm not sure it's ever called.
    let centerPoint = LayoutPointWrapper(size: transformState.mappedPoint())
    var mode = mode
    if let parentAsBox = parent as? RenderBoxWrapper {
      if mode.contains(.ApplyContainerFlip) {
        if parentAsBox.style().isFlippedBlocksWritingMode() {
          transformState.move(
            parentAsBox.flipForWritingMode(
              position: LayoutPointWrapper(size: transformState.mappedPoint()))
              - centerPoint)
        }
        mode.remove(.ApplyContainerFlip)
      }
      transformState.move(
        -toLayoutSize(point: LayoutPointWrapper(point: parentAsBox.scrollPosition())))
    }

    parent.mapLocalToContainer(ancestorContainer, transformState, mode, &wasFixed)
  }

  func mapAbsoluteToLocalPoint(_ mode: MapCoordinatesMode, _ transformState: TransformState) {
    assert(isNativeImpl())
    if let parent = parent() {
      parent.mapAbsoluteToLocalPoint(mode, transformState)
      if let box = parent as? RenderBoxWrapper {
        transformState.move(toLayoutSize(point: LayoutPointWrapper(point: box.scrollPosition())))
      }
    }
  }

  // Pushes state onto RenderGeometryMap about how to map coordinates from this renderer to its container, or ancestorToStopAt (whichever is encountered first).
  // Returns the renderer which was mapped to (container or ancestorToStopAt).
  func pushMappingToContainer(
    _ ancestorToStopAt: RenderLayerModelObjectWrapper?, _ geometryMap: RenderGeometryMap
  ) -> RenderObjectWrapper? {
    assert(isNativeImpl())
    assert(CPtrToInt(ancestorToStopAt?.id()) != CPtrToInt(id()))

    let container = parent()
    if container == nil {
      return nil
    }

    // FIXME: this should call offsetFromContainer to share code, but I'm not sure it's ever called.
    var offset = LayoutSizeWrapper()
    if let box = container as? RenderBoxWrapper {
      offset = -toLayoutSize(point: LayoutPointWrapper(point: box.scrollPosition()))
    }

    geometryMap.push(self, offset, accumulatingTransform: false)

    return container
  }

  func shouldUseTransformFromContainer(_ containerObject: RenderObjectWrapper?) -> Bool {
    assert(isNativeImpl())
    if isTransformed() {
      return true
    }
    if containerObject?.style().hasPerspective() ?? false {
      return CPtrToInt(containerObject!.id()) == CPtrToInt(parent()?.id())
    }
    return false
  }

  // FIXME: Now that it's no longer passed a container maybe this should be renamed?
  func getTransformFromContainer(_ offsetInContainer: LayoutSizeWrapper) -> TransformationMatrix {
    assert(isNativeImpl())
    var transform = TransformationMatrix()
    transform.makeIdentity()
    transform.translate(
      tx: offsetInContainer.width().double(), ty: offsetInContainer.height().double())
    var layer: RenderLayerWrapper? = nil
    if hasLayer() {
      layer = (self as! RenderLayerModelObjectWrapper).layer()
      if layer?.transform != nil {
        transform.multiply(mat: layer!.currentTransform())
      }
    }

    if let perspectiveObject = parent(),
      perspectiveObject.hasLayer() && perspectiveObject.style().hasPerspective()
    {
      // Perpsective on the container affects us, so we have to factor it in here.
      assert(perspectiveObject.hasLayer())
      let perspectiveOrigin = (perspectiveObject as! RenderLayerModelObjectWrapper).layer()!
        .perspectiveOrigin()

      let perspectiveMatrix = TransformationMatrix()
      perspectiveMatrix.applyPerspective(Float64(perspectiveObject.style().usedPerspective()))

      transform.translateRight3d(
        tx: Float64(-perspectiveOrigin.x), ty: Float64(-perspectiveOrigin.y), tz: 0)
      transform = perspectiveMatrix * transform
      transform.translateRight3d(
        tx: Float64(perspectiveOrigin.x), ty: Float64(perspectiveOrigin.y), tz: 0)
    }
    return transform
  }

  func pushOntoTransformState(
    _ transformState: TransformState, _ mode: MapCoordinatesMode,
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ container: RenderElementWrapper?,
    _ offsetInContainer: LayoutSizeWrapper, _ containerSkipped: Bool
  ) {
    assert(isNativeImpl())
    let preserve3D = mode.contains(.UseTransforms) && participatesInPreserve3D()
    if mode.contains(.UseTransforms) && shouldUseTransformFromContainer(container) {
      let matrix = getTransformFromContainer(offsetInContainer)
      transformState.applyTransform(matrix, preserve3D ? .AccumulateTransform : .FlattenTransform)
    } else {
      transformState.move(
        offsetInContainer.width(), offsetInContainer.height(),
        preserve3D ? .AccumulateTransform : .FlattenTransform)
    }

    if containerSkipped {
      // There can't be a transform between repaintContainer and container, because transforms create containers, so it should be safe
      // to just subtract the delta between the repaintContainer and container.
      let containerOffset = repaintContainer!.offsetFromAncestorContainer(container!)
      transformState.move(
        -containerOffset.width(), -containerOffset.height(),
        preserve3D ? .AccumulateTransform : .FlattenTransform)
    }
  }

  func pushOntoGeometryMap(
    _ geometryMap: RenderGeometryMap, _ repaintContainer: RenderLayerModelObjectWrapper?,
    _ container: RenderElementWrapper?, _ containerSkipped: Bool
  ) {
    assert(isNativeImpl())
    let isFixedPos = isFixedPositioned()
    var adjustmentForSkippedAncestor = LayoutSizeWrapper()
    if containerSkipped {
      // There can't be a transform between repaintContainer and container, because transforms create containers, so it should be safe
      // to just subtract the delta between the ancestor and container.
      adjustmentForSkippedAncestor = -repaintContainer!.offsetFromAncestorContainer(container!)
    }

    var offsetDependsOnPoint: Bool? = false
    var containerOffset = offsetFromContainer(
      container!, LayoutPointWrapper(), &offsetDependsOnPoint)

    let preserve3D = participatesInPreserve3D()
    if shouldUseTransformFromContainer(container)
      && geometryMap.mapCoordinatesFlags.contains(.UseTransforms)
    {
      let t = getTransformFromContainer(containerOffset)
      t.translateRight(
        tx: adjustmentForSkippedAncestor.width().double(),
        ty: adjustmentForSkippedAncestor.height().double())

      geometryMap.push(
        self, t, accumulatingTransform: preserve3D, isNonUniform: offsetDependsOnPoint!,
        isFixedPosition: isFixedPos, hasTransform: isTransformed())
    } else {
      containerOffset += adjustmentForSkippedAncestor
      geometryMap.push(
        self, containerOffset, accumulatingTransform: preserve3D,
        isNonUniform: offsetDependsOnPoint!, isFixedPosition: isFixedPos,
        hasTransform: isTransformed())
    }
  }

  func participatesInPreserve3D() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_participatesInPreserve3D(id()) }
    return hasLayer()
      && (self as! RenderLayerModelObjectWrapper).layer()!.participatesInPreserve3D()
  }

  func addFocusRingRects(
    rects: inout [LayoutRectWrapper], additionalOffset: LayoutPointWrapper,
    paintContainer: RenderLayerModelObjectWrapper? = nil
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // FIXME: Renderers should not need to be notified about internal reparenting (webkit.org/b/224143).
  func insertedIntoTree() {
    assert(isNativeImpl())
    // FIXME: We should ASSERT(isRooted()) here but generated content makes some out-of-order insertion.
    if !isFloating() && parent()!.isSVGRenderer() && parent()!.childrenInline() {
      parent()!.dirtyLineFromChangedChild()
    }
  }

  func willBeRemovedFromTree() {
    assert(isNativeImpl())
    // FIXME: We should ASSERT(isRooted()) but we have some out-of-order removals which would need to be fixed first.
    // Update cached boundaries in SVG renderers, if a child is removed.
    parent()!.invalidateCachedBoundaries()
  }

  func resetFragmentedFlowStateOnRemoval() {
    assert(isNativeImpl())
    assert(!renderTreeBeingDestroyed())

    if fragmentedFlowState() == .NotInsideFlow {
      return
    }

    if let renderElement = self as? RenderElementWrapper {
      renderElement.removeFromRenderFragmentedFlow()
      return
    }

    // A RenderFragmentedFlow is always considered to be inside itself, so it never has to change its state in response to parent changes.
    if isRenderFragmentedFlow() {
      return
    }

    setFragmentedFlowStateIncludingDescendants(state: .NotInsideFlow)
  }

  func initializeFragmentedFlowStateOnInsertion() {
    assert(isNativeImpl())
    assert(parent() != nil)

    // A RenderFragmentedFlow is always considered to be inside itself, so it never has to change its state in response to parent changes.
    if isRenderFragmentedFlow() {
      return
    }

    let computedState = RenderObjectWrapper.computedFragmentedFlowState(self)
    if fragmentedFlowState() == computedState {
      return
    }

    setFragmentedFlowStateIncludingDescendants(
      state: computedState, skipDescendentFragmentedFlow: .No)
  }

  func objectDebugDescription() -> StringWrapper {
    assert(isNativeImpl())
    let builder = StringBuilderWrapper()

    builder.append(
      literal: "\(renderName()) 0x\(String(UInt(bitPattern: ObjectIdentifier(self)), radix: 16))")
    if node() != nil {
      builder.append(literal: " ")
      builder.append(string: node()!.debugDescription())
    }

    return builder.toString(owner: false)
  }

  func debugDescription() -> StringWrapper {
    assert(isNativeImpl())
    return objectDebugDescription()
  }

  func addPDFURLRect(paintInfo: PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func isSkippedContent() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isSkippedContent(id()) }
    return parent()?.style().hasSkippedContent() ?? false
  }

  func isSkippedContentRootForRenderObject() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isSkippedContentRoot(id()) }
    if isRenderText() {
      return false
    }
    return (self as! RenderElementWrapper).isSkippedContentRootForRenderElement()
  }

  func isSkippedContentForLayout() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderObject_isSkippedContentForLayout(id())
    }
    return isSkippedContent() && !view().frameView().layoutContext().needsSkippedContentLayout()
  }

  func usedPointerEvents() -> PointerEvents {
    assert(isNativeImpl())
    if document().renderingIsSuppressedForViewTransition() && !isDocumentElementRenderer() {
      return .None
    }
    return style().usedPointerEvents()
  }

  //////////////////////////////////////////
  // Helper functions. Dangerous to use!
  func setPreviousSibling(previous: RenderObjectWrapper?) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setPreviousSibling(id(), wkRenderObject(previous))
      return
    }
    m_previous = previous
  }

  func setNextSibling(next: RenderObjectWrapper?) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setNextSibling(id(), wkRenderObject(next))
      return
    }
    m_next = next
  }

  func setParent(parent: RenderElementWrapper?) {
    if !isNativeImpl() {
      if parent == nil {
        wk_interop.RenderObject_setParent(id(), nil)
      } else {
        wk_interop.RenderObject_setParent(id(), parent!.getWk())
      }
      return
    }
    assert(isNativeImpl())
    m_parent = parent
  }
  //////////////////////////////////////////

  func nodeForNonAnonymous() -> NodeWrapper {
    assert(isNativeImpl())
    assert(!isAnonymous())
    return m_node!
  }

  func willBeDestroyed() {
    assert(isNativeImpl())
    assert(m_parent == nil)
    assert(
      renderTreeBeingDestroyed() || !(self is RenderElementWrapper)
        || !view().frameView().hasSlowRepaintObject(self as! RenderElementWrapper))

    document().existingAXObjectCache()?.remove(self)

    if let node = node() {
      // FIXME: Continuations should be anonymous.
      assert(
        node.renderer() == nil || CPtrToInt(node.renderer()!.id()) == CPtrToInt(id())
          || (self is RenderElementWrapper && (self as! RenderElementWrapper).isContinuation()))
      if CPtrToInt(node.renderer()?.id()) == CPtrToInt(id()) {
        node.setRenderer(renderer: nil)
      }
    }

    removeRareData()
  }

  func scheduleLayout(layoutRoot: RenderElementWrapper?) {
    assert(isNativeImpl())
    if let renderView = layoutRoot as? RenderViewWrapper {
      return renderView.protectedFrameView().checkedLayoutContext().scheduleLayout()
    }

    if layoutRoot?.isRooted() ?? false {
      layoutRoot!.view().protectedFrameView().checkedLayoutContext().scheduleSubtreeLayout(
        layoutRoot!)
    }
  }

  func setNeedsPositionedMovementLayoutBit(b: Bool) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.NeedsPositionedMovementLayout, b)
  }

  func setNormalChildNeedsLayoutBit(b: Bool) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setNormalChildNeedsLayoutBit(id(), b)
      return
    }
    m_stateBitfields.setFlag(.NormalChildNeedsLayout, b)
  }

  func setPosChildNeedsLayoutBit(b: Bool) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.PosChildNeedsLayout, b)
  }

  func setNeedsSimplifiedNormalFlowLayoutBit(b: Bool) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setNeedsSimplifiedNormalFlowLayoutBit(id(), b)
      return
    }
    m_stateBitfields.setFlag(.NeedsSimplifiedNormalFlowLayout, b)
  }

  func setOutOfFlowChildNeedsStaticPositionLayoutBit(b: Bool) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.OutOfFlowChildNeedsStaticPositionLayout, b)
  }

  static func computedFragmentedFlowState(_ renderer: RenderObjectWrapper)
    -> FragmentedFlowState
  {
    if renderer.parent() == nil {
      return renderer.fragmentedFlowState()
    }

    if renderer is RenderMultiColumnFlowWrapper {
      // Multicolumn flows do not inherit the flow state.
      return .InsideFlow
    }

    var inheritedFlowState: FragmentedFlowState = .NotInsideFlow
    if renderer is RenderTextWrapper {
      inheritedFlowState = renderer.parent()!.fragmentedFlowState()
    } else if renderer is RenderSVGBlockWrapper || renderer is RenderSVGInlineWrapper
      || renderer is LegacyRenderSVGModelObject
    {
      // containingBlock() skips svg boundary (SVG root is a RenderReplaced).
      if let svgRoot = SVGRenderSupport.findTreeRootObject(start: renderer as! RenderElementWrapper)
      {
        inheritedFlowState = svgRoot.fragmentedFlowState()
      }
    } else if let container = renderer.container() {
      inheritedFlowState = container.fragmentedFlowState()
    } else {
      // Splitting lines or doing continuation, so just keep the current state.
      inheritedFlowState = renderer.fragmentedFlowState()
    }
    return inheritedFlowState
  }

  static let visibleRectContextForRepaint = VisibleRectContext(
    hasPositionFixedDescendant: false, dirtyRectIsFlipped: false,
    [.ApplyContainerClip, .ApplyCompositedContainerScrolls])

  func isSetNeedsLayoutForbidden() -> Bool {
    if !isNativeImpl() { return wk_interop.RenderObject_isSetNeedsLayoutForbidden(id()) }
    #if ASSERT_ENABLED
      return m_setNeedsLayoutForbidden
    #else
      return false
    #endif  // ASSERT_ENABLED
  }

  func setNeedsLayoutIsForbidden(_ flag: Bool) {
    #if ASSERT_ENABLED
      assert(isNativeImpl())
      m_setNeedsLayoutForbidden = flag
    #endif  // ASSERT_ENABLED
  }

  func issueRepaint(
    _ partialRepaintRect: LayoutRectWrapper? = nil, _ clipRepaintToLayer: ClipRepaintToLayer = .No,
    _ forceRepaint: ForceRepaint = .No, _ additionalRepaintOutsets: LayoutBoxExtent? = nil
  ) {
    assert(isNativeImpl())
    var repaintContainer = containerForRepaint()
    if repaintContainer.renderer == nil {
      repaintContainer = RepaintContainerStatus(
        fullRepaintIsScheduled: fullRepaintIsScheduled(self), renderer: view())
    }

    if repaintContainer.fullRepaintIsScheduled && forceRepaint == .No {
      return
    }

    var repaintRect = LayoutRectWrapper()
    if partialRepaintRect != nil {
      repaintRect = computeRectForRepaint(
        rect: partialRepaintRect!, repaintContainer: repaintContainer.renderer)
      if additionalRepaintOutsets != nil {
        repaintRect.expand(box: additionalRepaintOutsets!)
      }
    } else {
      repaintRect = clippedOverflowRectForRepaint(repaintContainer.renderer)
    }

    repaintUsingContainer(repaintContainer.renderer, repaintRect, clipRepaintToLayer == .Yes)
  }

  func hasWBRLineBreakFlag() -> Bool {
    assert(isNativeImpl())
    return m_typeSpecificFlags.lineBreakFlags().contains(.IsWBR)
  }

  func localRectsForRepaint(_ repaintOutlineBounds: RepaintOutlineBounds) -> RepaintRects {
    fatalError("Not reached")
  }

  func setLayerNeedsFullRepaint() {
    assert(isNativeImpl())
    assert(hasLayer())
    (self as! RenderLayerModelObjectWrapper).checkedLayer()!.repaintStatus = .NeedsFullRepaint
  }

  func setLayerNeedsFullRepaintForPositionedMovementLayout() {
    assert(isNativeImpl())
    assert(hasLayer())
    (self as! RenderLayerModelObjectWrapper).checkedLayer()!.repaintStatus =
      .NeedsFullRepaintForPositionedMovementLayout
  }

  private func propagateRepaintToParentWithOutlineAutoIfNeeded(
    _ repaintContainer: RenderLayerModelObjectWrapper, _ repaintRect: LayoutRectWrapper
  ) {
    assert(isNativeImpl())
    if !hasOutlineAutoAncestor() {
      return
    }

    // FIXME: We should really propagate only when the child renderer sticks out.
    var repaintRectNeedsConverting = false
    // Issue repaint on the renderer with outline: auto.
    var renderer: RenderObjectWrapper? = self
    while renderer != nil {
      let originalRenderer = renderer
      if let previousMultiColumnSet = renderer!.previousSibling() as? RenderMultiColumnSetWrapper,
        !renderer!.isLegend()
      {
        let enclosingMultiColumnFlow = previousMultiColumnSet.multiColumnFlowForBlockFlow()!
        let renderMultiColumnPlaceholder = enclosingMultiColumnFlow.findColumnSpannerPlaceholder(
          spanner: renderer as! RenderBoxWrapper)!
        renderer = renderMultiColumnPlaceholder
      }

      let rendererHasOutlineAutoAncestor =
        renderer!.hasOutlineAutoAncestor() || originalRenderer!.hasOutlineAutoAncestor()
      assert(
        rendererHasOutlineAutoAncestor
          || originalRenderer!.outlineStyleForRepaint().outlineStyleIsAuto() == .On
          || (renderer is RenderBoxModelObjectWrapper
            && (renderer as! RenderBoxModelObjectWrapper).isContinuation())
      )
      if CPtrToInt(originalRenderer?.id()) == CPtrToInt(repaintContainer.id())
        && rendererHasOutlineAutoAncestor
      {
        repaintRectNeedsConverting = true
      }
      if rendererHasOutlineAutoAncestor {
        renderer = renderer!.parent()
        continue
      }
      // Issue repaint on the correct repaint container.
      var adjustedRepaintRect = repaintRect
      adjustedRepaintRect.inflate(d: originalRenderer!.outlineStyleForRepaint().outlineSize())
      if !repaintRectNeedsConverting {
        repaintContainer.repaintRectangle(repaintRect: adjustedRepaintRect)
      } else if let rendererWithOutline = originalRenderer as? RenderLayerModelObjectWrapper {
        adjustedRepaintRect = LayoutRectWrapper(
          r: repaintContainer.localToContainerQuad(
            localQuad: FloatQuad(inRect: adjustedRepaintRect.FloatRect()),
            container: rendererWithOutline
          ).boundingBox())
        rendererWithOutline.repaintRectangle(repaintRect: adjustedRepaintRect)
      }
      return
    }
    fatalError("Not reached")
  }

  func setEverHadLayout() {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.EverHadLayout)
  }

  func setHadSkippedLayout(_ b: Bool) {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.WasSkippedDuringLastLayoutDueToContentVisibility, b)
  }

  func hasRareData() -> Bool {
    assert(isNativeImpl())
    return m_stateBitfields.hasFlag(.HasRareData)
  }

  #if ASSERT_ENABLED
    private func checkBlockPositionedObjectsNeedLayout() {
      assert(isNativeImpl())
      assert(!needsLayout())

      (self as? RenderBlockWrapper)?.checkPositionedObjectsNeedLayout()
    }
  #endif

  private struct StateFlag: OptionSet {
    let rawValue: UInt32

    static let IsBlock = StateFlag(rawValue: 1 << 0)
    static let IsReplacedOrInlineBlock = StateFlag(rawValue: 1 << 1)
    static let BeingDestroyed = StateFlag(rawValue: 1 << 2)
    static let NeedsLayout = StateFlag(rawValue: 1 << 3)
    static let NeedsPositionedMovementLayout = StateFlag(rawValue: 1 << 4)
    static let NormalChildNeedsLayout = StateFlag(rawValue: 1 << 5)
    static let PosChildNeedsLayout = StateFlag(rawValue: 1 << 6)
    static let NeedsSimplifiedNormalFlowLayout = StateFlag(rawValue: 1 << 7)
    static let OutOfFlowChildNeedsStaticPositionLayout = StateFlag(rawValue: 1 << 8)
    static let EverHadLayout = StateFlag(rawValue: 1 << 9)
    static let IsExcludedFromNormalLayout = StateFlag(rawValue: 1 << 10)
    static let Floating = StateFlag(rawValue: 1 << 11)
    static let VerticalWritingMode = StateFlag(rawValue: 1 << 12)
    static let PreferredLogicalWidthsDirty = StateFlag(rawValue: 1 << 13)
    static let HasRareData = StateFlag(rawValue: 1 << 14)
    static let HasLayer = StateFlag(rawValue: 1 << 15)
    static let HasNonVisibleOverflow = StateFlag(rawValue: 1 << 16)
    static let HasTransformRelatedProperty = StateFlag(rawValue: 1 << 17)
    static let ChildrenInline = StateFlag(rawValue: 1 << 18)
    static let PaintContainmentApplies = StateFlag(rawValue: 1 << 19)
    static let HasSVGTransform = StateFlag(rawValue: 1 << 20)
    static let WasSkippedDuringLastLayoutDueToContentVisibility = StateFlag(rawValue: 1 << 21)
    static let CapturedInViewTransition = StateFlag(rawValue: 1 << 22)
  }

  private struct StateBitfields {
    enum PositionedState: UInt8 {
      case IsStaticallyPositioned = 0
      case IsRelativelyPositioned = 1
      case IsOutOfFlowPositioned = 2
      case IsStickilyPositioned = 3
    }

    func hasFlag(_ flag: StateFlag) -> Bool { return flags.contains(flag) }

    mutating func setFlag(_ flag: StateFlag, _ value: Bool = true) {
      if value {
        flags.formUnion(flag)
      } else {
        flags.subtract(flag)
      }
    }

    mutating func clearFlag(_ flag: StateFlag) { setFlag(flag, false) }

    func isOutOfFlowPositioned() -> Bool { return m_positionedState == .IsOutOfFlowPositioned }
    func isRelativelyPositioned() -> Bool { return m_positionedState == .IsRelativelyPositioned }
    func isStickilyPositioned() -> Bool { return m_positionedState == .IsStickilyPositioned }
    func isPositioned() -> Bool { return m_positionedState != .IsStaticallyPositioned }

    mutating func setPositionedState(_ positionState: PositionType) {
      // This mask maps .Fixed and .Absolute to IsOutOfFlowPositioned, saving one bit.
      m_positionedState = PositionedState(rawValue: positionState.rawValue & 0x3)!
    }

    mutating func clearPositionedState() {
      m_positionedState = PositionedState(rawValue: PositionType.Static.rawValue)!
    }

    func selectionState() -> HighlightState { return m_selectionState }

    mutating func setSelectionState(_ selectionState: HighlightState) {
      m_selectionState = selectionState
    }

    func fragmentedFlowState() -> FragmentedFlowState { return m_fragmentedFlowState }

    mutating func setFragmentedFlowState(_ fragmentedFlowState: FragmentedFlowState) {
      m_fragmentedFlowState = fragmentedFlowState
    }

    mutating func setBoxDecorationState(_ boxDecorationState: BoxDecorationState) {
      self.boxDecorationState = boxDecorationState
    }

    private var flags: StateFlag = []
    private var m_positionedState: PositionedState = .IsStaticallyPositioned
    private var m_selectionState: HighlightState = .None
    private var m_fragmentedFlowState: FragmentedFlowState = .NotInsideFlow
    var boxDecorationState: BoxDecorationState = .None
  }

  func isNativeImpl() -> Bool { return pInterop == nil }

  // TODO(asuhan): return unsigned integer once interop isn't needed anymore.
  func id() -> UnsafeMutableRawPointer {
    return pInterop ?? UnsafeMutableRawPointer(
      bitPattern: UInt(bitPattern: ObjectIdentifier(self)))!
  }

  private let pInterop: UnsafeMutableRawPointer?

  #if ASSERT_ENABLED
    private var m_setNeedsLayoutForbidden = false
  #endif  // ASSERT_ENABLED

  private var m_stateBitfields = StateBitfields()

  private let m_node: NodeWrapper?

  var m_parent: RenderElementWrapper? = nil
  private var m_previous: RenderObjectWrapper? = nil
  private let m_typeFlags: TypeFlag
  private let m_type: `Type`
  private var m_next: RenderObjectWrapper? = nil  // TODO(asuhan): use weak reference
  private let m_typeSpecificFlags: TypeSpecificFlags

  // FIXME: This should be RenderElementRareData.
  class RenderObjectRareData {
    var hasReflection = false
    var hasOutlineAutoAncestor = false
    var trimmedMargins: MarginTrimType = []

    // From RenderElement
    var referencedSVGResources: ReferencedSVGResources? = nil
    var backdropRenderer = WeakPtr<RenderBlockFlowWrapper>(nil)

    // From RenderBox
    var controlPart: ControlPartWrapper? = nil
  }

  func rareData() -> RenderObjectRareData {
    assert(isNativeImpl())
    assert(hasRareData())
    return RenderObjectWrapper.rareDataMap[ObjectIdentifier(self)]!
  }

  func ensureRareData() -> RenderObjectRareData {
    assert(isNativeImpl())
    m_stateBitfields.setFlag(.HasRareData)
    if let rareData = RenderObjectWrapper.rareDataMap[ObjectIdentifier(self)] {
      return rareData
    }
    let rareData = RenderObjectRareData()
    RenderObjectWrapper.rareDataMap[ObjectIdentifier(self)] = rareData
    return rareData
  }

  private func removeRareData() {
    assert(isNativeImpl())
    if !hasRareData() {
      return
    }
    RenderObjectWrapper.rareDataMap.removeValue(forKey: ObjectIdentifier(self))
    m_stateBitfields.clearFlag(.HasRareData)
  }

  func getWk() -> UnsafeMutableRawPointer { fatalError("Not reached") }

  private var m_layoutBox: BoxWrapper? = nil

  private var m_wasDeleted = false

  typealias RareDataMap = [ObjectIdentifier: RenderObjectRareData]

  private static var rareDataMap = RareDataMap()
}
