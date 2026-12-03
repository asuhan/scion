/*
 * Copyright (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 * Copyright (C) 2003-2024 Apple Inc. All rights reserved.
 * Copyright (C) 2010-2018 Google Inc. All rights reserved.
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

// Modes for some of the line-related functions.
enum LinePositionMode: UInt8 {
  case PositionOnContainingLine
  case PositionOfInteriorLineBoxes
}

enum LineDirectionMode: UInt8 {
  case HorizontalLine
  case VerticalLine
}

enum BackgroundBleedAvoidance {
  case BackgroundBleedNone
  case BackgroundBleedShrinkBackground
  case BackgroundBleedUseTransparencyLayer
  case BackgroundBleedBackgroundOverBorder
}

enum BaseBackgroundColorUsage {
  case BaseBackgroundColorUse
  case BaseBackgroundColorOnly
  case BaseBackgroundColorSkip
}

enum ContentChangeType: UInt8 {
  case ImageChanged
  case MaskImageChanged
  case BackgroundImageChanged
  case CanvasChanged
  case CanvasPixelsChanged
  case VideoChanged
  case FullScreenChanged
  case ModelChanged
}

private typealias FirstLetterRemainingTextMap = WeakHashMap<
  RenderBoxModelObjectWrapper, WeakPtr<RenderTextFragmentWrapper>
>

private let firstLetterRemainingTextMap = FirstLetterRemainingTextMap()

private func accumulateInFlowPositionOffsets(child: RenderObjectWrapper) -> LayoutSizeWrapper {
  if !child.isAnonymousBlock() || !child.isInFlowPositioned() {
    return LayoutSizeWrapper()
  }
  var offset = LayoutSizeWrapper()
  var parent: RenderElementWrapper? = (child as! RenderBlockWrapper).inlineContinuation()
  while parent != nil {
    if let parentRenderInline = parent as? RenderInlineWrapper {
      if parent!.isInFlowPositioned() {
        offset += parentRenderInline.offsetForInFlowPosition()
      }
    } else {
      break
    }
    parent = parent!.parent()
  }
  return offset
}

private func isOutOfFlowPositionedWithImplicitHeight(child: RenderBoxModelObjectWrapper) -> Bool {
  return child.isOutOfFlowPositioned() && !child.style().logicalTop().isAuto()
    && !child.style().logicalBottom().isAuto()
}

private func resolveWidthForRatio(height: LayoutUnit, intrinsicRatio: LayoutSizeWrapper)
  -> LayoutUnit
{
  return height * intrinsicRatio.width() / intrinsicRatio.height()
}

private func resolveHeightForRatio(width: LayoutUnit, intrinsicRatio: LayoutSizeWrapper)
  -> LayoutUnit
{
  return width * intrinsicRatio.height() / intrinsicRatio.width()
}

private func resolveAgainstIntrinsicWidthOrHeightAndRatio(
  size: LayoutSizeWrapper, intrinsicRatio: LayoutSizeWrapper, useWidth: LayoutUnit,
  useHeight: LayoutUnit
) -> LayoutSizeWrapper {
  if intrinsicRatio.isEmpty() {
    if useWidth.bool() {
      return LayoutSizeWrapper(width: useWidth, height: size.height())
    }
    return LayoutSizeWrapper(width: size.width(), height: useHeight)
  }

  if useWidth.bool() {
    return LayoutSizeWrapper(
      width: useWidth,
      height: resolveHeightForRatio(width: useWidth, intrinsicRatio: intrinsicRatio))
  }
  return LayoutSizeWrapper(
    width: resolveWidthForRatio(height: useHeight, intrinsicRatio: intrinsicRatio),
    height: useHeight)
}

private func resolveAgainstIntrinsicRatio(
  size: LayoutSizeWrapper, intrinsicRatio: LayoutSizeWrapper
) -> LayoutSizeWrapper {
  // Two possible solutions: (size.width(), solutionHeight) or (solutionWidth, size.height())
  // "... must be assumed to be the largest dimensions..." = easiest answer: the rect with the largest surface area.

  let solutionWidth = resolveWidthForRatio(height: size.height(), intrinsicRatio: intrinsicRatio)
  let solutionHeight = resolveHeightForRatio(width: size.width(), intrinsicRatio: intrinsicRatio)
  if solutionWidth <= size.width() {
    if solutionHeight <= size.height() {
      // If both solutions fit, choose the one covering the larger area.
      let areaOne = solutionWidth * size.height()
      let areaTwo = size.width() * solutionHeight
      if areaOne < areaTwo {
        return LayoutSizeWrapper(width: size.width(), height: solutionHeight)
      }
      return LayoutSizeWrapper(width: solutionWidth, height: size.height())
    }

    // Only the first solution fits.
    return LayoutSizeWrapper(width: solutionWidth, height: size.height())
  }

  // Only the second solution fits, assert that.
  assert(solutionHeight <= size.height())
  return LayoutSizeWrapper(width: size.width(), height: solutionHeight)
}

class RenderBoxModelObjectWrapper: RenderLayerModelObjectWrapper {
  override init(
    _ type: RenderObjectWrapper.`Type`, _ element: ElementWrapper, _ style: RenderStyleWrapper,
    _ baseTypeFlags: RenderObjectWrapper.TypeFlag,
    _ typeSpecificFlags: RenderObjectWrapper.TypeSpecificFlags
  ) {
    super.init(type, element, style, baseTypeFlags.union(.IsBoxModelObject), typeSpecificFlags)
    assert(isRenderBoxModelObject())
  }

  override init(
    _ type: RenderObjectWrapper.`Type`, _ document: Document, _ style: RenderStyleWrapper,
    _ baseTypeFlags: RenderObjectWrapper.TypeFlag,
    _ typeSpecificFlags: RenderObjectWrapper.TypeSpecificFlags
  ) {
    super.init(type, document, style, baseTypeFlags.union(.IsBoxModelObject), typeSpecificFlags)
    assert(isRenderBoxModelObject())
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  func relativePositionOffset() -> LayoutSizeWrapper {
    assert(isNativeImpl())
    // This function has been optimized to avoid calls to containingBlock() in the common case
    // where all values are either auto or fixed.
    let containingBlock = containingBlock()

    let style = style()
    let left = style.left()
    let right = style.right()
    let top = style.top()
    let bottom = style.bottom()

    var offset = accumulateInFlowPositionOffsets(child: self)
    if top.isFixed() && bottom.isAuto() && left.isFixed() && right.isAuto()
      && containingBlock!.style().isLeftToRightDirection()
    {
      offset.expand(width: left.value(), height: top.value())
      return offset
    }

    let zero = LayoutUnit(value: UInt64(0))
    // Objects that shrink to avoid floats normally use available line width when computing containing block width.  However
    // in the case of relative positioning using percentages, we can't do this.  The offset should always be resolved using the
    // available width of the containing block.  Therefore we don't use containingBlockLogicalWidthForContent() here, but instead explicitly
    // call availableWidth on our containing block.
    // However for grid items the containing block is the grid area, so offsets should be resolved against that:
    // https://drafts.csswg.org/css-grid/#grid-item-sizing
    if !left.isAuto() || !right.isAuto() {
      if !left.isAuto() {
        if !right.isAuto() && !containingBlock!.style().isLeftToRightDirection() {
          offset.setWidth(
            width: -valueForLength(
              length: right,
              maximumValue: !right.isFixed()
                ? availableWidth(containingBlock: containingBlock) : zero))
        } else {
          offset.expand(
            width: valueForLength(
              length: left,
              maximumValue: !left.isFixed()
                ? availableWidth(containingBlock: containingBlock) : zero),
            height: zero
          )
        }
      } else if !right.isAuto() {
        offset.expand(
          width: -valueForLength(
            length: right,
            maximumValue: !right.isFixed() ? availableWidth(containingBlock: containingBlock) : zero
          ),
          height: zero
        )
      }
    }

    // If the containing block of a relatively positioned element does not
    // specify a height, a percentage top or bottom offset should be resolved as
    // auto. An exception to this is if the containing block has the WinIE quirk
    // where <html> and <body> assume the size of the viewport. In this case,
    // calculate the percent offset based on this height.
    // See <https://bugs.webkit.org/show_bug.cgi?id=26396>.
    // Another exception is a grid item, as the containing block is the grid area:
    // https://drafts.csswg.org/css-grid/#grid-item-sizing
    if top.isAuto() && bottom.isAuto() {
      return offset
    }

    let overridingContainingBlockContentHeight = overridingContainingBlockContentHeight(
      containingBlock: containingBlock)
    let containingBlockHasDefiniteHeight =
      !containingBlock!.hasAutoHeightOrContainingBlockWithAutoHeight()
      || containingBlock!.stretchesToViewport() || overridingContainingBlockContentHeight != nil
    if !top.isAuto() && (!top.isPercentOrCalculated() || containingBlockHasDefiniteHeight) {
      // FIXME: The computation of the available height is repeated later for "bottom".
      // We could refactor this and move it to some common code for both ifs, however moving it outside of the ifs
      // is not possible as it'd cause performance regressions.
      offset.expand(
        width: zero,
        height: valueForLength(
          length: top,
          maximumValue: !top.isFixed()
            ? RenderBoxModelObjectWrapper.containingBlockContentHeight(
              containingBlock: containingBlock,
              overridingContainingBlockContentHeight: overridingContainingBlockContentHeight) : zero
        ))
    } else if !bottom.isAuto()
      && (!bottom.isPercentOrCalculated() || containingBlockHasDefiniteHeight)
    {
      // FIXME: Check comment above for "top", it applies here too.
      offset.expand(
        width: zero,
        height: -valueForLength(
          length: bottom,
          maximumValue: !bottom.isFixed()
            ? RenderBoxModelObjectWrapper.containingBlockContentHeight(
              containingBlock: containingBlock,
              overridingContainingBlockContentHeight: overridingContainingBlockContentHeight) : zero
        ))
    }
    return offset
  }

  private func availableWidth(containingBlock: RenderBlockWrapper?) -> LayoutUnit {
    assert(isNativeImpl())
    if let renderBox = self as? RenderBoxWrapper,
      let overridingContainingBlockContentWidth = renderBox.overridingContainingBlockContentWidth(
        writingMode: containingBlock!.style().writingMode())
    {
      return overridingContainingBlockContentWidth ?? LayoutUnit(value: UInt64(0))
    }
    return containingBlock!.availableWidth()
  }

  private func overridingContainingBlockContentHeight(containingBlock: RenderBlockWrapper?)
    -> LayoutUnit?
  {
    assert(isNativeImpl())
    if let renderBox = self as? RenderBoxWrapper,
      let overridingContainingBlockContentHeight = renderBox.overridingContainingBlockContentHeight(
        writingMode: containingBlock!.style().writingMode())
    {
      return overridingContainingBlockContentHeight
    }
    return nil
  }

  private static func containingBlockContentHeight(
    containingBlock: RenderBlockWrapper?, overridingContainingBlockContentHeight: LayoutUnit?
  ) -> LayoutUnit {
    return overridingContainingBlockContentHeight ?? containingBlock!.availableHeight()
  }

  func constrainingRectForStickyPosition() -> FloatRectWrapper {
    assert(isNativeImpl())
    if let enclosingClippingLayer =
      hasLayer() ? layer()!.enclosingOverflowClipLayer(includeSelf: .ExcludeSelf) : nil
    {
      let enclosingClippingBox = enclosingClippingLayer.renderer() as! RenderBoxWrapper
      var clipRect = enclosingClippingBox.overflowClipRect(
        location: LayoutPointWrapper(), fragment: nil)  // FIXME: make this work in regions.
      clipRect.contract(
        size: LayoutSizeWrapper(
          width: enclosingClippingBox.paddingLeft() + enclosingClippingBox.paddingRight(),
          height: enclosingClippingBox.paddingTop() + enclosingClippingBox.paddingBottom()
        ))

      var constrainingRect = enclosingClippingBox.localToContainerQuad(
        localQuad: FloatQuad(inRect: clipRect.FloatRect()), container: view()
      ).boundingBox()

      let scrollableArea = enclosingClippingLayer.scrollableArea()
      let scrollOffset =
        scrollableArea != nil
        ? FloatPoint() + FloatPoint(p: scrollableArea!.scrollOffset()) : FloatPoint()

      let scrollbarOffset =
        Float32(
          (enclosingClippingBox.hasLayer()
            && enclosingClippingBox.shouldPlaceVerticalScrollbarOnLeftForLayerModelObject()
            && scrollableArea != nil)
            ? scrollableArea!.verticalScrollbarWidth(
              relevancy: .IgnoreOverlayScrollbarSize,
              isHorizontalWritingMode: isHorizontalWritingMode()) : 0)

      constrainingRect.setLocation(
        location: FloatPoint(x: scrollOffset.x + scrollbarOffset, y: scrollOffset.y))
      return constrainingRect
    }

    return view().frameView().rectForFixedPositionLayout().FloatRect()
  }

  func enclosingClippingBoxForStickyPosition() -> (RenderBoxWrapper, RenderLayerWrapper?) {
    assert(isNativeImpl())
    assert(isStickilyPositioned())
    let clipLayer =
      hasLayer() ? layer()!.enclosingOverflowClipLayer(includeSelf: .ExcludeSelf) : nil
    let box = clipLayer != nil ? (clipLayer!.renderer() as! RenderBoxWrapper) : view()
    return (box, clipLayer)
  }

  func computeStickyPositionConstraints(constrainingRect: FloatRectWrapper)
    -> StickyPositionViewportConstraints
  {
    assert(isNativeImpl())
    let constraints = StickyPositionViewportConstraints()
    constraints.setConstrainingRectAtLastLayout(rect: constrainingRect)

    // Do not use anonymous containing blocks to determine sticky constraints. We want the size
    // of the first true containing block, because that is what imposes the limitation on the
    // movement of stickily positioned items.
    var containingBlock = containingBlock()
    while containingBlock != nil && containingBlock!.isAnonymousBlock() {
      containingBlock = containingBlock!.containingBlock()
    }
    assert(containingBlock != nil)

    let (enclosingClippingBox, enclosingClippingLayer) = enclosingClippingBoxForStickyPosition()

    var containerContentRect = LayoutRectWrapper()
    if enclosingClippingLayer == nil
      || (CPtrToInt(containingBlock?.id()) != CPtrToInt(enclosingClippingBox.id()))
    {
      // In this case either the scrolling element is the view or there is another containing block in
      // the hierarchy between this stickily positioned item and its scrolling ancestor. In both cases,
      // we use the content box rectangle of the containing block, which is what should constrain the
      // movement.
      containerContentRect = containingBlock!.computedCSSContentBoxRect()
    } else {
      containerContentRect = containingBlock!.layoutOverflowRect()
      containerContentRect.contract(
        box: LayoutBoxExtent(
          top: containingBlock!.computedCSSPaddingTop(),
          right: containingBlock!.computedCSSPaddingRight(),
          bottom: containingBlock!.computedCSSPaddingBottom(),
          left: containingBlock!.computedCSSPaddingLeft()
        ))
    }

    let maxWidth = containingBlock!.availableLogicalWidth()

    // Sticky positioned element ignore any override logical width on the containing block (as they don't call
    // containingBlockLogicalWidthForContent). It's unclear whether this is totally fine.
    let minMargin = LayoutBoxExtent(
      top: minimumValueForLength(length: style().marginTop(), maximumValue: maxWidth),
      right: minimumValueForLength(length: style().marginRight(), maximumValue: maxWidth),
      bottom: minimumValueForLength(length: style().marginBottom(), maximumValue: maxWidth),
      left: minimumValueForLength(length: style().marginLeft(), maximumValue: maxWidth))

    // Compute the container-relative area within which the sticky element is allowed to move.
    containerContentRect.contract(box: minMargin)

    // Finally compute container rect relative to the scrolling ancestor. We pass an empty
    // mode here, because sticky positioning should ignore transforms.
    var containerRectRelativeToScrollingAncestor = containingBlock!.localToContainerQuad(
      localQuad: FloatQuad(inRect: containerContentRect.FloatRect()),
      container: enclosingClippingBox,
      mode: [] /* ignore transforms */
    ).boundingBox()
    if enclosingClippingLayer != nil {
      var containerLocationRelativeToScrollingAncestor =
        containerRectRelativeToScrollingAncestor.location()
        - FloatSize(
          width: (enclosingClippingBox.borderLeft() + enclosingClippingBox.paddingLeft()).float(),
          height: (enclosingClippingBox.borderTop() + enclosingClippingBox.paddingTop()).float())
      if CPtrToInt(enclosingClippingBox.id()) != CPtrToInt(containingBlock!.id()),
        let scrollableArea = enclosingClippingLayer!.scrollableArea()
      {
        containerLocationRelativeToScrollingAncestor += FloatPoint(p: scrollableArea.scrollOffset())
      }
      containerRectRelativeToScrollingAncestor.setLocation(
        location: containerLocationRelativeToScrollingAncestor)
    }
    constraints.setContainingBlockRect(rect: containerRectRelativeToScrollingAncestor)

    // Now compute the sticky box rect, also relative to the scrolling ancestor.
    var stickyBoxRect = frameRectForStickyPositioning()

    // Ideally, it would be possible to call this->localToContainerQuad to determine the frame
    // rectangle in the coordinate system of the scrolling ancestor, but localToContainerQuad
    // itself depends on sticky positioning! Instead, start from the parent but first adjusting
    // the rectangle for the writing mode of this stickily-positioned element. We also pass an
    // empty mode here because sticky positioning should ignore transforms.
    //
    // FIXME: It would also be nice to not have to call localToContainerQuad again since we
    // have already done a similar call to move from the containing block to the scrolling
    // ancestor above, but localToContainerQuad takes care of a lot of complex situations
    // involving inlines, tables, and transformations.
    if let parentBox = parent() as? RenderBoxWrapper {
      parentBox.flipForWritingMode(rect: &stickyBoxRect)
    }
    var stickyBoxRelativeToScrollingAncestor = parent()!.localToContainerQuad(
      localQuad: FloatQuad(inRect: stickyBoxRect.FloatRect()), container: enclosingClippingBox,
      mode: [] /* ignore transforms */
    ).boundingBox()

    if enclosingClippingLayer != nil {
      stickyBoxRelativeToScrollingAncestor.move(
        delta: -FloatSize(
          width: (enclosingClippingBox.borderLeft() + enclosingClippingBox.paddingLeft()).float(),
          height: (enclosingClippingBox.borderTop() + enclosingClippingBox.paddingTop()).float()))

      if CPtrToInt(enclosingClippingBox.id()) != CPtrToInt(parent()?.id()),
        let scrollableArea = enclosingClippingLayer!.scrollableArea()
      {
        stickyBoxRelativeToScrollingAncestor.moveBy(
          delta: FloatPoint(p: scrollableArea.scrollOffset()))
      }
    }
    constraints.setStickyBoxRect(rect: stickyBoxRelativeToScrollingAncestor)

    if !style().left().isAuto() {
      constraints.setLeftOffset(
        offset: valueForLength(length: style().left(), maximumValue: constrainingRect.width())
          .float())
      constraints.addAnchorEdge(edgeFlag: .AnchorEdgeLeft)
    }

    if !style().right().isAuto() {
      constraints.setRightOffset(
        offset: valueForLength(length: style().right(), maximumValue: constrainingRect.width())
          .float())
      constraints.addAnchorEdge(edgeFlag: .AnchorEdgeRight)
    }

    if !style().top().isAuto() {
      constraints.setTopOffset(
        offset: valueForLength(length: style().top(), maximumValue: constrainingRect.height())
          .float())
      constraints.addAnchorEdge(edgeFlag: .AnchorEdgeTop)
    }

    if !style().bottom().isAuto() {
      constraints.setBottomOffset(
        offset: valueForLength(length: style().bottom(), maximumValue: constrainingRect.height())
          .float())
      constraints.addAnchorEdge(edgeFlag: .AnchorEdgeBottom)
    }

    return constraints
  }

  func stickyPositionOffset() -> LayoutSizeWrapper {
    assert(isNativeImpl())
    let constrainingRect = constrainingRectForStickyPosition()
    let constraints = computeStickyPositionConstraints(constrainingRect: constrainingRect)

    // The sticky offset is physical, so we can just return the delta computed in absolute coords (though it may be wrong with transforms).
    return LayoutSizeWrapper(
      size: constraints.computeStickyOffset(constrainingRect: constrainingRect))
  }

  func hasAcceleratedCompositing() -> Bool {
    assert(isNativeImpl())
    return view().compositor().hasAcceleratedCompositing()
  }

  func offsetForInFlowPosition() -> LayoutSizeWrapper {
    assert(isNativeImpl())
    if isRelativelyPositioned() {
      return relativePositionOffset()
    }

    if isStickilyPositioned() {
      return stickyPositionOffset()
    }

    return LayoutSizeWrapper()
  }

  // IE extensions. Used to calculate offsetWidth/Height.  Overridden by inlines (RenderFlow)
  // to return the remaining width on a given line (and the height of a single line).
  func offsetLeft() -> LayoutUnit {
    assert(isNativeImpl())
    // Note that RenderInline and RenderBox override this to pass a different
    // startPoint to adjustedPositionRelativeToOffsetParent.
    return adjustedPositionRelativeToOffsetParent(LayoutPointWrapper()).x
  }

  func offsetTop() -> LayoutUnit {
    assert(isNativeImpl())
    // Note that RenderInline and RenderBox override this to pass a different
    // startPoint to adjustedPositionRelativeToOffsetParent.
    return adjustedPositionRelativeToOffsetParent(LayoutPointWrapper()).y
  }

  func offsetWidth() -> LayoutUnit { fatalError("Not reached") }
  func offsetHeight() -> LayoutUnit { fatalError("Not reached") }

  override func updateFromStyle() {
    assert(isNativeImpl())
    super.updateFromStyle()

    // Set the appropriate bits for a box model object.  Since all bits are cleared in styleWillChange,
    // we only check for bits that could possibly be set to true.
    let styleToUse = style()
    setHasVisibleBoxDecorations(hasVisibleBoxDecorationStyle())
    setInline(styleToUse.isDisplayInlineType())
    setPositionState(styleToUse.position())
    setHorizontalWritingMode(styleToUse.isHorizontalWritingMode())
    if styleToUse.isFlippedBlocksWritingMode() {
      view().frameView().setHasFlippedBlockRenderers(true)
    }
    setPaintContainmentApplies(shouldApplyPaintContainment())
  }

  override func requiresLayer() -> Bool {
    assert(isNativeImpl())
    return isDocumentElementRenderer() || isPositioned() || createsGroup()
      || hasTransformRelatedProperty() || hasHiddenBackface() || hasReflection()
      || requiresRenderingConsolidationForViewTransition() || isRenderViewTransitionCapture()
  }

  // This will work on inlines to return the bounding box of all of the lines' border boxes.
  func borderBoundingBox() -> LayoutRectWrapper {
    assert(isNativeImpl())
    fatalError("Not reached")
  }

  // These return the CSS computed padding values.
  func computedCSSPaddingTop() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingTop())
  }

  func computedCSSPaddingBottom() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingBottom())
  }

  func computedCSSPaddingLeft() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingLeft())
  }

  func computedCSSPaddingRight() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingRight())
  }

  func computedCSSPaddingBefore() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingBefore())
  }

  func computedCSSPaddingAfter() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingAfter())
  }

  private func computedCSSPaddingEnd() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingEnd())
  }

  func computedCSSPaddingStart() -> LayoutUnit {
    assert(isNativeImpl())
    return resolveLengthPercentageUsingContainerLogicalWidth(style().paddingStart())
  }

  // These functions are used during layout. Table cells and the MathML
  // code override them to include some extra intrinsic padding.
  func padding() -> RectEdges<LayoutUnit> {
    assert(isNativeImpl())
    return RectEdges<LayoutUnit>(
      top: computedCSSPaddingTop(),
      right: computedCSSPaddingRight(),
      bottom: computedCSSPaddingBottom(),
      left: computedCSSPaddingLeft()
    )
  }

  func paddingTop() -> LayoutUnit {
    assert(isNativeImpl())
    return computedCSSPaddingTop()
  }

  func paddingBottom() -> LayoutUnit {
    assert(isNativeImpl())
    return computedCSSPaddingBottom()
  }

  func paddingLeft() -> LayoutUnit {
    assert(isNativeImpl())
    return computedCSSPaddingLeft()
  }

  func paddingRight() -> LayoutUnit {
    assert(isNativeImpl())
    return computedCSSPaddingRight()
  }

  func paddingBefore() -> LayoutUnit {
    assert(isNativeImpl())
    return boxPaddingBefore()
  }

  func boxPaddingBefore() -> LayoutUnit {
    assert(isNativeImpl())
    return computedCSSPaddingBefore()
  }

  func paddingAfter() -> LayoutUnit {
    assert(isNativeImpl())
    return boxPaddingAfter()
  }

  func boxPaddingAfter() -> LayoutUnit {
    assert(isNativeImpl())
    return computedCSSPaddingAfter()
  }

  func paddingStart() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(value: wk_interop.RenderBoxModelObject_paddingStart(id()))
    }
    return computedCSSPaddingStart()
  }

  func paddingEnd() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(value: wk_interop.RenderBoxModelObject_paddingEnd(id()))
    }
    return computedCSSPaddingEnd()
  }

  func borderWidths() -> RectEdges<LayoutUnit> {
    assert(isNativeImpl())
    return RectEdges<LayoutUnit>(
      top: LayoutUnit(value: style().borderTopWidth()),
      right: LayoutUnit(value: style().borderRightWidth()),
      bottom: LayoutUnit(value: style().borderBottomWidth()),
      left: LayoutUnit(value: style().borderLeftWidth())
    )
  }

  func borderTop() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: style().borderTopWidth())
  }

  func borderBottom() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: style().borderBottomWidth())
  }

  func borderLeft() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: style().borderLeftWidth())
  }

  func borderRight() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: style().borderRightWidth())
  }

  func horizontalBorderExtent() -> LayoutUnit {
    assert(isNativeImpl())
    return borderLeft() + borderRight()
  }

  func verticalBorderExtent() -> LayoutUnit {
    assert(isNativeImpl())
    return borderTop() + borderBottom()
  }

  func borderBefore() -> LayoutUnit {
    assert(isNativeImpl())
    return boxBorderBefore()
  }

  func boxBorderBefore() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: style().borderBeforeWidth())
  }

  func borderAfter() -> LayoutUnit {
    assert(isNativeImpl())
    return boxBorderAfter()
  }

  func boxBorderAfter() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: style().borderAfterWidth())
  }

  func borderStart() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(value: wk_interop.RenderBoxModelObject_borderStart(id()))
    }
    return LayoutUnit(value: style().borderStartWidth())
  }

  func borderEnd() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(value: wk_interop.RenderBoxModelObject_borderEnd(id()))
    }
    return LayoutUnit(value: style().borderEndWidth())
  }

  func borderAndPaddingStart() -> LayoutUnit {
    assert(isNativeImpl())
    return borderStart() + paddingStart()
  }

  func borderAndPaddingEnd() -> LayoutUnit {
    assert(isNativeImpl())
    return borderEnd() + paddingEnd()
  }

  func borderAndPaddingBefore() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(
        value: wk_interop.RenderBoxModelObject_borderAndPaddingBefore(id()))
    }
    return borderBefore() + paddingBefore()
  }

  func borderAndPaddingAfter() -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(
        value: wk_interop.RenderBoxModelObject_borderAndPaddingAfter(id()))
    }
    return borderAfter() + paddingAfter()
  }

  func marginAndBorderAndPaddingStart() -> LayoutUnit {
    assert(isNativeImpl())
    return marginStart() + borderStart() + paddingStart()
  }

  func marginAndBorderAndPaddingEnd() -> LayoutUnit {
    assert(isNativeImpl())
    return marginEnd() + borderEnd() + paddingEnd()
  }

  func marginAndBorderAndPaddingBefore() -> LayoutUnit {
    assert(isNativeImpl())
    return marginBefore() + borderBefore() + paddingBefore()
  }

  func marginAndBorderAndPaddingAfter() -> LayoutUnit {
    assert(isNativeImpl())
    return marginAfter() + borderAfter() + paddingAfter()
  }

  func verticalBorderAndPaddingExtent() -> LayoutUnit {
    assert(isNativeImpl())
    return borderTop() + borderBottom() + paddingTop() + paddingBottom()
  }

  func horizontalBorderAndPaddingExtent() -> LayoutUnit {
    assert(isNativeImpl())
    return borderLeft() + borderRight() + paddingLeft() + paddingRight()
  }

  func borderAndPaddingLogicalHeight() -> LayoutUnit {
    assert(isNativeImpl())
    return borderAndPaddingBefore() + borderAndPaddingAfter()
  }

  func borderAndPaddingLogicalWidth() -> LayoutUnit {
    assert(isNativeImpl())
    return borderStart() + borderEnd() + paddingStart() + paddingEnd()
  }

  func borderAndPaddingLogicalLeft() -> LayoutUnit {
    assert(isNativeImpl())
    return style().isHorizontalWritingMode()
      ? borderLeft() + paddingLeft() : borderTop() + paddingTop()
  }

  func borderAndPaddingLogicalRight() -> LayoutUnit {
    assert(isNativeImpl())
    return style().isHorizontalWritingMode()
      ? borderRight() + paddingRight() : borderBottom() + paddingBottom()
  }

  func borderLogicalLeft() -> LayoutUnit {
    assert(isNativeImpl())
    return style().isHorizontalWritingMode() ? borderLeft() : borderTop()
  }

  func borderLogicalRight() -> LayoutUnit {
    assert(isNativeImpl())
    return style().isHorizontalWritingMode() ? borderRight() : borderBottom()
  }

  func marginTop() -> LayoutUnit { fatalError("Not reached") }

  func marginBottom() -> LayoutUnit { fatalError("Not reached") }

  func marginLeft() -> LayoutUnit { fatalError("Not reached") }

  func marginRight() -> LayoutUnit { fatalError("Not reached") }

  func marginBefore(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit {
    fatalError("Not reached")
  }

  func marginAfter(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit {
    fatalError("Not reached")
  }

  func marginStart(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit {
    fatalError("Not reached")
  }

  func marginEnd(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit { fatalError("Not reached") }

  func verticalMarginExtent() -> LayoutUnit {
    assert(isNativeImpl())
    return marginTop() + marginBottom()
  }

  func horizontalMarginExtent() -> LayoutUnit {
    assert(isNativeImpl())
    return marginLeft() + marginRight()
  }

  func marginLogicalHeight() -> LayoutUnit {
    assert(isNativeImpl())
    return marginBefore() + marginAfter()
  }

  func marginLogicalWidth() -> LayoutUnit {
    assert(isNativeImpl())
    return marginStart() + marginEnd()
  }

  func borderShapeForContentClipping(
    borderBoxRect: LayoutRectWrapper, includeLeftEdge: Bool = true, includeRightEdge: Bool = true
  ) -> BorderShape {
    assert(isNativeImpl())
    let borderWidths = borderWidths()
    let padding = padding()

    let contentBoxInsets: RectEdges<LayoutUnit> = RectEdges(
      top: borderWidths.top + padding.top,
      right: borderWidths.right + padding.right,
      bottom: borderWidths.bottom + padding.bottom,
      left: borderWidths.left + padding.left
    )

    return BorderShape.shapeForBorderRect(
      style: style(), borderRect: borderBoxRect, overrideBorderWidths: contentBoxInsets,
      includeLogicalLeftEdge: includeLeftEdge, includeLogicalRightEdge: includeRightEdge)
  }

  func containingBlockLogicalWidthForContent() -> LayoutUnit {
    assert(isNativeImpl())
    return containingBlock()?.availableLogicalWidth() ?? LayoutUnit()
  }

  // Overridden by subclasses to determine line height and baseline position.
  func lineHeight(
    firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode = .PositionOnContainingLine
  )
    -> LayoutUnit
  { fatalError("Not reached") }

  func baselinePosition(
    baselineType: FontBaseline, firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode = .PositionOnContainingLine
  ) -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(
        value: wk_interop.RenderBoxModelObject_baselinePosition(
          id(), baselineType.rawValue, firstLine, direction.rawValue, linePositionMode.rawValue))
    }
    fatalError("Not reached")
  }

  override func mapAbsoluteToLocalPoint(
    _ mode: MapCoordinatesMode, _ transformState: TransformState
  ) {
    assert(isNativeImpl())
    guard let container = container() else { return }

    container.mapAbsoluteToLocalPoint(mode, transformState)

    var unused: Bool? = nil
    let containerOffset = offsetFromContainer(container, LayoutPointWrapper(), &unused)

    pushOntoTransformState(transformState, mode, nil, container, containerOffset, false)
  }

  func canHaveBoxInfoInFragment() -> Bool {
    assert(isNativeImpl())
    return !isFloating() && !isReplacedOrInlineBlock() && !isInline() && !isRenderTableCell()
      && isRenderBlock() && !isRenderSVGBlock()
  }

  override func setSelectionState(_ state: HighlightState) {
    if !isNativeImpl() {
      wk_interop.RenderObject_setSelectionState(id(), state.rawValue)
      return
    }
    if state == .Inside && selectionState() != .None {
      return
    }

    if (state == .Start && selectionState() == .End)
      || (state == .End && selectionState() == .Start)
    {
      super.setSelectionState(.Both)
    } else {
      super.setSelectionState(state)
    }

    // FIXME: We should consider whether it is OK propagating to ancestor RenderInlines.
    // This is a workaround for http://webkit.org/b/32123
    // The containing block can be null in case of an orphaned tree.
    if let containingBlock = containingBlock(), !containingBlock.isRenderView() {
      containingBlock.setSelectionState(state)
    }
  }

  func contentChanged(_ changeType: ContentChangeType) {
    assert(isNativeImpl())
    if !hasLayer() {
      return
    }

    layer()!.contentChanged(changeType)
  }

  func absoluteQuadsIgnoringContinuation(
    _ logicalRect: FloatRectWrapper, _ quads: inout [FloatQuad], _ wasFixed: inout Bool?
  ) {
    fatalError("Not reached")
  }

  func collectAbsoluteQuadsForContinuation(_ quads: inout [FloatQuad], _ wasFixed: inout Bool?) {
    assert(isNativeImpl())
    assert(continuation() != nil)
    var nextInContinuation = continuation()
    while let next = nextInContinuation {
      defer { nextInContinuation = next.continuation() }
      if let blockBox = next as? RenderBlockWrapper {
        // For blocks inside inlines, we include margins so that we run right up to the inline boxes
        // above and below us (thus getting merged with them to form a single irregular shape).
        let logicalRect = FloatRectWrapper(
          x: 0, y: -blockBox.collapsedMarginBefore().toFloat(), width: blockBox.width().toFloat(),
          height: (blockBox.height() + blockBox.collapsedMarginBefore()
            + blockBox.collapsedMarginAfter()).toFloat())
        next.absoluteQuadsIgnoringContinuation(logicalRect, &quads, &wasFixed)
        continue
      }
      next.absoluteQuadsIgnoringContinuation(FloatRectWrapper(), &quads, &wasFixed)
    }
  }

  func continuation() -> RenderBoxModelObjectWrapper? {
    // TODO(asuhan): assert(isNativeImpl())
    if !hasContinuationChainNode() {
      return nil
    }

    let continuationChainNode = RenderBoxModelObjectWrapper.continuationChainNodeMap[id()]!
    guard let next = continuationChainNode.next else { return nil }
    return next.renderer
  }

  func inlineContinuation() -> RenderInlineWrapper? {
    // TODO(asuhan): assert(isNativeImpl())
    if !hasContinuationChainNode() {
      return nil
    }

    var next = RenderBoxModelObjectWrapper.continuationChainNodeMap[id()]!.next
    while next != nil {
      if let renderInline = next!.renderer as? RenderInlineWrapper {
        return renderInline
      }
      next = next!.next
    }
    return nil
  }

  static func forRendererAndContinuations(
    _ renderer: RenderBoxModelObjectWrapper,
    _ function: (RenderBoxModelObjectWrapper) -> Void
  ) {
    function(renderer)
    if !renderer.hasContinuationChainNode() {
      return
    }

    var next = RenderBoxModelObjectWrapper.continuationChainNodeMap[renderer.id()]!.next
    while next != nil {
      if let nextRenderer = next!.renderer {
        function(nextRenderer)
      }
      next = next!.next
    }
  }

  func insertIntoContinuationChainAfter(afterRenderer: RenderBoxModelObjectWrapper) {
    // TODO(asuhan): assert(isNativeImpl())
    assert(isContinuation())
    assert(RenderBoxModelObjectWrapper.continuationChainNodeMap[id()] == nil)

    let after = afterRenderer.ensureContinuationChainNode()
    ensureContinuationChainNode().insertAfter(after)
  }

  func removeFromContinuationChain() {
    // TODO(asuhan): assert(isNativeImpl())
    assert(hasContinuationChainNode())
    assert(RenderBoxModelObjectWrapper.continuationChainNodeMap[id()] != nil)
    setHasContinuationChainNode(false)
    RenderBoxModelObjectWrapper.continuationChainNodeMap[id()]!.unlink()
    RenderBoxModelObjectWrapper.continuationChainNodeMap.removeValue(forKey: id())
  }

  func hasRunningAcceleratedAnimations() -> Bool {
    assert(isNativeImpl())
    if let styleable = StyleableWrapper.fromRenderer(self) {
      return styleable.hasRunningAcceleratedAnimations()
    }
    return false
  }

  override func applyTransform(
    transform: inout TransformationMatrix, style: RenderStyleWrapper, boundingBox: FloatRectWrapper,
    options: RenderStyleWrapper.TransformOperationOption
  ) { fatalError("Not reached") }

  override func willBeDestroyed() {
    assert(isNativeImpl())
    if !renderTreeBeingDestroyed() {
      view().imageQualityController().rendererWillBeDestroyed(self)
    }

    super.willBeDestroyed()
  }

  func adjustedPositionRelativeToOffsetParent(_ startPoint: LayoutPointWrapper)
    -> LayoutPointWrapper
  {
    assert(isNativeImpl())
    // If the element is the HTML body element or doesn't have a parent
    // return 0 and stop this algorithm.
    if isBody() || parent() == nil {
      return LayoutPointWrapper()
    }

    var referencePoint = startPoint

    // If the offsetParent of the element is null, or is the HTML body element,
    // return the distance between the canvas origin and the left border edge
    // of the element and stop this algorithm.
    if let offsetParent = self.offsetParent() {
      if let renderBox = offsetParent as? RenderBoxWrapper,
        !offsetParent.isBody() && !(offsetParent is RenderTableWrapper)
      {
        referencePoint.move(dx: -renderBox.borderLeft(), dy: -renderBox.borderTop())
      } else if let renderInline = offsetParent as? RenderInlineWrapper {
        // Inside inline formatting context both inflow and statically positioned out-of-flow boxes are positioned relative to the root block container.
        var topLeft = renderInline.firstInlineBoxTopLeft()
        if isOutOfFlowPositioned() {
          let outOfFlowStyle = style()
          let isHorizontalWritingMode = containingBlock()!.style().isHorizontalWritingMode()
          if !outOfFlowStyle.hasStaticInlinePosition(horizontal: isHorizontalWritingMode) {
            topLeft.setX(x: LayoutUnit())
          }
          if !outOfFlowStyle.hasStaticBlockPosition(horizontal: isHorizontalWritingMode) {
            topLeft.setY(y: LayoutUnit())
          }
        }
        referencePoint.move(dx: -topLeft.x, dy: -topLeft.y)
      }

      if !isOutOfFlowPositioned() || enclosingFragmentedFlow() != nil {
        if isRelativelyPositioned() {
          referencePoint.move(s: relativePositionOffset())
        } else if isStickilyPositioned() {
          referencePoint.move(s: stickyPositionOffset())
        }

        // CSS regions specification says that region flows should return the body element as their offsetParent.
        // Since we will bypass the body’s renderer anyway, just end the loop if we encounter a region flow (named flow thread).
        // See http://dev.w3.org/csswg/css-regions/#cssomview-offset-attributes
        var ancestor = parent()
        while CPtrToInt(ancestor?.id()) != CPtrToInt(offsetParent.id()) {
          // FIXME: What are we supposed to do inside SVG content?

          if let renderMultiColumnFlow = ancestor as? RenderMultiColumnFlowWrapper {
            // We need to apply a translation based off what region we are inside.
            if let fragment = renderMultiColumnFlow.physicalTranslationFromFlowToFragment(
              physicalPoint: &referencePoint)
            {
              referencePoint.moveBy(offset: fragment.topLeftLocation())
            }
          } else if !isOutOfFlowPositioned() {
            if let renderBox = ancestor as? RenderBoxWrapper, !(ancestor is RenderTableRowWrapper) {
              referencePoint.moveBy(offset: renderBox.topLeftLocation())
            }
          }

          ancestor = ancestor!.parent()
        }

        if let renderBox = offsetParent as? RenderBoxWrapper,
          offsetParent.isBody() && !offsetParent.isPositioned()
        {
          referencePoint.moveBy(offset: renderBox.topLeftLocation())
        }
      }
    }

    return referencePoint
  }

  func hasVisibleBoxDecorationStyle() -> Bool {
    assert(isNativeImpl())
    return hasBackground() || style().hasVisibleBorderDecoration() || style().hasUsedAppearance()
      || style().boxShadow() != nil
  }

  func borderObscuresBackgroundEdge(contextScale: FloatSize) -> Bool {
    assert(isNativeImpl())
    let edges = borderEdges(style: style(), deviceScaleFactor: document().deviceScaleFactor())

    for side in allBoxSides {
      let currEdge = edges.at(side: side)
      // FIXME: for vertical text
      let axisScale =
        (side == .Top || side == .Bottom) ? contextScale.height : contextScale.width
      if !currEdge.obscuresBackgroundEdge(scale: axisScale) {
        return false
      }
    }

    return true
  }

  func borderObscuresBackground() -> Bool {
    assert(isNativeImpl())
    if !style().hasBorder() {
      return false
    }

    // Bail if we have any border-image for now. We could look at the image alpha to improve this.
    if style().borderImage().image() != nil {
      return false
    }

    let edges = borderEdges(style: style(), deviceScaleFactor: document().deviceScaleFactor())

    for side in allBoxSides {
      if !edges.at(side: side).obscuresBackground() {
        return false
      }
    }

    return true
  }

  enum UpdatePercentageHeightDescendants {
    case No
    case Yes
  }

  func hasAutoHeightOrContainingBlockWithAutoHeight(
    updatePercentageDescendants: UpdatePercentageHeightDescendants = .Yes
  ) -> Bool {
    assert(isNativeImpl())
    let thisBox = self as? RenderBoxWrapper
    let logicalHeightLength = style().logicalHeight()
    let cb = containingBlockForAutoHeightDetection(logicalHeight: logicalHeightLength)

    if updatePercentageDescendants == .Yes && logicalHeightLength.isPercentOrCalculated()
      && cb != nil && thisBox != nil
    {
      cb!.addPercentHeightDescendant(descendant: thisBox!)
    }

    if thisBox != nil && thisBox!.isFlexItem()
      && (parent() as! RenderFlexibleBoxWrapper)
        .usedFlexItemOverridingLogicalHeightForPercentageResolution(flexItem: thisBox!) != nil
    {
      return false
    }

    if thisBox != nil && thisBox!.isGridItem(),
      let overridingContainingBlockContentLogicalHeight =
        thisBox!.overridingContainingBlockContentLogicalHeight()
    {
      return !overridingContainingBlockContentLogicalHeight!.bool()
    }

    if logicalHeightLength.isAuto() && !isOutOfFlowPositionedWithImplicitHeight(child: self) {
      return true
    }

    // We need the containing block to have a definite block-size in order to resolve the block-size of the descendant,
    // except when in quirks mode. Flexboxes follow strict behavior even in quirks mode, though.
    if cb == nil || (document().inQuirksMode() && !cb!.isFlexibleBoxIncludingDeprecated()) {
      return false
    }
    if thisBox != nil,
      let overridingContainingBlockContentLogicalHeight =
        thisBox!.overridingContainingBlockContentLogicalHeight()
    {
      return !overridingContainingBlockContentLogicalHeight!.bool()
    }
    return !cb!.hasDefiniteLogicalHeight()
  }

  func fixedBackgroundPaintsInLocalCoordinates() -> Bool {
    assert(isNativeImpl())
    if !isDocumentElementRenderer() {
      return false
    }

    if view().frameView().paintBehavior().contains(.FlattenCompositingLayers) {
      return false
    }

    if let rootLayer = view().layer() {
      if !rootLayer.isComposited() {
        return false
      }

      return rootLayer.backing()!.backgroundLayerPaintsFixedRootBackground()
    }

    return false
  }

  func chooseInterpolationQuality(
    context: GraphicsContextWrapper, image: ImageWrapper, layer: UnsafeRawPointer,
    size: LayoutSizeWrapper
  ) -> InterpolationQuality {
    assert(isNativeImpl())
    return view().imageQualityController().chooseInterpolationQuality(
      context, self, image, layer, size)
  }

  func decodingModeForImageDraw(image: ImageWrapper, paintInfo: PaintInfoWrapper) -> DecodingMode {
    assert(isNativeImpl())
    // Some document types force synchronous decoding.
    if document().isImageDocument() {
      return .Synchronous
    }

    // A PaintBehavior may force synchronous decoding.
    if paintInfo.paintBehavior.contains(.Snapshotting) {
      return .Synchronous
    }

    let bitmapImage = image as? BitmapImageWrapper
    if bitmapImage == nil {
      return .Synchronous
    }

    if let imgElement = element() as? HTMLImageElementWrapper {
      // <img decoding="sync"> forces synchronous decoding.
      if imgElement.decodingMode() == .Synchronous {
        return .Synchronous
      }

      // <img decoding="async"> forces asynchronous decoding but make sure this
      // will not cause flickering.
      if imgElement.decodingMode() == .Asynchronous {
        if bitmapImage!.isAsyncDecodingEnabledForTesting() {
          return .Asynchronous
        }

        // Choose a decodingMode such that the image does not flicker.
        return defaultDecodingMode(paintInfo: paintInfo, bitmapImage: bitmapImage!)
      }
    }

    // isAsyncDecodingEnabledForTesting() forces async image decoding regardless of the size.
    if bitmapImage!.isAsyncDecodingEnabledForTesting() {
      return .Asynchronous
    }

    // Animated image case.
    if bitmapImage!.isAnimated() {
      if bitmapImage!.isLargeForDecoding() && settings().animatedImageAsyncDecodingEnabled() {
        return .Asynchronous
      }
      return .Synchronous
    }

    // Large image case.
    if !(bitmapImage!.isLargeForDecoding() && settings().largeImageAsyncDecodingEnabled()) {
      return .Synchronous
    }

    // Choose a decodingMode such that the image does not flicker.
    return defaultDecodingMode(paintInfo: paintInfo, bitmapImage: bitmapImage!)
  }

  private func defaultDecodingMode(paintInfo: PaintInfoWrapper, bitmapImage: BitmapImageWrapper)
    -> DecodingMode
  {
    assert(isNativeImpl())
    if paintInfo.paintBehavior.contains(.ForceSynchronousImageDecode) {
      return .Synchronous
    }

    // First tile paint.
    if paintInfo.paintBehavior.contains(.DefaultAsynchronousImageDecode) {
      // No image has been painted in this element yet and it should not flicker with previous painting.
      let observer = bitmapImage.imageObserver()
      let mayOverlapOtherClients =
        observer != nil && observer!.numberOfClients() > 1
        && bitmapImage.currentFrameDecodingOptions().decodingMode == .Asynchronous
      if element() != nil && !element()!.hasEverPaintedImages() && !mayOverlapOtherClients {
        return .Asynchronous
      }
    }

    // FIXME: Calling isVisibleInViewport() is not cheap. Find a way to make this faster.
    return isVisibleInViewport() ? .Synchronous : .Asynchronous
  }

  func paintMaskForTextFillBox(
    context: GraphicsContextWrapper, paintRect: FloatRectWrapper,
    inlineBox: InlineIterator.InlineBoxIterator, scrolledPaintRect: LayoutRectWrapper
  ) {
    assert(isNativeImpl())
    // Now add the text to the clip. We do this by painting using a special paint phase that signals to
    // the painter it should just modify the clip.
    var maskInfo = PaintInfoWrapper(
      newContext: context, newRect: LayoutRectWrapper(r: paintRect), newPhase: .TextClip,
      newPaintBehavior: .ForceBlackText)
    if inlineBox.bool() {
      let paintOffset =
        scrolledPaintRect.location()
        - toLayoutSize(
          point: LayoutPointWrapper(
            size: inlineBox.get().visualRectIgnoringBlockDirection().location()))

      let box = inlineBox.get().firstLeafBox()
      let end = inlineBox.get().endLeafBox()
      while box != end {
        if !box.get().isText() {
          box.traverseNextOnLine()
          continue
        }
        if let legacyTextBox = box.get().legacyInlineBox() as? LegacyInlineTextBox {
          let textBoxPainter = LegacyTextBoxPainter(
            textBox: legacyTextBox, paintInfo: maskInfo, paintOffset: paintOffset)
          textBoxPainter.paint()
          box.traverseNextOnLine()
          continue
        }
        let textBoxPainter = ModernTextBoxPainterWrapper(
          inlineContent: box.get().modernPath().inlineContent(), box: box.get().modernPath().box(),
          paintInfo: maskInfo, paintOffset: paintOffset)
        textBoxPainter.paint()
        box.traverseNextOnLine()
      }
      return
    }

    let renderBox = self as? RenderBoxWrapper
    let localOffset = renderBox != nil ? renderBox!.locationOffset() : LayoutSizeWrapper()
    paint(paintInfo: &maskInfo, paintOffset: scrolledPaintRect.location() - localOffset)
  }

  // For RenderBlocks and RenderInlines with m_style->pseudoElementType() == PseudoId::FirstLetter, this tracks their remaining text fragments
  func firstLetterRemainingText() -> RenderTextFragmentWrapper? {
    assert(isNativeImpl())
    if !isFirstLetter() {
      return nil
    }
    let remainingText = firstLetterRemainingTextMap.get(self, WeakPtr(nil))
    return remainingText.bool() ? *remainingText : nil
  }

  func setFirstLetterRemainingText(remainingText: RenderTextFragmentWrapper) {
    assert(isNativeImpl())
    assert(isFirstLetter())
    firstLetterRemainingTextMap.set(self, WeakPtr(remainingText))
  }

  enum ScaleByUsedZoom {
    case No
    case Yes
  }

  func calculateImageIntrinsicDimensions(
    image: StyleImage, positioningAreaSize: LayoutSizeWrapper, scaleByUsedZoom: ScaleByUsedZoom
  )
    -> LayoutSizeWrapper
  {
    assert(isNativeImpl())
    // A generated image without a fixed size, will always return the container size as intrinsic size.
    if !image.imageHasNaturalDimensions() {
      return LayoutSizeWrapper(
        width: positioningAreaSize.width(), height: positioningAreaSize.height())
    }

    var intrinsicWidth = LengthWrapper()
    var intrinsicHeight = LengthWrapper()
    var intrinsicRatio = FloatSize()
    image.computeIntrinsicDimensions(
      renderer: self, intrinsicWidth: &intrinsicWidth, intrinsicHeight: &intrinsicHeight,
      intrinsicRatio: &intrinsicRatio)

    assert(!intrinsicWidth.isPercentOrCalculated())
    assert(!intrinsicHeight.isPercentOrCalculated())

    var resolvedSize = LayoutSizeWrapper(
      width: intrinsicWidth.value(), height: intrinsicHeight.value())
    let minimumSize = LayoutSizeWrapper(
      width: Int32(resolvedSize.width() > 0 ? 1 : 0),
      height: Int32(resolvedSize.height() > 0 ? 1 : 0))

    if scaleByUsedZoom == .Yes {
      resolvedSize.scale(scale: style().usedZoom())
    }
    resolvedSize.clampToMinimumSize(minimumSize: minimumSize)

    if !resolvedSize.isEmpty() {
      return resolvedSize
    }

    // If the image has one of either an intrinsic width or an intrinsic height:
    // * and an intrinsic aspect ratio, then the missing dimension is calculated from the given dimension and the ratio.
    // * and no intrinsic aspect ratio, then the missing dimension is assumed to be the size of the rectangle that
    //   establishes the coordinate system for the 'background-position' property.
    if resolvedSize.width() > 0 || resolvedSize.height() > 0 {
      return resolveAgainstIntrinsicWidthOrHeightAndRatio(
        size: positioningAreaSize, intrinsicRatio: LayoutSizeWrapper(size: intrinsicRatio),
        useWidth: resolvedSize.width(),
        useHeight: resolvedSize.height())
    }

    // If the image has no intrinsic dimensions and has an intrinsic ratio the dimensions must be assumed to be the
    // largest dimensions at that ratio such that neither dimension exceeds the dimensions of the rectangle that
    // establishes the coordinate system for the 'background-position' property.
    if !intrinsicRatio.isEmpty() {
      return resolveAgainstIntrinsicRatio(
        size: positioningAreaSize, intrinsicRatio: LayoutSizeWrapper(size: intrinsicRatio))
    }

    // If the image has no intrinsic ratio either, then the dimensions must be assumed to be the rectangle that
    // establishes the coordinate system for the 'background-position' property.
    return positioningAreaSize
  }

  func containingBlockForAutoHeightDetection(logicalHeight: LengthWrapper) -> RenderBlockWrapper? {
    assert(isNativeImpl())
    // For percentage heights: The percentage is calculated with respect to the
    // height of the generated box's containing block. If the height of the
    // containing block is not specified explicitly (i.e., it depends on content
    // height), and this element is not absolutely positioned, the used height is
    // calculated as if 'auto' was specified.
    if !logicalHeight.isPercentOrCalculated() || isOutOfFlowPositioned() {
      return nil
    }

    // Anonymous block boxes are ignored when resolving percentage values that
    // would refer to it: the closest non-anonymous ancestor box is used instead.
    var cb = containingBlock()
    while cb != nil && cb!.isAnonymousForPercentageResolution() && !(cb is RenderViewWrapper) {
      cb = cb!.containingBlock()
    }
    if cb == nil {
      return nil
    }

    // Matching RenderBox::percentageLogicalHeightIsResolvable() by
    // ignoring table cell's attribute value, where it says that table cells
    // violate what the CSS spec says to do with heights. Basically we don't care
    // if the cell specified a height or not.
    if cb!.isRenderTableCell() {
      return nil
    }

    // Match RenderBox::availableLogicalHeightUsing by special casing the layout
    // view. The available height is taken from the frame.
    if cb!.isRenderView() {
      return nil
    }

    if isOutOfFlowPositionedWithImplicitHeight(child: cb!) {
      return nil
    }

    return cb
  }

  class ContinuationChainNode {
    // The HashMap for storing continuation pointers.
    // An inline can be split with blocks occuring in between the inline content.
    // When this occurs we need a pointer to the next object. We can basically be
    // split into a sequence of inlines and blocks. The continuation will either be
    // an anonymous block (that houses other blocks) or it will be an inline flow.
    // <b><i><p>Hello</p></i></b>. In this example the <i> will have a block as
    // its continuation but the <b> will just have an inline as its continuation.
    init(renderer: RenderBoxModelObjectWrapper) { self.renderer = renderer }

    deinit {
      unlink()
    }

    // The C++ counterpart does this in ~ContinuationChainNode, which runs as soon as the owning
    // unique_ptr is removed from the map. The chain keeps strong references here, so the node
    // outlives its map entry and has to be unlinked explicitly instead.
    func unlink() {
      if next != nil {
        assert(previous != nil)
        assert(ObjectIdentifier(next!.previous!) == ObjectIdentifier(self))
        next!.previous = previous
      }
      if previous != nil {
        assert(ObjectIdentifier(previous!.next!) == ObjectIdentifier(self))
        previous!.next = next
      }
      next = nil
      previous = nil
    }

    func insertAfter(_ after: ContinuationChainNode) {
      assert(previous == nil)
      assert(next == nil)
      next = after.next
      if next != nil {
        assert(ObjectIdentifier(next!.previous!) == ObjectIdentifier(after))
        next!.previous = self
      }
      previous = after
      after.next = self
    }

    let renderer: RenderBoxModelObjectWrapper?
    var previous: ContinuationChainNode? = nil
    var next: ContinuationChainNode? = nil
  }

  func continuationChainNode() -> ContinuationChainNode? {
    // TODO(asuhan): assert(isNativeImpl())
    return RenderBoxModelObjectWrapper.continuationChainNodeMap[id()]
  }

  func ensureContinuationChainNode() -> ContinuationChainNode {
    // TODO(asuhan): assert(isNativeImpl())
    setHasContinuationChainNode(true)
    if let node = RenderBoxModelObjectWrapper.continuationChainNodeMap[id()] {
      return node
    }
    let node = ContinuationChainNode(renderer: self)
    RenderBoxModelObjectWrapper.continuationChainNodeMap[id()] = node
    return node
  }

  typealias ContinuationChainNodeMap = [UnsafeMutableRawPointer: ContinuationChainNode]

  fileprivate static var continuationChainNodeMap = ContinuationChainNodeMap()

  func resolveLengthPercentageUsingContainerLogicalWidth(_ value: LengthWrapper) -> LayoutUnit {
    assert(isNativeImpl())
    var containerWidth = LayoutUnit()
    if value.isPercentOrCalculated() {
      containerWidth = containingBlockLogicalWidthForContent()
    }
    return minimumValueForLength(length: value, maximumValue: containerWidth)
  }

  func frameRectForStickyPositioning() -> LayoutRectWrapper { fatalError("Not reached") }
}
