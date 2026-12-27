/*
 * Copyright (C) 2006-2023 Apple Inc. All rights reserved.
 * Copyright (C) 2019 Adobe. All rights reserved.
 * Copyright (C) 2014 Google. All rights reserved.
 * Copyright (C) 2020 Igalia S.L.
 *
 * Portions are Copyright (C) 1998 Netscape Communications Corporation.
 *
 * Other contributors:
 *   Robert O'Callahan <roc+@cs.cmu.edu>
 *   David Baron <dbaron@fas.harvard.edu>
 *   Christian Biesinger <cbiesinger@web.de>
 *   Randall Jesup <rjesup@wgate.com>
 *   Roland Mainz <roland.mainz@informatik.med.uni-giessen.de>
 *   Josh Soref <timeless@mac.com>
 *   Boris Zbarsky <bzbarsky@mit.edu>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Lesser General Public
 * License as published by the Free Software Foundation; either
 * version 2.1 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Lesser General Public License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public
 * License along with this library; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
 *
 * Alternatively, the contents of this file may be used under the terms
 * of either the Mozilla Public License Version 1.1, found at
 * http://www.mozilla.org/MPL/ (the "MPL") or the GNU General Public
 * License Version 2.0, found at http://www.fsf.org/copyleft/gpl.html
 * (the "GPL"), in which case the provisions of the MPL or the GPL are
 * applicable instead of those above.  If you wish to allow use of your
 * version of this file only under the terms of one of those two
 * licenses (the MPL or the GPL) and not to allow others to use your
 * version of this file under the LGPL, indicate your decision by
 * deletingthe provisions above and replace them with the notice and
 * other provisions required by the MPL or the GPL, as the case may be.
 * If you do not delete the provisions above, a recipient may use your
 * version of this file under any of the LGPL, the MPL or the GPL.
 */

import wk_interop

private func rendererForScrollbar(_ renderer: RenderLayerModelObjectWrapper)
  -> RenderElementWrapper?
{
  if let element = renderer.element(), let shadowRoot = element.containingShadowRoot(),
    shadowRoot.mode() == .UserAgent
  {
    return shadowRoot.host()!.containerRenderer()
  }

  return renderer
}

private func convertToIntRectRaw(_ rect: IntRect) -> IntRectRaw {
  return IntRectRaw(
    location: IntPointRaw(x: rect.location.x, y: rect.location.y),
    size: IntSizeRaw(width: rect.size.width, height: rect.size.height))
}

final class RenderLayerScrollableArea: ScrollableAreaWrapper {
  init(layer: RenderLayerWrapper) {
    self.m_layer = layer

    let renderer = m_layer!.renderer()
    if renderer.document().settings().cssScrollAnchoringEnabled()
      && !(renderer.element() is HTMLHtmlElement)
      && !(renderer.element() is HTMLBodyElement)
    {
      // TODO(asuhan): implement this
      fatalError("Not implemented")
    }
    super.init(nil)
  }

  init(_ p: UnsafeMutableRawPointer) {
    self.m_layer = nil
    super.init(p)
  }

  func hitTestOverflowControls(_ result: inout HitTestResultWrapper, localPoint: IntPoint) -> Bool {
    assert(pInterop != nil)
    var scrollbar: UnsafeMutableRawPointer? = nil
    let hit = wk_interop.RenderLayerScrollableArea_hitTestOverflowControls(
      pInterop!, localPoint.x, localPoint.y, &scrollbar)
    if scrollbar != nil {
      result.setScrollbar(Scrollbar(p: scrollbar!))
    }
    return hit
  }

  func clear() {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func scrollAnchoringController() -> ScrollAnchoringControllerWrapper? {
    if !isNativeImpl() {
      guard
        let controller = wk_interop.RenderLayerScrollableArea_scrollAnchoringController(pInterop!)
      else {
        return nil
      }
      return ScrollAnchoringControllerWrapper(p: controller)
    }
    return m_scrollAnchoringController
  }

  func marquee() -> RenderMarqueeWrapper? {
    if !isNativeImpl() {
      guard let marquee = wk_interop.RenderLayerScrollableArea_marquee(pInterop!) else {
        return nil
      }
      return RenderMarqueeWrapper(p: marquee)
    }
    return m_marquee
  }

  func createOrDestroyMarquee() {
    assert(isNativeImpl())
    let renderer = m_layer!.renderer()
    if renderer.isHTMLMarquee() && renderer.style().marqueeBehavior() != .None
      && renderer.isRenderBox()
    {
      if m_marquee == nil {
        m_marquee = RenderMarqueeWrapper(m_layer!)
      }
      m_marquee!.updateMarqueeStyle()
    } else if m_marquee != nil {
      m_marquee = nil
    }
  }

  func restoreScrollPosition() {
    assert(isNativeImpl())
    guard let element = m_layer!.renderer().element() else { return }

    if m_layer!.renderBox() != nil {
      // We save and restore only the scrollOffset as the other scroll values are recalculated.
      m_scrollPosition = element.savedLayerScrollPosition()
      if !m_scrollPosition.isZero() {
        scrollAnimator().setCurrentPosition(FloatPoint(p: m_scrollPosition))
      }
    }

    element.setSavedLayerScrollPosition(ScrollPosition())
  }

  func setPostLayoutScrollPosition(_ position: ScrollPosition?) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func scrollWidth() -> Int32 {
    assert(isNativeImpl())
    assert(m_layer!.renderBox() != nil)
    if scrollDimensionsDirty {
      computeScrollDimensions()
    }
    // FIXME: This should use snappedIntSize() instead with absolute coordinates.
    return m_scrollWidth
  }

  func scrollHeight() -> Int32 {
    assert(isNativeImpl())
    assert(m_layer!.renderBox() != nil)
    if scrollDimensionsDirty {
      computeScrollDimensions()
    }
    // FIXME: This should use snappedIntSize() instead with absolute coordinates.
    return m_scrollHeight
  }

  private func scrollsOverflow() -> Bool {
    assert(isNativeImpl())
    let renderer = m_layer!.renderer() as? RenderBoxWrapper
    return renderer?.scrollsOverflow() ?? false
  }

  func hasScrollableHorizontalOverflow() -> Bool {
    assert(isNativeImpl())
    return hasHorizontalOverflow() && m_layer!.renderBox()!.scrollsOverflowX()
  }

  func hasScrollableVerticalOverflow() -> Bool {
    assert(isNativeImpl())
    return hasVerticalOverflow() && m_layer!.renderBox()!.scrollsOverflowY()
  }

  func hasScrollbars() -> Bool {
    assert(isNativeImpl())
    return horizontalScrollbar() != nil || verticalScrollbar() != nil
  }

  func hasHorizontalScrollbar() -> Bool {
    assert(isNativeImpl())
    return horizontalScrollbar() != nil
  }

  func hasVerticalScrollbar() -> Bool {
    assert(isNativeImpl())
    return verticalScrollbar() != nil
  }

  private func setHasHorizontalScrollbar(_ hasScrollbar: Bool) {
    assert(isNativeImpl())
    if hasScrollbar == hasHorizontalScrollbar() {
      return
    }

    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func setHasVerticalScrollbar(_ hasScrollbar: Bool) {
    assert(isNativeImpl())
    if hasScrollbar == hasVerticalScrollbar() {
      return
    }

    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  override func scrollbarGutterStyle() -> ScrollbarGutter {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  override func scrollbarWidthStyle() -> ScrollbarWidth {
    assert(isNativeImpl())
    if m_layer!.renderBox() != nil {
      return m_layer!.renderer().style().scrollbarWidth()
    }
    return .Auto
  }

  func setRequiresScrollPositionReconciliation(_ requiresReconciliation: Bool = true) {
    assert(isNativeImpl())
    m_requiresScrollPositionReconciliation = requiresReconciliation
  }

  // Returns true when the layer could do touch scrolling, but doesn't look at whether there is actually scrollable overflow.
  func canUseCompositedScrolling() -> Bool {
    assert(isNativeImpl())
    let renderer = m_layer!.renderer()
    let isVisible = renderer.style().usedVisibility() == .Visible
    if renderer.settings().asyncOverflowScrollingEnabled() {
      return isVisible && scrollsOverflow() && !m_layer!.isInsideSVGForeignObject()
    }

    // TODO(asuhan): add iOS support
    return false
  }

  // Returns true when there is actually scrollable overflow (requires layout to be up-to-date).
  func hasCompositedScrollableOverflow() -> Bool {
    assert(isNativeImpl())
    return m_hasCompositedScrollableOverflow
  }

  func verticalScrollbarWidth(
    relevancy: OverlayScrollbarSizeRelevancy = .IgnoreOverlayScrollbarSize,
    isHorizontalWritingMode: Bool = true
  ) -> Int32 {
    if !isNativeImpl() {
      return wk_interop.RenderLayerScrollableArea_verticalScrollbarWidth(
        pInterop!, relevancy == .IncludeOverlayScrollbarSize, isHorizontalWritingMode)
    }
    if vBar != nil && vBar!.isOverlayScrollbar()
      && (relevancy == .IgnoreOverlayScrollbarSize || !vBar!.shouldParticipateInHitTesting())
    {
      return 0
    }

    if vBar == nil && isHorizontalWritingMode
      && !(scrollbarGutterStyle().isAuto || ScrollbarTheme.theme().usesOverlayScrollbars())
    {
      return ScrollbarTheme.theme().scrollbarThickness(scrollbarWidth: scrollbarWidthStyle())
    }

    if vBar == nil || !showsOverflowControls() {
      return 0
    }

    return vBar!.width()
  }

  func horizontalScrollbarHeight(
    relevancy: OverlayScrollbarSizeRelevancy = .IgnoreOverlayScrollbarSize,
    isHorizontalWritingMode: Bool = true
  ) -> Int32 {
    if !isNativeImpl() {
      return wk_interop.RenderLayerScrollableArea_horizontalScrollbarHeight(
        pInterop!, relevancy == .IncludeOverlayScrollbarSize, isHorizontalWritingMode)
    }
    if hBar != nil && hBar!.isOverlayScrollbar()
      && (relevancy == .IgnoreOverlayScrollbarSize || !hBar!.shouldParticipateInHitTesting())
    {
      return 0
    }

    if hBar == nil && !isHorizontalWritingMode
      && !(scrollbarGutterStyle().isAuto || ScrollbarTheme.theme().usesOverlayScrollbars())
    {
      return ScrollbarTheme.theme().scrollbarThickness(scrollbarWidth: scrollbarWidthStyle())
    }

    if hBar == nil || !showsOverflowControls() {
      return 0
    }

    return hBar!.height()
  }

  func hasOverflowControls() -> Bool {
    assert(isNativeImpl())
    return hBar != nil || vBar != nil || scrollCorner != nil
      || m_layer!.renderer().style().resize() != .None
  }

  func paintOverflowControls(
    context: GraphicsContextWrapper, paintOffset: IntPoint, damageRect: IntRect,
    paintingOverlayControls: Bool = false
  ) {
    if !isNativeImpl() {
      wk_interop.RenderLayerScrollableArea_paintOverflowControls(
        pInterop!, context.p, IntPointRaw(x: paintOffset.x, y: paintOffset.y),
        convertToIntRectRaw(damageRect), paintingOverlayControls)
      return
    }
    // Don't do anything if we have no overflow.
    let renderer = m_layer!.renderer()
    if !renderer.hasNonVisibleOverflow() {
      return
    }

    if !showsOverflowControls() {
      return
    }

    // Overlay scrollbars paint in a second pass through the layer tree so that they will paint
    // on top of everything else. If this is the normal painting pass, paintingOverlayControls
    // will be false, and we should just tell the root layer that there are overlay scrollbars
    // that need to be painted. That will cause the second pass through the layer tree to run,
    // and we'll paint the scrollbars then. In the meantime, cache tx and ty so that the
    // second pass doesn't need to re-enter the RenderTree to get it right.
    if hasOverlayScrollbars() && !paintingOverlayControls {
      cachedOverlayScrollbarOffset = paintOffset

      // It's not necessary to do the second pass if the scrollbars paint into layers.
      if (hBar != nil && layerForHorizontalScrollbar() != nil)
        || (vBar != nil && layerForVerticalScrollbar() != nil)
      {
        return
      }
      var localDamageRect = damageRect
      localDamageRect.moveBy(offset: -paintOffset)
      if !overflowControlsIntersectRect(localRect: localDamageRect) {
        return
      }

      var paintingRoot = m_layer!.enclosingCompositingLayer()
      if paintingRoot == nil {
        paintingRoot = renderer.view().layer()
      }

      if let scrollableArea = paintingRoot!.scrollableArea() {
        scrollableArea.containsDirtyOverlayScrollbars = true
      }
      return
    }

    // This check is required to avoid painting custom CSS scrollbars twice.
    if paintingOverlayControls && !hasOverlayScrollbars() {
      return
    }

    var adjustedPaintOffset = paintOffset
    if paintingOverlayControls {
      adjustedPaintOffset = cachedOverlayScrollbarOffset
    }

    // Move the scrollbar widgets if necessary. We normally move and resize widgets during layout, but sometimes
    // widgets can move without layout occurring (most notably when you scroll a document that
    // contains fixed positioned elements).
    positionOverflowControls(offsetFromRoot: toIntSize(adjustedPaintOffset))

    // Now that we're sure the scrollbars are in the right place, paint them.
    if hBar != nil && layerForHorizontalScrollbar() == nil {
      hBar!.paint(context, damageRect)
    }
    if vBar != nil && layerForVerticalScrollbar() == nil {
      vBar!.paint(context, damageRect)
    }

    if layerForScrollCorner() != nil {
      return
    }

    // We fill our scroll corner with white if we have a scrollbar that doesn't run all the way up to the
    // edge of the box.
    paintScrollCorner(context: context, paintOffset: adjustedPaintOffset, damageRect: damageRect)

    // Paint our resizer last, since it sits on top of the scroll corner.
    paintResizer(
      context: context, paintOffset: LayoutPointWrapper(point: adjustedPaintOffset),
      damageRect: LayoutRectWrapper(rect: damageRect))
  }

  private func paintScrollCorner(
    context: GraphicsContextWrapper, paintOffset: IntPoint, damageRect: IntRect
  ) {
    assert(isNativeImpl())
    var absRect = scrollCornerRect()
    absRect.moveBy(offset: paintOffset)
    if !absRect.intersects(other: damageRect) {
      return
    }

    if context.invalidatingControlTints() {
      updateScrollCornerStyle()
      return
    }

    if scrollCorner != nil {
      scrollCorner!.paintIntoRect(
        graphicsContext: context, paintOffset: LayoutPointWrapper(point: paintOffset),
        rect: LayoutRectWrapper(rect: absRect))
      return
    }

    // We don't want to paint a corner if we have overlay scrollbars, since we need
    // to see what is behind it.
    if !hasOverlayScrollbars() {
      ScrollbarTheme.theme().paintScrollCorner(self, context, absRect)
    }
  }

  func paintResizer(
    context: GraphicsContextWrapper, paintOffset: LayoutPointWrapper, damageRect: LayoutRectWrapper
  ) {
    assert(isNativeImpl())
    let renderer = m_layer!.renderer()
    if renderer.style().resize() == .None {
      return
    }

    let rects = overflowControlsRects()

    var resizerAbsRect = LayoutRectWrapper(rect: rects.resizer)
    resizerAbsRect.moveBy(offset: paintOffset)
    if !resizerAbsRect.intersects(other: damageRect) {
      return
    }

    if context.invalidatingControlTints() {
      updateResizerStyle()
      return
    }

    if resizer != nil {
      resizer!.paintIntoRect(
        graphicsContext: context, paintOffset: paintOffset, rect: resizerAbsRect)
      return
    }

    drawPlatformResizerImage(context: context, resizerCornerRect: resizerAbsRect)

    // Draw a frame around the resizer (1px grey line) if there are any scrollbars present.
    // Clipping will exclude the right and bottom edges of this frame.
    if !hasOverlayScrollbars() && (vBar != nil || hBar != nil)
      && renderer.style().scrollbarWidth() != .None
    {
      let unused = GraphicsContextStateSaver(context: context)
      use(unused)
      context.clip(rect: resizerAbsRect.FloatRect())
      var largerCorner = resizerAbsRect
      let one = LayoutUnit(value: UInt64(1))
      largerCorner.setSize(
        size: LayoutSizeWrapper(
          width: largerCorner.width() + one, height: largerCorner.height() + one))
      context.setStrokeColor(
        color: ColorWrapper(SRGBA(red: UInt8(217), green: UInt8(217), blue: UInt8(217))))
      context.setStrokeThickness(thickness: 1.0)
      context.setFillColor(color: .transparentBlack)
      context.drawRect(rect: FloatRectWrapper(r: snappedIntRect(rect: largerCorner)))
    }
  }

  override final func horizontalScrollbar() -> Scrollbar? {
    if !isNativeImpl() {
      guard let scrollbar = wk_interop.RenderLayerScrollableArea_horizontalScrollbar(pInterop!)
      else {
        return nil
      }
      return Scrollbar(p: scrollbar)
    }
    return hBar
  }

  override final func verticalScrollbar() -> Scrollbar? {
    if !isNativeImpl() {
      guard let scrollbar = wk_interop.RenderLayerScrollableArea_verticalScrollbar(pInterop!) else {
        return nil
      }
      return Scrollbar(p: scrollbar)
    }
    return vBar
  }

  override final func useDarkAppearance() -> Bool {
    assert(isNativeImpl())
    return m_layer!.renderer().useDarkAppearance()
  }

  override func layerForHorizontalScrollbar() -> GraphicsLayer? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  override func layerForVerticalScrollbar() -> GraphicsLayer? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func usesCompositedScrolling() -> Bool {
    assert(isNativeImpl())
    return hasCompositedScrollableOverflow() && m_layer!.isComposited()
  }

  override final func shouldPlaceVerticalScrollbarOnLeft() -> Bool {
    assert(isNativeImpl())
    return m_layer!.renderer().shouldPlaceVerticalScrollbarOnLeftForLayerModelObject()
  }

  func updateScrollbarsAfterStyleChange(oldStyle: RenderStyleWrapper?) {
    assert(isNativeImpl())
    // Overflow is a box concept.
    let box = m_layer!.renderBox()
    if box == nil {
      return
    }

    // List box parts handle the scrollbars by themselves so we have nothing to do.
    if box!.style().usedAppearance() == .Listbox {
      return
    }

    let hadVerticalScrollbar = hasVerticalScrollbar()
    updateScrollbarPresenceAndState()
    let hasVerticalScrollbar = hasVerticalScrollbar()

    if hadVerticalScrollbar != hasVerticalScrollbar
      || (hasVerticalScrollbar && oldStyle != nil
        && oldStyle!.shouldPlaceVerticalScrollbarOnLeft()
          != box!.style().shouldPlaceVerticalScrollbarOnLeft())
    {
      computeScrollOrigin()
    }

    if !scrollDimensionsDirty {
      updateScrollableAreaSet(hasScrollableHorizontalOverflow() || hasScrollableVerticalOverflow())
    }
  }

  private func positionOverflowControls(offsetFromRoot: IntSize) {
    assert(isNativeImpl())
    if hBar == nil && vBar == nil && !m_layer!.canResize() {
      return
    }

    if m_layer!.renderBox() == nil {
      return
    }

    var rects = overflowControlsRects()

    if vBar != nil {
      rects.verticalScrollbar.move(offsetFromRoot)
      vBar!.setFrameRect(rects.verticalScrollbar)
    }

    if hBar != nil {
      rects.horizontalScrollbar.move(offsetFromRoot)
      hBar!.setFrameRect(rects.horizontalScrollbar)
    }

    if scrollCorner != nil {
      scrollCorner!.setFrameRect(rect: LayoutRectWrapper(rect: rects.scrollCorner))
    }

    if resizer != nil {
      resizer!.setFrameRect(rect: LayoutRectWrapper(rect: rects.resizer))
    }
  }

  func updateAllScrollbarRelatedStyle() {
    assert(isNativeImpl())
    if hBar != nil {
      hBar!.styleChanged()
    }
    if vBar != nil {
      vBar!.styleChanged()
    }
    updateScrollCornerStyle()
    updateResizerStyle()
  }

  func overflowTop() -> LayoutUnit {
    assert(isNativeImpl())
    let box = m_layer!.renderBox()!
    var overflowRect = box.layoutOverflowRect()
    box.flipForWritingMode(rect: &overflowRect)
    return overflowRect.y()
  }

  func overflowLeft() -> LayoutUnit {
    assert(isNativeImpl())
    let box = m_layer!.renderBox()!
    var overflowRect = box.layoutOverflowRect()
    box.flipForWritingMode(rect: &overflowRect)
    return overflowRect.x()
  }

  func overflowControlsRects() -> RenderLayerWrapper.OverflowControlRects {
    assert(isNativeImpl())
    let renderBox = m_layer!.renderer() as! RenderBoxWrapper
    // Scrollbars sit inside the border box.
    let overflowControlsPositioningRect = snappedIntRect(
      rect: renderBox.paddingBoxRectIncludingScrollbar())

    let horizontalScrollbarHeight = hBar?.height() ?? 0
    let verticalScrollbarWidth = vBar?.width() ?? 0

    let isNonOverlayScrollbar = { (scrollbar: Scrollbar?) in
      return scrollbar != nil && !scrollbar!.isOverlayScrollbar()
    }

    let haveNonOverlayHorizontalScrollbar = isNonOverlayScrollbar(hBar)
    let haveNonOverlayVerticalScrollbar = isNonOverlayScrollbar(vBar)
    let placeVerticalScrollbarOnTheLeft = shouldPlaceVerticalScrollbarOnLeft()
    let haveResizer = renderBox.style().resize() != .None
    let scrollbarsAvoidCorner =
      ((haveNonOverlayHorizontalScrollbar && haveNonOverlayVerticalScrollbar)
        || (haveResizer && (haveNonOverlayHorizontalScrollbar || haveNonOverlayVerticalScrollbar)))
      && renderBox.style().scrollbarWidth() != .None

    // If only one scrollbar is present, the corner is square.
    let cornerSize =
      scrollbarsAvoidCorner
      ? IntSize(
        width: verticalScrollbarWidth != 0 ? verticalScrollbarWidth : horizontalScrollbarHeight,
        height: horizontalScrollbarHeight != 0 ? horizontalScrollbarHeight : verticalScrollbarWidth)
      : IntSize()

    var result = RenderLayerWrapper.OverflowControlRects()

    if hBar != nil {
      var barRect = overflowControlsPositioningRect
      barRect.shiftYEdgeTo(barRect.maxY() - horizontalScrollbarHeight)
      if scrollbarsAvoidCorner {
        if placeVerticalScrollbarOnTheLeft {
          barRect.shiftXEdgeTo(barRect.x() + cornerSize.width)
        } else {
          barRect.contract(dw: cornerSize.width, dh: 0)
        }
      }

      result.horizontalScrollbar = barRect
    }

    if vBar != nil {
      var barRect = overflowControlsPositioningRect
      if placeVerticalScrollbarOnTheLeft {
        barRect.setWidth(width: verticalScrollbarWidth)
      } else {
        barRect.shiftXEdgeTo(barRect.maxX() - verticalScrollbarWidth)
      }

      if scrollbarsAvoidCorner {
        barRect.contract(dw: 0, dh: cornerSize.height)
      }

      result.verticalScrollbar = barRect
    }

    let cornerRect = { (cornerSize: IntSize) in
      if placeVerticalScrollbarOnTheLeft {
        let bottomLeftCorner = overflowControlsPositioningRect.minXMaxYCorner()
        return IntRect(
          location: IntPoint(x: bottomLeftCorner.x, y: bottomLeftCorner.y - cornerSize.height),
          size: cornerSize)
      }
      return IntRect(
        location: overflowControlsPositioningRect.maxXMaxYCorner() - cornerSize, size: cornerSize)
    }

    if scrollbarsAvoidCorner {
      result.scrollCorner = cornerRect(cornerSize)
    }

    if haveResizer {
      if scrollbarsAvoidCorner {
        result.resizer = result.scrollCorner
      } else {
        let scrollbarThickness = ScrollbarTheme.theme().scrollbarThickness()
        result.resizer = cornerRect(IntSize(width: scrollbarThickness, height: scrollbarThickness))
      }
    }

    return result
  }

  private func overflowControlsIntersectRect(localRect: IntRect) -> Bool {
    assert(isNativeImpl())
    let rects = overflowControlsRects()

    if rects.horizontalScrollbar.intersects(other: localRect) {
      return true
    }

    if rects.verticalScrollbar.intersects(other: localRect) {
      return true
    }

    if rects.scrollCorner.intersects(other: localRect) {
      return true
    }

    if rects.resizer.intersects(other: localRect) {
      return true
    }

    return false
  }

  func scrollingMayRevealBackground() -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderLayerScrollableArea_scrollingMayRevealBackground(pInterop!)
    }
    return scrollsOverflow() || usesCompositedScrolling()
  }

  func computeHasCompositedScrollableOverflow(layoutUpToDate: LayoutUpToDate) {
    assert(isNativeImpl())
    var hasCompositedScrollableOverflow = m_hasCompositedScrollableOverflow

    switch layoutUpToDate {
    case .No:
      // If layout is not up to date, the only thing we can reliably know is that style prevents overflow scrolling.
      if !canUseCompositedScrolling() {
        hasCompositedScrollableOverflow = false
      }
    case .Yes:
      hasCompositedScrollableOverflow =
        canUseCompositedScrolling()
        && (hasScrollableHorizontalOverflow() || hasScrollableVerticalOverflow())
    }

    if hasCompositedScrollableOverflow == m_hasCompositedScrollableOverflow {
      return
    }

    // Whether this layer does composited scrolling affects the configuration of descendant sticky layers. We have to
    // dirty from the enclosing stacking context because overflow scroll doesn't create stacking context so those
    // containing block descendants may not be paint-order descendants, and the compositing dirty bits on RenderLayer act in paint order.
    if let paintParent = m_layer!.stackingContext() {
      paintParent.setDescendantsNeedUpdateBackingAndHierarchyTraversal()
    }

    m_hasCompositedScrollableOverflow = hasCompositedScrollableOverflow
    if m_hasCompositedScrollableOverflow {
      m_layer!.compositor().layerGainedCompositedScrollableOverflow(layer: m_layer!)
    }
  }

  override func scrollbarWidthChanged(_ width: ScrollbarWidth) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func hasHorizontalOverflow() -> Bool {
    assert(isNativeImpl())
    assert(!scrollDimensionsDirty)

    return scrollWidth() > roundToInt(value: m_layer!.renderBox()!.clientWidth())
  }

  private func hasVerticalOverflow() -> Bool {
    assert(isNativeImpl())
    assert(!scrollDimensionsDirty)

    return scrollHeight() > roundToInt(value: m_layer!.renderBox()!.clientHeight())
  }

  private func showsOverflowControls() -> Bool {
    assert(isNativeImpl())
    // TODO(asuhan): add iOS support
    return true
  }

  private func computeScrollDimensions() {
    assert(isNativeImpl())
    scrollDimensionsDirty = false

    let box = m_layer!.renderBox()!

    let overflowRect = box.layoutOverflowRect()

    m_scrollWidth = roundToInt(value: overflowRect.width())
    m_scrollHeight = roundToInt(value: overflowRect.height())

    computeScrollOrigin()
    computeHasCompositedScrollableOverflow(layoutUpToDate: .Yes)
  }

  private func computeScrollOrigin() {
    assert(isNativeImpl())
    let box = m_layer!.renderBox()!

    var scrollableLeftOverflow = roundToInt(value: overflowLeft() - box.borderLeft())
    if shouldPlaceVerticalScrollbarOnLeft() {
      scrollableLeftOverflow -= verticalScrollbarWidth(
        relevancy: .IgnoreOverlayScrollbarSize,
        isHorizontalWritingMode: box.style().isHorizontalWritingMode())
    }
    let scrollableTopOverflow = roundToInt(value: overflowTop() - box.borderTop())
    setScrollOrigin(IntPoint(x: -scrollableLeftOverflow, y: -scrollableTopOverflow))

    // Horizontal scrollbar offsets depend on the scroll origin when vertical
    // scrollbars are on the left.
    if hBar != nil {
      hBar!.offsetDidChange()
    }
  }

  private func updateScrollableAreaSet(_ hasOverflow: Bool) {
    assert(isNativeImpl())
    let renderer = m_layer!.renderer()
    let frameView = renderer.view().frameView()

    var isVisibleToHitTest = renderer.visibleToHitTesting()
    if let owner = frameView.frame().ownerElement() {
      isVisibleToHitTest =
        isVisibleToHitTest && owner.containerRenderer() != nil
        && owner.containerRenderer()!.visibleToHitTesting()
    }

    registeredScrollableArea =
      (hasOverflow && isVisibleToHitTest) || scrollAnimationStatus == .Animating
  }

  private func updateScrollCornerStyle() {
    assert(isNativeImpl())
    let renderer = m_layer!.renderer()
    let actualRenderer = rendererForScrollbar(renderer)
    let corner =
      renderer.hasNonVisibleOverflow() && !renderer.style().usesStandardScrollbarStyle()
      ? actualRenderer!.getUncachedPseudoStyle(
        pseudoElementRequest: Style.PseudoElementRequest(pseudoId: .WebKitScrollbarCorner),
        parentStyle: actualRenderer!.style())
      : nil

    if corner == nil {
      clearScrollCorner()
      return
    }

    if scrollCorner == nil {
      scrollCorner = CreateRenderer.RenderScrollbarPart(renderer.document(), corner!)
      // FIXME: A renderer should be a child of its parent!
      scrollCorner!.setParent(parent: renderer)
      scrollCorner!.initializeStyle()
    } else {
      scrollCorner!.setStyle(style: corner!)
    }
  }

  private func updateResizerStyle() {
    assert(isNativeImpl())
    if resizer == nil && !m_layer!.canResize() {
      return
    }

    let renderer = m_layer!.renderer()
    let actualRenderer = rendererForScrollbar(renderer)
    let resizerStyle =
      renderer.hasNonVisibleOverflow()
      ? actualRenderer!.getUncachedPseudoStyle(
        pseudoElementRequest: Style.PseudoElementRequest(pseudoId: .WebKitResizer),
        parentStyle: actualRenderer!.style()) : nil

    if resizerStyle == nil {
      clearResizer()
      return
    }

    if resizer == nil {
      resizer = CreateRenderer.RenderScrollbarPart(renderer.document(), resizerStyle!)
      // FIXME: A renderer should be a child of its parent!
      resizer!.setParent(parent: renderer)
      resizer!.initializeStyle()
    } else {
      resizer!.setStyle(style: resizerStyle!)
    }
  }

  private func drawPlatformResizerImage(
    context: GraphicsContextWrapper, resizerCornerRect: LayoutRectWrapper
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func clearScrollCorner() {
    assert(isNativeImpl())
    scrollCorner?.setParent(parent: nil)
    scrollCorner = nil
  }

  private func clearResizer() {
    assert(isNativeImpl())
    resizer?.setParent(parent: nil)
    resizer = nil
  }

  private enum ScrollbarState {
    case NoScrollbar
    case Enabled
    case Disabled
  }

  private func updateScrollbarPresenceAndState(
    hasHorizontalOverflow: Bool? = nil, hasVerticalOverflow: Bool? = nil
  ) {
    assert(isNativeImpl())
    let box = m_layer!.renderBox()!

    let scrollbarForAxis = { [self] (orientation: ScrollbarOrientation) in
      return orientation == .Horizontal ? hBar : vBar
    }

    let stateForScrollbar = {
      (orientation: ScrollbarOrientation, hasOverflow: Bool?, nonScrollableState: ScrollbarState) in
      if hasOverflow != nil {
        return hasOverflow! ? .Enabled : nonScrollableState
      }

      // If we don't have information about overflow (because we haven't done layout yet), just return the current state of the scrollbar.
      let existingScrollbar = scrollbarForAxis(orientation)
      return (existingScrollbar != nil && existingScrollbar!.enabled())
        ? .Enabled : nonScrollableState
    }

    let stateForScrollbarOnAxis = { (orientation: ScrollbarOrientation, hasOverflow: Bool?) in
      if box.hasAlwaysPresentScrollbar(orientation) {
        return stateForScrollbar(orientation, hasOverflow, .Disabled)
      }

      if box.hasAutoScrollbar(orientation) {
        return stateForScrollbar(orientation, hasOverflow, .NoScrollbar)
      }

      return .NoScrollbar
    }

    let horizontalBarState = stateForScrollbarOnAxis(.Horizontal, hasHorizontalOverflow)
    setHasHorizontalScrollbar(horizontalBarState != .NoScrollbar)
    if horizontalBarState != .NoScrollbar {
      hBar!.setEnabled(e: horizontalBarState == .Enabled)
    }

    let verticalBarState = stateForScrollbarOnAxis(.Vertical, hasVerticalOverflow)
    setHasVerticalScrollbar(verticalBarState != .NoScrollbar)
    if verticalBarState != .NoScrollbar {
      vBar!.setEnabled(e: verticalBarState == .Enabled)
    }
  }

  private var scrollDimensionsDirty = true
  private var registeredScrollableArea = false
  private var m_hasCompositedScrollableOverflow = false

  private var m_requiresScrollPositionReconciliation = false
  private var containsDirtyOverlayScrollbars = false

  // The width/height of our scrolled area.
  private var m_scrollWidth: Int32 = 0
  private var m_scrollHeight: Int32 = 0

  private let m_layer: RenderLayerWrapper?
  private var m_scrollPosition = ScrollPosition()

  // For layers with overflow, we have a pair of scrollbars.
  private let hBar: Scrollbar? = nil
  private let vBar: Scrollbar? = nil

  private var cachedOverlayScrollbarOffset = IntPoint()

  // Renderers to hold our custom scroll corner and resizer.
  private var scrollCorner: RenderScrollbarPartWrapper? = nil
  private var resizer: RenderScrollbarPartWrapper? = nil

  private var m_scrollAnchoringController: ScrollAnchoringControllerWrapper? = nil
  private var m_marquee: RenderMarqueeWrapper? = nil  // Used for <marquee>.
}
