/*
 * Copyright (C) 2017 Apple Inc. All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY APPLE INC. ``AS IS'' AND ANY
 * EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL APPLE INC. OR
 * CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 * EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO,
 * PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
 * PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY
 * OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

import wk_interop

// Wraps the layout context's C++ transaction, which holds the delayed C++ render blocks.
final class UpdateScrollInfoAfterLayoutTransaction {
  init(p: UnsafeMutableRawPointer) { self.p = p }

  var nestedCount: Int32 {
    get { return wk_interop.UpdateScrollInfoAfterLayoutTransaction_nestedCount(p) }
    set { wk_interop.UpdateScrollInfoAfterLayoutTransaction_setNestedCount(p, newValue) }
  }

  func addBlock(_ block: RenderBlockWrapper) {
    wk_interop.UpdateScrollInfoAfterLayoutTransaction_addBlock(p, wkRenderObject(block)!)
  }

  // Returns the delayed blocks and clears them from the transaction.
  func takeBlocks() -> [RenderBlockWrapper] {
    let count = Int(wk_interop.UpdateScrollInfoAfterLayoutTransaction_blockCount(p))
    var raws = [UnsafeMutableRawPointer?](repeating: nil, count: count)
    raws.withUnsafeMutableBufferPointer { buffer in
      wk_interop.UpdateScrollInfoAfterLayoutTransaction_takeBlocks(p, buffer.baseAddress)
    }
    return raws.map { createRenderObjectWrapperOrNative($0!) as! RenderBlockWrapper }
  }

  let p: UnsafeMutableRawPointer
}

class LocalFrameViewLayoutContextWrapper {
  init(p: UnsafeMutableRawPointer) {
    self.p = p
  }

  func layout() { wk_interop.LocalFrameViewLayoutContext_layout(p) }

  func scheduleLayout() { wk_interop.LocalFrameViewLayoutContext_scheduleLayout(p) }

  func scheduleSubtreeLayout(_ layoutRoot: RenderElementWrapper) {
    wk_interop.LocalFrameViewLayoutContext_scheduleSubtreeLayout(p, wkRenderObject(layoutRoot))
  }

  func isInLayout() -> Bool { return wk_interop.LocalFrameViewLayoutContext_isInLayout(p) }

  func isInRenderTreeLayout() -> Bool {
    return wk_interop.LocalFrameViewLayoutContext_isInRenderTreeLayout(p)
  }

  func needsSkippedContentLayout() -> Bool {
    return wk_interop.LocalFrameViewLayoutContext_needsSkippedContentLayout(p)
  }

  func subtreeLayoutRoot() -> RenderElementWrapper? {
    guard let raw = wk_interop.LocalFrameViewLayoutContext_subtreeLayoutRoot(p) else { return nil }
    return createRenderObjectWrapperOrNative(raw) as! RenderElementWrapper?
  }

  func needsFullRepaint() -> Bool {
    return wk_interop.LocalFrameViewLayoutContext_needsFullRepaint(p)
  }

  func layoutState() -> RenderLayoutStateWrapper? {
    if let raw = wk_interop.LocalFrameViewLayoutContext_layoutState(p) {
      return RenderLayoutStateWrapper(p: raw)
    }
    return nil
  }

  // Returns true if layoutState should be used for its cached offset and clip.
  func isPaintOffsetCacheEnabled() -> Bool {
    return wk_interop.LocalFrameViewLayoutContext_isPaintOffsetCacheEnabled(p)
  }

  func checkLayoutState() {
    wk_interop.LocalFrameViewLayoutContext_checkLayoutState(p)
  }

  // layoutDelta is used transiently during layout to store how far an object has moved from its
  // last layout location, in order to repaint correctly.
  // If we're doing a full repaint m_layoutState will be 0, but in that case layoutDelta doesn't matter.
  func layoutDelta() -> LayoutSizeWrapper {
    let delta = wk_interop.LocalFrameViewLayoutContext_layoutDelta(p)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: delta.width),
      height: LayoutUnit.fromRawValue(value: delta.height))
  }

  func addLayoutDelta(delta: LayoutSizeWrapper) {
    wk_interop.LocalFrameViewLayoutContext_addLayoutDelta(
      p, LayoutSizeRaw(width: delta.width().rawValue(), height: delta.height().rawValue()))
  }

  func layoutDeltaMatches(delta: LayoutSizeWrapper) -> Bool {
    return wk_interop.LocalFrameViewLayoutContext_layoutDeltaMatches(
      p, LayoutSizeRaw(width: delta.width().rawValue(), height: delta.height().rawValue()))
  }

  func updateScrollInfoAfterLayoutTransaction() -> UpdateScrollInfoAfterLayoutTransaction {
    return UpdateScrollInfoAfterLayoutTransaction(
      p: wk_interop.LocalFrameViewLayoutContext_updateScrollInfoAfterLayoutTransaction(p))
  }

  func updateScrollInfoAfterLayoutTransactionIfExists() -> UpdateScrollInfoAfterLayoutTransaction? {
    guard
      let info =
        wk_interop.LocalFrameViewLayoutContext_updateScrollInfoAfterLayoutTransactionIfExists(p)
    else {
      return nil
    }
    return UpdateScrollInfoAfterLayoutTransaction(p: info)
  }

  func setBoxNeedsTransformUpdateAfterContainerLayout(
    _ box: RenderBoxWrapper, _ container: RenderBlockWrapper
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // TODO(asuhan): remove this
  func hasBoxesNeedingTransformUpdateAfterContainerLayout() -> Bool {
    return
      wk_interop.LocalFrameViewLayoutContext_hasBoxesNeedingTransformUpdateAfterContainerLayout(p)
  }

  func layoutIdentifier() -> RenderElementWrapper.LayoutIdentifier {
    return wk_interop.LocalFrameViewLayoutContext_layoutIdentifier(p)
  }

  // These functions may only be accessed by LayoutStateMaintainer.
  // Subtree push/pop
  func pushLayoutState(
    renderer: RenderBoxWrapper, offset: LayoutSizeWrapper,
    pageHeight: LayoutUnit = LayoutUnit(value: UInt64(0)), pageHeightChanged: Bool = false
  ) -> Bool {
    assert(renderer.isNativeImpl())
    return wk_interop.LocalFrameViewLayoutContext_pushLayoutState(
      p, renderer.getWk(),
      LayoutSizeRaw(width: offset.width().rawValue(), height: offset.height().rawValue()),
      pageHeight.rawValue(), pageHeightChanged)
  }

  func popLayoutState() { wk_interop.LocalFrameViewLayoutContext_popLayoutState(p) }

  // Suspends the LayoutState optimization. Used under transforms that cannot be represented by
  // LayoutState (common in SVG) and when manipulating the render tree during layout in ways
  // that can trigger repaint of a non-child (e.g. when a list item moves its list marker around).
  // Note that even when disabled, LayoutState is still used to store layoutDelta.
  // These functions may only be accessed by LayoutStateMaintainer or LayoutStateDisabler.
  func disablePaintOffsetCache() {
    wk_interop.LocalFrameViewLayoutContext_disablePaintOffsetCache(p)
  }

  func enablePaintOffsetCache() { wk_interop.LocalFrameViewLayoutContext_enablePaintOffsetCache(p) }

  private var p: UnsafeMutableRawPointer
}
