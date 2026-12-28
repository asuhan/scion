/*
 * Copyright (C) 2007, 2013 Apple Inc.  All rights reserved.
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

class RenderLayoutStateWrapper {
  struct TextBoxTrim {
    let trimFirstFormattedLine: Bool
    let propagatedTextBoxEdge: TextEdge
  }

  struct LineClamp {
    let maximumLines: UInt64
    let shouldDiscardOverflow: Bool
  }

  struct LegacyLineClamp {
    let maximumLineCount: UInt64
    var currentLineCount: UInt64
    var clampedContentLogicalHeight: LayoutUnit?
    var clampedRenderer: RenderBlockFlowWrapper?
  }

  init(p: UnsafeMutableRawPointer) {
    self.p = p
  }

  func isPaginated() -> Bool {
    return wk_interop.RenderLayoutState_isPaginated(p)
  }

  // The page logical offset is the object's offset from the top of the page in the page progression
  // direction (so an x-offset in vertical text and a y-offset for horizontal text).
  func pageLogicalOffset(child: RenderBoxWrapper, childLogicalOffset: LayoutUnit) -> LayoutUnit {
    return LayoutUnit.fromRawValue(
      value: wk_interop.RenderLayoutState_pageLogicalOffset(
        p, wkRenderObject(child), childLogicalOffset.rawValue())
    )
  }

  func pageLogicalHeight() -> LayoutUnit {
    return LayoutUnit.fromRawValue(value: wk_interop.RenderLayoutState_pageLogicalHeight(p))
  }

  func pageLogicalHeightChanged() -> Bool {
    return wk_interop.RenderLayoutState_pageLogicalHeightChanged(p)
  }

  func lineGrid() -> RenderBlockFlowWrapper? {
    if let raw = wk_interop.RenderLayoutState_lineGrid(p) {
      return createRenderObjectWrapperOrNative(raw) as! RenderBlockFlowWrapper?
    }
    return nil
  }

  func lineGridOffset() -> LayoutSizeWrapper {
    let offset = wk_interop.RenderLayoutState_lineGridOffset(p)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: offset.width),
      height: LayoutUnit.fromRawValue(value: offset.height))
  }

  func lineGridPaginationOrigin() -> LayoutSizeWrapper {
    let origin = wk_interop.RenderLayoutState_lineGridPaginationOrigin(p)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: origin.width),
      height: LayoutUnit.fromRawValue(value: origin.height))
  }

  func paintOffset() -> LayoutSizeWrapper {
    let offset = wk_interop.RenderLayoutState_paintOffset(p)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: offset.width),
      height: LayoutUnit.fromRawValue(value: offset.height))
  }

  func layoutOffset() -> LayoutSizeWrapper {
    let offset = wk_interop.RenderLayoutState_layoutOffset(p)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: offset.width),
      height: LayoutUnit.fromRawValue(value: offset.height))
  }

  func pageOffset() -> LayoutSizeWrapper {
    let offset = wk_interop.RenderLayoutState_pageOffset(p)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: offset.width),
      height: LayoutUnit.fromRawValue(value: offset.height))
  }

  func needsBlockDirectionLocationSetBeforeLayout() -> Bool {
    return wk_interop.RenderLayoutState_needsBlockDirectionLocationSetBeforeLayout(p)
  }

  func renderer() -> RenderElementWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func clipRect() -> LayoutRectWrapper {
    return convertLayoutRect(wk_interop.RenderLayoutState_clipRect(p))
  }

  func isClipped() -> Bool { return wk_interop.RenderLayoutState_isClipped(p) }

  func setLineClamp(_ lineClamp: LineClamp?) {
    let lineClampRaw = OptionalLineClampRaw(
      maximumLines: lineClamp?.maximumLines ?? 0,
      shouldDiscardOverflow: lineClamp?.shouldDiscardOverflow ?? false, isValid: lineClamp != nil)
    wk_interop.RenderLayoutState_setLineClamp(p, lineClampRaw)
  }

  func lineClamp() -> LineClamp? {
    let raw = wk_interop.RenderLayoutState_lineClamp(p)
    if !raw.isValid {
      return nil
    }
    return LineClamp(
      maximumLines: raw.maximumLines, shouldDiscardOverflow: raw.shouldDiscardOverflow)
  }

  func setLegacyLineClamp(legacyLineClamp: LegacyLineClamp?) {
    let raw = OptionalLegacyLineClampRaw(
      maximumLineCount: legacyLineClamp?.maximumLineCount ?? 0,
      currentLineCount: legacyLineClamp?.currentLineCount ?? 0,
      clampedContentLogicalHeight: legacyLineClamp?.clampedContentLogicalHeight?.rawValue() ?? 0,
      hasClampedContentLogicalHeight: legacyLineClamp?.clampedContentLogicalHeight != nil,
      clampedRenderer: UnsafeRawPointer(wkRenderObject(legacyLineClamp?.clampedRenderer)),
      isValid: legacyLineClamp != nil)
    wk_interop.RenderLayoutState_setLegacyLineClamp(p, raw)
  }

  func legacyLineClamp() -> LegacyLineClamp? {
    let raw = wk_interop.RenderLayoutState_legacyLineClamp(p)
    if !raw.isValid {
      return nil
    }
    return LegacyLineClamp(
      maximumLineCount: raw.maximumLineCount, currentLineCount: raw.currentLineCount,
      clampedContentLogicalHeight: raw.hasClampedContentLogicalHeight
        ? LayoutUnit.fromRawValue(value: raw.clampedContentLogicalHeight) : nil,
      clampedRenderer: raw.clampedRenderer != nil
        ? createRenderObjectWrapperOrNative(UnsafeMutableRawPointer(mutating: raw.clampedRenderer!))
          as? RenderBlockFlowWrapper : nil)
  }

  func textBoxTrim() -> TextBoxTrim? {
    let raw = wk_interop.RenderLayoutState_textBoxTrim(p)
    if !raw.isValid {
      return nil
    }
    let propagatedTextBoxEdge = TextEdge(
      over: TextEdgeType(rawValue: raw.propagatedTextBoxEdge.over)!,
      under: TextEdgeType(rawValue: raw.propagatedTextBoxEdge.under)!
    )
    return TextBoxTrim(
      trimFirstFormattedLine: raw.trimFirstFormattedLine,
      propagatedTextBoxEdge: propagatedTextBoxEdge)
  }

  func setTextBoxTrim(_ textBoxTrim: TextBoxTrim?) {
    if textBoxTrim != nil {
      // TODO(asuhan): handle case when lastFormattedLineRoot is not null.
      wk_interop.RenderLayoutState_setTextBoxTrim(
        p,
        OptionalTextBoxTrimRaw(
          trimFirstFormattedLine: textBoxTrim!.trimFirstFormattedLine,
          propagatedTextBoxEdge: TextEdgeRaw(
            over: textBoxTrim!.propagatedTextBoxEdge.over.rawValue,
            under: textBoxTrim!.propagatedTextBoxEdge.under.rawValue), isValid: true))
      return
    }
    wk_interop.RenderLayoutState_setTextBoxTrim(
      p,
      OptionalTextBoxTrimRaw(
        trimFirstFormattedLine: false, propagatedTextBoxEdge: TextEdgeRaw(over: 0, under: 0),
        isValid: false))
  }

  func hasTextBoxTrimStart() -> Bool {
    return wk_interop.RenderLayoutState_hasTextBoxTrimStart(p)
  }

  func hasTextBoxTrimEnd(candidate: RenderBlockFlowWrapper) -> Bool {
    return wk_interop.RenderLayoutState_hasTextBoxTrimEnd(p, wkRenderObject(candidate))
  }

  func pushBlockStartTrimming(blockStartTrimming: Bool) {
    wk_interop.RenderLayoutState_pushBlockStartTrimming(p, blockStartTrimming)
  }

  func blockStartTrimming() -> Bool? {
    let raw = wk_interop.RenderLayoutState_blockStartTrimming(p)
    if !raw.is_valid {
      return nil
    }
    return raw.value
  }

  func popBlockStartTrimming() { wk_interop.RenderLayoutState_popBlockStartTrimming(p) }

  private var p: UnsafeMutableRawPointer
}

func use(_ x: borrowing LayoutStateMaintainer) {}

// Stack-based class to assist with LayoutState push/pop
class LayoutStateMaintainer {
  init(
    root: RenderBoxWrapper, offset: LayoutSizeWrapper, disablePaintOffsetCache: Bool,
    pageHeight: LayoutUnit = LayoutUnit(value: UInt64(0)), pageHeightChanged: Bool = false
  ) {
    context = root.view().frameView().layoutContext()
    paintOffsetCacheIsDisabled = disablePaintOffsetCache
    didPushLayoutState = context.pushLayoutState(
      renderer: root, offset: offset, pageHeight: pageHeight, pageHeightChanged: pageHeightChanged)
    if didPushLayoutState && paintOffsetCacheIsDisabled {
      context.disablePaintOffsetCache()
    }
  }

  deinit {
    if !didPushLayoutState {
      return
    }
    context.popLayoutState()
    if paintOffsetCacheIsDisabled {
      context.enablePaintOffsetCache()
    }
  }

  private let context: LocalFrameViewLayoutContextWrapper
  private var paintOffsetCacheIsDisabled = false
  private var didPushLayoutState = false
}

func use(_ x: borrowing LayoutStateDisabler) {}

struct LayoutStateDisabler: ~Copyable {
  init(context: LocalFrameViewLayoutContextWrapper) {
    self.context = context
    context.disablePaintOffsetCache()
  }

  deinit {
    context.enablePaintOffsetCache()
  }

  private let context: LocalFrameViewLayoutContextWrapper
}
