/*
 * Copyright (C) 2025 Apple Inc. All rights reserved.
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
 * THIS SOFTWARE IS PROVIDED BY APPLE INC. AND ITS CONTRIBUTORS ``AS IS''
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO,
 * THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL APPLE INC. OR ITS CONTRIBUTORS
 * BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF
 * THE POSSIBILITY OF SUCH DAMAGE.
 */

import wk_interop

internal func convert_constraints(constraintsCPtr: UnsafeRawPointer) -> ConstraintsForInlineContent
{
  let logicalLeft = LayoutUnit.fromRawValue(
    value: wk_interop.ConstraintsForInlineContent_horizontal_logicalLeft(
      constraintsCPtr))
  let logicalWidth = LayoutUnit.fromRawValue(
    value: wk_interop.ConstraintsForInlineContent_horizontal_logicalWidth(
      constraintsCPtr))
  let logicalTop = LayoutUnit.fromRawValue(
    value: wk_interop.ConstraintsForInlineContent_logicalTop(constraintsCPtr))
  let visualLeft = LayoutUnit.fromRawValue(
    value: wk_interop.ConstraintsForInlineContent_visualLeft(constraintsCPtr))
  let baseTypeFlags = ConstraintsForInFlowContent.BaseTypeFlag(
    rawValue: wk_interop.ConstraintsForInlineContent_baseTypeFlags(constraintsCPtr))
  let horizontal = HorizontalConstraints(logicalLeft: logicalLeft, logicalWidth: logicalWidth)
  let genericContraints = ConstraintsForInFlowContent(
    horizontal: horizontal,
    logicalTop: logicalTop)
  return ConstraintsForInlineContent(
    genericContraints: genericContraints, visualLeft: visualLeft, baseTypeFlags: baseTypeFlags)
}

func convert_box_geometry_horizontal_edges(raw: wk_interop.BoxGeometryHorizontalEdgesRaw)
  -> BoxGeometry.HorizontalEdges
{
  return BoxGeometry.HorizontalEdges(
    start: LayoutUnit.fromRawValue(value: raw.start),
    end: LayoutUnit.fromRawValue(value: raw.end))
}

func convert_box_geometry_vertical_edges(raw: wk_interop.BoxGeometryVerticalEdgesRaw)
  -> BoxGeometry.VerticalEdges
{
  return BoxGeometry.VerticalEdges(
    before: LayoutUnit.fromRawValue(value: raw.before),
    after: LayoutUnit.fromRawValue(value: raw.after))
}

func convert_box_geometry_edges(raw: wk_interop.BoxGeometryEdgesRaw) -> BoxGeometry.Edges {
  return BoxGeometry.Edges(
    horizontal: convert_box_geometry_horizontal_edges(raw: raw.horizontal),
    vertical: convert_box_geometry_vertical_edges(raw: raw.vertical))
}

func convert_box_geometry(raw: wk_interop.BoxGeometryRaw) -> BoxGeometry {
  let box = BoxGeometry()
  box.p = raw.orig_ptr
  box.padding = convert_box_geometry_edges(raw: raw.padding)
  box.verticalSpaceForScrollbar = LayoutUnit.fromRawValue(value: raw.vertical_space_for_scrollbar)
  box.horizontalSpaceForScrollbar = LayoutUnit.fromRawValue(
    value: raw.horizontal_space_for_scrollbar)
  return box
}

func convert_placed_floats_item(raw: wk_interop.PlacedFloatsItemRaw) -> PlacedFloats.Item {
  var layoutBox: BoxWrapper? = nil
  if let p = raw.layout_box {
    layoutBox = BoxWrapper()
    layoutBox!.p = p
  }
  var shape: ShapeWrapper? = nil
  if let layoutBox = layoutBox {
    shape = layoutBox.shape()
  }
  var item = PlacedFloats.Item(
    position: PlacedFloats.Item.Position(rawValue: raw.position)!,
    absoluteBoxGeometry: convert_box_geometry(raw: raw.absolute_box_geometry),
    localTopLeft: LayoutPointWrapper(),
    shape: shape)
  item.placedByLine = raw.placed_by_line_is_valid ? raw.placed_by_line : nil
  item.m_layoutBox = layoutBox
  return item
}

func convert_placed_floats(raw: PlacedFloatsRaw) -> PlacedFloats {
  let root_raw_ptr = raw.block_formatting_context_root
  let style = convert_render_style(p: Box_style(root_raw_ptr))
  let blockFormattingContextRoot = ElementBoxWrapper(wrapperStyle: style)
  blockFormattingContextRoot.p = root_raw_ptr
  let placedFloats = PlacedFloats(blockFormattingContextRoot: blockFormattingContextRoot)
  for i in 0..<raw.inline_items_count {
    placedFloats.list.append(convert_placed_floats_item(raw: raw.inline_items[Int(i)]))
  }
  return placedFloats
}

func convert_line_clamp_raw(raw: LineClampRaw) -> BlockLayoutState.LineClamp? {
  if !raw.isValid {
    return nil
  }
  return BlockLayoutState.LineClamp(
    maximumLines: raw.maximumLines,
    shouldDiscardOverflow: raw.shouldDiscardOverflow, isLegacy: raw.isLegacy)
}

@_cdecl("InlineFormattingContext_layout")
public func InlineFormattingContext_layout(
  inlineFormattingContextCPtr: UnsafeMutableRawPointer,
  constraintsCPtr: UnsafeRawPointer,
  lineDamageCPtr: UnsafeMutableRawPointer?,
  nestedListedMarkersCArr: UnsafePointer<UnsafeRawPointer?>?,
  nestedListMarkerOffsetsCArr: UnsafeRawPointer?,
  nestedListMarkersCount: UInt64,
  placedFloatsRaw: PlacedFloatsRaw,
  lineClampRaw: LineClampRaw,
  layoutResultCPtr: UnsafeMutableRawPointer
) {
  let rootLayoutBoxC = InlineFormattingContext_root(inlineFormattingContextCPtr)
  let style = convert_render_style(p: Box_style(rootLayoutBoxC))
  let rootLayoutBox = ElementBoxWrapper(wrapperStyle: style)
  rootLayoutBox.p = rootLayoutBoxC
  let layoutStateC = InlineFormattingContext_globalLayoutState(inlineFormattingContextCPtr)
  let layoutState = LayoutStateWrapper(p: layoutStateC)
  let parentBlockLayoutState = BlockLayoutState(
    placedFloats: convert_placed_floats(raw: placedFloatsRaw),
    lineClamp: convert_line_clamp_raw(raw: lineClampRaw))
  let inlineFormattingContext = InlineFormattingContext(
    rootBlockContainer: rootLayoutBox, globalLayoutState: layoutState,
    parentBlockLayoutState: parentBlockLayoutState)
  var nestedListMarkerOffsets: [UInt: LayoutUnit] = [:]
  for idx in 0..<nestedListMarkersCount {
    let key = CPtrToInt(CPtrArrElement(nestedListedMarkersCArr, idx))
    let rawOffset = I32ArrElement(nestedListMarkerOffsetsCArr, idx)
    nestedListMarkerOffsets.updateValue(LayoutUnit.fromRawValue(value: rawOffset), forKey: key)
  }
  inlineFormattingContext.layoutState().setNestedListMarkerOffsets(
    nestedListMarkerOffsets: nestedListMarkerOffsets)
  var lineDamage: InlineDamageWrapper? =
    lineDamageCPtr != nil ? InlineDamageWrapper(p: lineDamageCPtr!) : nil
  let constraints = convert_constraints(constraintsCPtr: constraintsCPtr)
  let inlineLayoutResult = inlineFormattingContext.layout(
    constraints: constraints, lineDamage: &lineDamage)
  for line in inlineLayoutResult.displayContent.lines {
    let line_box_rect = wk_interop.FloatRect_new(
      line.lineBoxRect.x(), line.lineBoxRect.y(), line.lineBoxRect.width(),
      line.lineBoxRect.height())
    defer { wk_interop.FloatRect_destroy(line_box_rect) }
    let line_box_logical_rect = wk_interop.FloatRect_new(
      line.lineBoxLogicalRect.x(), line.lineBoxLogicalRect.y(), line.lineBoxLogicalRect.width(),
      line.lineBoxLogicalRect.height())
    defer { wk_interop.FloatRect_destroy(line_box_logical_rect) }
    let scrollable_overflow = wk_interop.FloatRect_new(
      line.scrollableOverflow.x(), line.scrollableOverflow.y(), line.scrollableOverflow.width(),
      line.scrollableOverflow.height())
    defer { wk_interop.FloatRect_destroy(scrollable_overflow) }
    let content_overflow = wk_interop.FloatRect_new(
      line.contentOverflow.x(), line.contentOverflow.y(), line.contentOverflow.width(),
      line.contentOverflow.height())
    defer { wk_interop.FloatRect_destroy(content_overflow) }
    let ink_overflow = wk_interop.FloatRect_new(
      line.inkOverflow.x(), line.inkOverflow.y(), line.inkOverflow.width(),
      line.inkOverflow.height())
    defer { wk_interop.FloatRect_destroy(ink_overflow) }
    let enclosing_logical_top_and_bottom = wk_interop.EnclosingTopAndBottom_new(
      line.enclosingLogicalTopAndBottom.top, line.enclosingLogicalTopAndBottom.bottom)
    defer { wk_interop.EnclosingTopAndBottom_destroy(enclosing_logical_top_and_bottom) }
    var ellipsisC: UnsafeRawPointer? = nil
    defer { if ellipsisC != nil { wk_interop.Ellipsis_destroy(ellipsisC!) } }
    if let ellipsis = line.ellipsis {
      ellipsisC = wk_interop.Ellipsis_new(
        ellipsis.type.rawValue, ellipsis.visualRect.x(),
        ellipsis.visualRect.y(), ellipsis.visualRect.width(),
        ellipsis.visualRect.height(), ellipsis.text.p!)
    }
    let lineC = wk_interop.InlineDisplayLine_new(
      0,  // first_box_index
      0,  // box_count
      line_box_rect,
      line_box_logical_rect,
      scrollable_overflow,
      content_overflow,
      ink_overflow,
      enclosing_logical_top_and_bottom,
      line.alignmentBaseline,
      line.contentLogicalLeft,
      line.contentLogicalLeftIgnoringInlineDirection,
      line.contentLogicalWidth,
      line.baselineType.rawValue,
      line.isLeftToRightDirection,
      line.isHorizontal,
      line.isFirstAfterPageBreak,
      line.isFullyTruncatedInBlockDirection,
      line.hasContentAfterEllipsisBox,
      ellipsisC
    )
    wk_interop.InlineLayoutResult_displayContent_addLine(layoutResultCPtr, lineC)
  }
  for box in inlineLayoutResult.displayContent.boxes {
    let unflipped_visual_rect = wk_interop.FloatRect_new(
      box.unflippedVisualRect.x(), box.unflippedVisualRect.y(), box.unflippedVisualRect.width(),
      box.unflippedVisualRect.height())
    defer { wk_interop.FloatRect_destroy(unflipped_visual_rect) }
    let ink_overflow = wk_interop.FloatRect_new(
      box.inkOverflow.x(), box.inkOverflow.y(), box.inkOverflow.width(), box.inkOverflow.height())
    defer { wk_interop.FloatRect_destroy(ink_overflow) }
    let expansion = box.expansion()
    let expansionC = wk_interop.Expansion_new(
      expansion.behavior.left.rawValue, expansion.behavior.right.rawValue,
      expansion.horizontalExpansion)
    defer { Expansion_destroy(expansionC) }
    let text =
      box.isTextOrSoftLineBreak()
      ? wk_interop.Text_new(
        UInt64(box.text().start), UInt64(box.text().length),
        box.text().m_partiallyVisibleContentLength,
        box.text().hasPartiallyVisibleContentLength, box.text().m_originalContent.p,
        wk_interop.String_new_copy(box.text().adjustedContentToRender.p),
        box.text().hasHyphen) : nil
    var positionWithinInlineLevelBox = InlineDisplay.Box.PositionWithinInlineLevelBox()
    if box.isFirstForLayoutBox {
      positionWithinInlineLevelBox = positionWithinInlineLevelBox.union(
        InlineDisplay.Box.PositionWithinInlineLevelBox.First)
    }
    if box.isLastForLayoutBox {
      positionWithinInlineLevelBox = positionWithinInlineLevelBox.union(
        InlineDisplay.Box.PositionWithinInlineLevelBox.Last)
    }
    let boxC = wk_interop.InlineDisplayBox_new(
      box.layoutBox.p,
      unflipped_visual_rect,
      ink_overflow,
      UInt64(box.lineIndex),
      expansionC,
      box.bidiLevel.rawValue,
      box.type.rawValue,
      box.hasContent,
      positionWithinInlineLevelBox.rawValue,
      box.isFullyTruncated,
      text
    )
    defer { wk_interop.InlineDisplayBox_destroy(boxC) }
    wk_interop.InlineLayoutResult_displayContent_addBox(layoutResultCPtr, boxC)
  }
  wk_interop.InlineLayoutResult_setRange(layoutResultCPtr, inlineLayoutResult.range.rawValue)
  wk_interop.InlineFormattingContext_setClearGapAfterLastLine(
    inlineFormattingContextCPtr,
    inlineFormattingContext.layoutState().clearGapAfterLastLine)
}

@_cdecl("LineLayout_layout")
public func LineLayout_layout(
  inlineFormattingContextCPtr: UnsafeMutableRawPointer,
  constraintsCPtr: UnsafeRawPointer,
  lineDamageCPtr: UnsafeMutableRawPointer?,
  nestedListedMarkersCArr: UnsafePointer<UnsafeRawPointer?>?,
  nestedListMarkerOffsetsCArr: UnsafeRawPointer?,
  nestedListMarkersCount: UInt64,
  placedFloatsRaw: PlacedFloatsRaw,
  lineClampRaw: LineClampRaw,
  layoutResultCPtr: UnsafeMutableRawPointer,
  lineLayoutRootFlowCPtr: UnsafeMutableRawPointer,
  isPartialLayout: Bool,
  intrusiveInitialLetterLogicalBottomRaw: OptionalIntRaw
) -> LayoutRectRaw {
  let lineLayout = LayoutIntegration.LineLayout(
    flow: RenderBlockFlowWrapper(p: lineLayoutRootFlowCPtr))
  lineLayout.blockFormattingState.placedFloats = convert_placed_floats(raw: placedFloatsRaw)
  let rootLayoutBoxC = InlineFormattingContext_root(inlineFormattingContextCPtr)
  let style = convert_render_style(p: Box_style(rootLayoutBoxC))
  let rootLayoutBox = ElementBoxWrapper(wrapperStyle: style)
  rootLayoutBox.p = rootLayoutBoxC
  let layoutStateC = InlineFormattingContext_globalLayoutState(inlineFormattingContextCPtr)
  let layoutState = LayoutStateWrapper(p: layoutStateC)
  let parentBlockLayoutState = BlockLayoutState(
    placedFloats: convert_placed_floats(raw: placedFloatsRaw),
    lineClamp: convert_line_clamp_raw(raw: lineClampRaw),
    textBoxTrim: BlockLayoutState.TextBoxTrim(),  // TODO(asuhan): pass this correctly
    textBoxEdge: TextEdge(),  // TODO(asuhan): pass this correctly
    intrusiveInitialLetterLogicalBottom: intrusiveInitialLetterLogicalBottomRaw.is_valid
      ? LayoutUnit.fromRawValue(value: intrusiveInitialLetterLogicalBottomRaw.value)
      : nil)
  let inlineFormattingContext = InlineFormattingContext(
    rootBlockContainer: rootLayoutBox, globalLayoutState: layoutState,
    parentBlockLayoutState: parentBlockLayoutState)
  var nestedListMarkerOffsets: [UInt: LayoutUnit] = [:]
  for idx in 0..<nestedListMarkersCount {
    let key = CPtrToInt(CPtrArrElement(nestedListedMarkersCArr, idx))
    let rawOffset = I32ArrElement(nestedListMarkerOffsetsCArr, idx)
    nestedListMarkerOffsets.updateValue(LayoutUnit.fromRawValue(value: rawOffset), forKey: key)
  }
  inlineFormattingContext.layoutState().setNestedListMarkerOffsets(
    nestedListMarkerOffsets: nestedListMarkerOffsets)
  var lineDamage: InlineDamageWrapper? =
    lineDamageCPtr != nil ? InlineDamageWrapper(p: lineDamageCPtr!) : nil
  let constraints = convert_constraints(constraintsCPtr: constraintsCPtr)
  lineLayout.inlineContentConstraints = constraints
  let layoutResult = inlineFormattingContext.layout(
    constraints: constraints, lineDamage: &lineDamage)
  let repaintRect = LayoutRectWrapper(
    r: lineLayout.constructContent(
      inlineLayoutState: inlineFormattingContext.layoutState(), layoutResult: layoutResult))

  let adjustments = lineLayout.adjustContentForPagination(
    blockLayoutState: parentBlockLayoutState, isPartialLayout: isPartialLayout)

  lineLayout.updateRenderTreePositions(
    lineAdjustments: adjustments, inlineLayoutState: inlineFormattingContext.layoutState())

  for line in layoutResult.displayContent.lines {
    let line_box_rect = wk_interop.FloatRect_new(
      line.lineBoxRect.x(), line.lineBoxRect.y(), line.lineBoxRect.width(),
      line.lineBoxRect.height())
    defer { wk_interop.FloatRect_destroy(line_box_rect) }
    let line_box_logical_rect = wk_interop.FloatRect_new(
      line.lineBoxLogicalRect.x(), line.lineBoxLogicalRect.y(), line.lineBoxLogicalRect.width(),
      line.lineBoxLogicalRect.height())
    defer { wk_interop.FloatRect_destroy(line_box_logical_rect) }
    let scrollable_overflow = wk_interop.FloatRect_new(
      line.scrollableOverflow.x(), line.scrollableOverflow.y(), line.scrollableOverflow.width(),
      line.scrollableOverflow.height())
    defer { wk_interop.FloatRect_destroy(scrollable_overflow) }
    let content_overflow = wk_interop.FloatRect_new(
      line.contentOverflow.x(), line.contentOverflow.y(), line.contentOverflow.width(),
      line.contentOverflow.height())
    defer { wk_interop.FloatRect_destroy(content_overflow) }
    let ink_overflow = wk_interop.FloatRect_new(
      line.inkOverflow.x(), line.inkOverflow.y(), line.inkOverflow.width(),
      line.inkOverflow.height())
    defer { wk_interop.FloatRect_destroy(ink_overflow) }
    let enclosing_logical_top_and_bottom = wk_interop.EnclosingTopAndBottom_new(
      line.enclosingLogicalTopAndBottom.top, line.enclosingLogicalTopAndBottom.bottom)
    defer { wk_interop.EnclosingTopAndBottom_destroy(enclosing_logical_top_and_bottom) }
    var ellipsisC: UnsafeRawPointer? = nil
    defer { if ellipsisC != nil { wk_interop.Ellipsis_destroy(ellipsisC!) } }
    if let ellipsis = line.ellipsis {
      ellipsisC = wk_interop.Ellipsis_new(
        ellipsis.type.rawValue, ellipsis.visualRect.x(),
        ellipsis.visualRect.y(), ellipsis.visualRect.width(),
        ellipsis.visualRect.height(), ellipsis.text.p!)
    }
    let lineC = wk_interop.InlineDisplayLine_new(
      0,  // first_box_index
      0,  // box_count
      line_box_rect,
      line_box_logical_rect,
      scrollable_overflow,
      content_overflow,
      ink_overflow,
      enclosing_logical_top_and_bottom,
      line.alignmentBaseline,
      line.contentLogicalLeft,
      line.contentLogicalLeftIgnoringInlineDirection,
      line.contentLogicalWidth,
      line.baselineType.rawValue,
      line.isLeftToRightDirection,
      line.isHorizontal,
      line.isFirstAfterPageBreak,
      line.isFullyTruncatedInBlockDirection,
      line.hasContentAfterEllipsisBox,
      ellipsisC
    )
    wk_interop.InlineLayoutResult_displayContent_addLine(layoutResultCPtr, lineC)
  }
  for box in layoutResult.displayContent.boxes {
    let unflipped_visual_rect = wk_interop.FloatRect_new(
      box.unflippedVisualRect.x(), box.unflippedVisualRect.y(), box.unflippedVisualRect.width(),
      box.unflippedVisualRect.height())
    defer { wk_interop.FloatRect_destroy(unflipped_visual_rect) }
    let ink_overflow = wk_interop.FloatRect_new(
      box.inkOverflow.x(), box.inkOverflow.y(), box.inkOverflow.width(), box.inkOverflow.height())
    defer { wk_interop.FloatRect_destroy(ink_overflow) }
    let expansion = box.expansion()
    let expansionC = wk_interop.Expansion_new(
      expansion.behavior.left.rawValue, expansion.behavior.right.rawValue,
      expansion.horizontalExpansion)
    defer { Expansion_destroy(expansionC) }
    let text =
      box.isTextOrSoftLineBreak()
      ? wk_interop.Text_new(
        UInt64(box.text().start), UInt64(box.text().length),
        box.text().m_partiallyVisibleContentLength,
        box.text().hasPartiallyVisibleContentLength, box.text().m_originalContent.p,
        wk_interop.String_new_copy(box.text().adjustedContentToRender.p),
        box.text().hasHyphen) : nil
    var positionWithinInlineLevelBox = InlineDisplay.Box.PositionWithinInlineLevelBox()
    if box.isFirstForLayoutBox {
      positionWithinInlineLevelBox = positionWithinInlineLevelBox.union(
        InlineDisplay.Box.PositionWithinInlineLevelBox.First)
    }
    if box.isLastForLayoutBox {
      positionWithinInlineLevelBox = positionWithinInlineLevelBox.union(
        InlineDisplay.Box.PositionWithinInlineLevelBox.Last)
    }
    let boxC = wk_interop.InlineDisplayBox_new(
      box.layoutBox.p,
      unflipped_visual_rect,
      ink_overflow,
      UInt64(box.lineIndex),
      expansionC,
      box.bidiLevel.rawValue,
      box.type.rawValue,
      box.hasContent,
      positionWithinInlineLevelBox.rawValue,
      box.isFullyTruncated,
      text
    )
    defer { wk_interop.InlineDisplayBox_destroy(boxC) }
    wk_interop.InlineLayoutResult_displayContent_addBox(layoutResultCPtr, boxC)
  }
  wk_interop.InlineLayoutResult_setRange(layoutResultCPtr, layoutResult.range.rawValue)
  wk_interop.InlineFormattingContext_setClearGapAfterLastLine(
    inlineFormattingContextCPtr,
    inlineFormattingContext.layoutState().clearGapAfterLastLine)
  return LayoutRectRaw(
    x: repaintRect.x().rawValue(), y: repaintRect.y().rawValue(),
    width: repaintRect.width().rawValue(),
    height: repaintRect.height().rawValue())
}

// TODO(asuhan): support multiple LineLayout instances
var globalLineLayout: LayoutIntegration.LineLayout? = nil

@_cdecl("LineLayoutScion_create")
func LineLayoutScion_create(flow: UnsafeMutableRawPointer) -> UInt64 {
  globalLineLayout = LayoutIntegration.LineLayout(flow: RenderBlockFlowWrapper(p: flow))
  return 0
}

@_cdecl("LineLayoutScion_updateFormattingContexGeometries")
func LineLayoutScion_updateFormattingContexGeometries(
  handle: UInt64, rawAvailableLogicalWidth: Int32
) {
  globalLineLayout!.updateFormattingContexGeometries(
    availableLogicalWidth: LayoutUnit.fromRawValue(value: rawAvailableLogicalWidth))
}

@_cdecl("LineLayoutScion_collectOverflow")
func LineLayoutScion_collectOverflow(handle: UInt64) {
  globalLineLayout!.collectOverflow()
}

@_cdecl("LineLayoutScion_layout")
func LineLayoutScion_layout(handle: UInt64) -> OptionalLayoutRectRaw {
  if let layoutResultRect = globalLineLayout!.layout() {
    return OptionalLayoutRectRaw(
      rect: LayoutRectRaw(
        x: layoutResultRect.x().rawValue(), y: layoutResultRect.y().rawValue(),
        width: layoutResultRect.width().rawValue(), height: layoutResultRect.height().rawValue()),
      is_valid: true)
  }
  return OptionalLayoutRectRaw(
    rect: LayoutRectRaw(x: 0, y: 0, width: 0, height: 0), is_valid: false)
}

@_cdecl("LineLayoutScion_contentBoxLogicalHeightRaw")
func LineLayoutScion_contentBoxLogicalHeightRaw(handle: UInt64) -> Int32 {
  let height = globalLineLayout!.contentBoxLogicalHeight()
  return height.rawValue()
}

@_cdecl("LineLayoutScion_lineCount")
func LineLayoutScion_lineCount(handle: UInt64) -> UInt64 {
  return globalLineLayout!.lineCount()
}

@_cdecl("LineLayoutScion_hasDetachedContent")
func LineLayoutScion_hasDetachedContent(handle: UInt64) -> Bool {
  return globalLineLayout!.hasDetachedContent()
}

func convertLayoutPointRaw(_ point: LayoutPointRaw) -> LayoutPointWrapper {
  return LayoutPointWrapper(
    x: LayoutUnit.fromRawValue(value: point.x),
    y: LayoutUnit.fromRawValue(value: point.y))
}

@_cdecl("LineLayoutScion_paint")
func LineLayoutScion_paint(
  handle: UInt64, paintInfoRaw: UnsafeMutableRawPointer, paintInfoRawVal: PaintInfoRaw,
  paintOffset: LayoutPointRaw,
  layerRendererRaw: UnsafeMutableRawPointer?
) {
  let paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let paintOffset = convertLayoutPointRaw(paintOffset)
  let layerRenderer = layerRendererRaw != nil ? RenderInlineWrapper(p: layerRendererRaw!) : nil
  globalLineLayout!.paint(
    paintInfo: paintInfo, paintOffset: paintOffset, layerRenderer: layerRenderer)
}

@_cdecl("RepaintRegionAccumulator_create")
func RepaintRegionAccumulator_create(_ viewRaw: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer
{
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let repaintRegionAccumulator = RenderViewWrapper.RepaintRegionAccumulator(view)
  let unmanaged = Unmanaged.passRetained(repaintRegionAccumulator)
  return unmanaged.toOpaque()
}

@_cdecl("RepaintRegionAccumulator_destroy")
func RepaintRegionAccumulator_destroy(_ repaintRegionAccumulatorRaw: UnsafeMutableRawPointer) {
  let repaintRegionAccumulator = Unmanaged<RenderViewWrapper.RepaintRegionAccumulator>.fromOpaque(
    repaintRegionAccumulatorRaw
  ).takeUnretainedValue()
  repaintRegionAccumulator.destroy()
}

@_cdecl("RenderViewScion_create")
func RenderViewScion_create(_ documentRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let document = Document(documentRaw)
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderView = RenderViewWrapper(document, style)
  let unmanaged = Unmanaged.passUnretained(renderView)
  return unmanaged.toOpaque()
}

@_cdecl("RenderBlockFlowScion_create")
func RenderBlockFlowScion_create(
  _ typeRaw: UInt8, _ element: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer,
  _ flagsRaw: UInt8
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  assert(typeRaw == 0)
  let renderBlockFlow = RenderBlockFlowWrapper(
    type: .BlockFlow, element: createElementWrapper(element),
    style: style, flags: RenderObjectWrapper.BlockFlowFlag(rawValue: flagsRaw))
  let unmanaged = Unmanaged.passRetained(renderBlockFlow)
  return unmanaged.toOpaque()
}

@_cdecl("RenderBlockFlowScion_createFromDocument")
func RenderBlockFlowScion_createFromDocument(
  _ typeRaw: UInt8, _ document: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer,
  _ flagsRaw: UInt8
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  assert(typeRaw == 0)
  let renderBlockFlow = RenderBlockFlowWrapper(
    type: .BlockFlow, document: Document(document),
    style: style, flags: RenderObjectWrapper.BlockFlowFlag(rawValue: flagsRaw))
  let unmanaged = Unmanaged.passRetained(renderBlockFlow)
  return unmanaged.toOpaque()
}

@_cdecl("RenderTextScion_create")
func RenderTextScion_create(
  _ typeRaw: UInt8, _ textNode: UnsafeMutableRawPointer, _ text: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  assert(typeRaw == 39)
  let renderText = RenderTextWrapper(
    type: .Text, textNode: TextWrapper(p: textNode),
    text: StringWrapper(p: wk_interop.String_new_copy(text), owner: true))
  let unmanaged = Unmanaged.passRetained(renderText)
  return unmanaged.toOpaque()
}

func convertLayoutRect(_ raw: LayoutRectRaw) -> LayoutRectWrapper {
  return LayoutRectWrapper(
    x: LayoutUnit.fromRawValue(value: raw.x), y: LayoutUnit.fromRawValue(value: raw.y),
    width: LayoutUnit.fromRawValue(value: raw.width),
    height: LayoutUnit.fromRawValue(value: raw.height))
}

func convertLayoutRect(_ r: LayoutRectWrapper) -> LayoutRectRaw {
  return LayoutRectRaw(
    x: r.x().rawValue(), y: r.y().rawValue(), width: r.width().rawValue(),
    height: r.height().rawValue())
}

private func convertRepaintRects(_ raw: RepaintRectsRaw) -> RenderObjectWrapper.RepaintRects {
  return RenderObjectWrapper.RepaintRects(
    rect: convertLayoutRect(raw.clippedOverflowRect),
    outlineBounds: raw.outlineBoundsRect.is_valid
      ? convertLayoutRect(raw.outlineBoundsRect.rect) : nil)
}

private func convertRepaintRects(_ rects: RenderObjectWrapper.RepaintRects) -> RepaintRectsRaw {
  let clippedOverflowRect = convertLayoutRect(rects.clippedOverflowRect)
  let emptyRect = LayoutRectRaw(x: 0, y: 0, width: 0, height: 0)
  let outlineBoundsRect = OptionalLayoutRectRaw(
    rect: rects.outlineBoundsRect != nil ? convertLayoutRect(rects.outlineBoundsRect!) : emptyRect,
    is_valid: rects.outlineBoundsRect != nil)
  return RepaintRectsRaw(
    clippedOverflowRect: clippedOverflowRect, outlineBoundsRect: outlineBoundsRect)
}

private func convertVisibleRectContext(_ raw: VisibleRectContextRaw)
  -> RenderObjectWrapper.VisibleRectContext
{
  var context = RenderObjectWrapper.VisibleRectContext(
    hasPositionFixedDescendant: raw.hasPositionFixedDescendant,
    dirtyRectIsFlipped: raw.dirtyRectIsFlipped,
    RenderObjectWrapper.VisibleRectContextOption(rawValue: raw.options))
  context.descendantNeedsEnclosingIntRect = raw.descendantNeedsEnclosingIntRect
  return context
}

private func computeVisibleRectsInContainerImpl<T: RenderObjectWrapper>(
  _ renderer: T, _ rectsRaw: RepaintRectsRaw, _ containerRaw: UnsafeRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> OptionalRepaintRectsRaw {
  let rects = convertRepaintRects(rectsRaw)
  let container =
    containerRaw != nil
    ? Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(containerRaw!).takeUnretainedValue() : nil
  let context = convertVisibleRectContext(contextRaw)
  if let repaintRects = renderer.computeVisibleRectsInContainer(rects, container, context) {
    return OptionalRepaintRectsRaw(rects: convertRepaintRects(repaintRects), is_valid: true)
  }
  let emptyRect = LayoutRectRaw(x: 0, y: 0, width: 0, height: 0)
  let emptyRepaintRects = RepaintRectsRaw(
    clippedOverflowRect: emptyRect,
    outlineBoundsRect: OptionalLayoutRectRaw(rect: emptyRect, is_valid: false))
  return OptionalRepaintRectsRaw(rects: emptyRepaintRects, is_valid: false)
}

@_cdecl("RenderViewScion_computeVisibleRectsInContainer")
func RenderViewScion_computeVisibleRectsInContainer(
  _ viewRaw: UnsafeRawPointer, _ rectsRaw: RepaintRectsRaw, _ containerRaw: UnsafeRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> OptionalRepaintRectsRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return computeVisibleRectsInContainerImpl(view, rectsRaw, containerRaw, contextRaw)
}

@_cdecl("RenderViewScion_selection")
func RenderViewScion_selection(_ viewRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.selection().interop()
}

@_cdecl("RenderViewScion_printing")
func RenderViewScion_printing(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.printing()
}

@_cdecl("RenderViewScion_updateHitTestResult")
func RenderViewScion_updateHitTestResult(
  _ viewRaw: UnsafeMutableRawPointer, _ resultRaw: UnsafeMutablePointer<HitTestResultRaw>,
  _ pointRaw: LayoutPointRaw
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  var result = convertHitTestResult(resultRaw.pointee)
  view.updateHitTestResult(result: &result, point: convertLayoutPointRaw(pointRaw))
  resultRaw.pointee.innerNode = result.innerNode()?.p
  resultRaw.pointee.innerNonSharedNode = result.innerNonSharedNode()?.p
  resultRaw.pointee.localPoint = convertLayoutPoint(result.localPoint)
}

@_cdecl("RenderViewScion_pageOrViewLogicalHeight")
func RenderViewScion_pageOrViewLogicalHeight(_ viewRaw: UnsafeRawPointer) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.pageOrViewLogicalHeight().rawValue()
}

@_cdecl("RenderViewScion_requiresLayer")
func RenderViewScion_requiresLayer(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.requiresLayer()
}

@_cdecl("RenderViewScion_isChildAllowed")
func RenderViewScion_isChildAllowed(
  _ viewRaw: UnsafeRawPointer, _ childRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let style = convert_render_style(p: styleRaw)
  return view.isChildAllowed(RenderObjectWrapper(p: childRaw), style)
}

@_cdecl("RenderViewScion_layout")
func RenderViewScion_layout(_ viewRaw: UnsafeRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.layout()
}

@_cdecl("RenderViewScion_updateLogicalWidth")
func RenderViewScion_updateLogicalWidth(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.updateLogicalWidth()
}

@_cdecl("RenderViewScion_computeLogicalHeight")
func RenderViewScion_computeLogicalHeight(
  _ viewRaw: UnsafeRawPointer, _ logicalHeightRaw: Int32, _ logicalTopRaw: Int32
) -> LogicalExtentComputedValuesRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let e = view.computeLogicalHeight(
    logicalHeight: LayoutUnit.fromRawValue(value: logicalHeightRaw),
    logicalTop: LayoutUnit.fromRawValue(value: logicalTopRaw))
  return LogicalExtentComputedValuesRaw(
    extent: e.extent.rawValue(), position: e.extent.rawValue(),
    margins: ComputedMarginValuesRaw(
      before: e.margins.before.rawValue(), after: e.margins.after.rawValue(),
      start: e.margins.start.rawValue(), end: e.margins.end.rawValue()))
}

@_cdecl("RenderViewScion_availableLogicalHeight")
func RenderViewScion_availableLogicalHeight(
  _ viewRaw: UnsafeMutableRawPointer, _ includeMarginBorderPadding: Bool
) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let availableLogicalHeight = view.availableLogicalHeight(
    heightType:
      includeMarginBorderPadding ? .IncludeMarginBorderPadding : .ExcludeMarginBorderPadding)
  return availableLogicalHeight.rawValue()
}

@_cdecl("RenderViewScion_viewHeight")
func RenderViewScion_viewHeight(_ viewRaw: UnsafeRawPointer) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.viewHeight()
}

@_cdecl("RenderViewScion_viewWidth")
func RenderViewScion_viewWidth(_ viewRaw: UnsafeRawPointer) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.viewWidth()
}

@_cdecl("RenderViewScion_viewLogicalWidth")
func RenderViewScion_viewLogicalWidth(_ viewRaw: UnsafeRawPointer) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.viewLogicalWidth()
}

@_cdecl("RenderViewScion_viewLogicalHeight")
func RenderViewScion_viewLogicalHeight(_ viewRaw: UnsafeRawPointer) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.viewLogicalHeight()
}

@_cdecl("RenderViewScion_clientLogicalWidthForFixedPosition")
func RenderViewScion_clientLogicalWidthForFixedPosition(_ viewRaw: UnsafeRawPointer) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.clientLogicalWidthForFixedPosition().rawValue()
}

@_cdecl("RenderViewScion_clientLogicalHeightForFixedPosition")
func RenderViewScion_clientLogicalHeightForFixedPosition(_ viewRaw: UnsafeRawPointer) -> Int32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.clientLogicalHeightForFixedPosition().rawValue()
}

@_cdecl("RenderViewScion_frameView")
func RenderViewScion_frameView(_ viewRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.frameView().pInterop!
}

@_cdecl("RenderViewScion_initialContainingBlock")
func RenderViewScion_initialContainingBlock(_ viewRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.initialContainingBlock().p!
}

@_cdecl("RenderViewScion_layoutState")
func RenderViewScion_layoutState(_ viewRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.layoutState().p!
}

@_cdecl("RenderViewScion_needsRepaintHackAfterCompositingLayerUpdateForDebugOverlaysOnly")
func RenderViewScion_needsRepaintHackAfterCompositingLayerUpdateForDebugOverlaysOnly(
  _ viewRaw: UnsafeRawPointer
) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.needsRepaintHackAfterCompositingLayerUpdateForDebugOverlaysOnly()
}

@_cdecl("RenderViewScion_updateQuirksMode")
func RenderViewScion_updateQuirksMode(_ viewRaw: UnsafeRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.updateQuirksMode()
}

@_cdecl("RenderViewScion_needsEventRegionUpdateForNonCompositedFrame")
func RenderViewScion_needsEventRegionUpdateForNonCompositedFrame(_ viewRaw: UnsafeRawPointer)
  -> Bool
{
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.needsEventRegionUpdateForNonCompositedFrame()
}

@_cdecl("RenderViewScion_setNeedsEventRegionUpdateForNonCompositedFrame")
func RenderViewScion_setNeedsEventRegionUpdateForNonCompositedFrame(
  _ viewRaw: UnsafeMutableRawPointer, _ value: Bool
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.setNeedsEventRegionUpdateForNonCompositedFrame(value)
}

@_cdecl("RenderViewScion_repaintRootContents")
func RenderViewScion_repaintRootContents(_ viewRaw: UnsafeRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.repaintRootContents()
}

@_cdecl("RenderViewScion_repaintViewRectangle")
func RenderViewScion_repaintViewRectangle(_ viewRaw: UnsafeRawPointer, _ repaintRect: LayoutRectRaw)
{
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.repaintViewRectangle(convertLayoutRect(repaintRect))
}

@_cdecl("RenderViewScion_repaintViewAndCompositedLayers")
func RenderViewScion_repaintViewAndCompositedLayers(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.repaintViewAndCompositedLayers()
}

@_cdecl("RenderViewScion_paint")
func RenderViewScion_paint(
  _ viewRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ paintOffset: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.paint(paintInfo: &paintInfo, paintOffset: convertLayoutPointRaw(paintOffset))
}

@_cdecl("RenderViewScion_rendererForRootBackground")
func RenderViewScion_rendererForRootBackground(_ viewRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return wkRenderObject(view.rendererForRootBackground())
}

@_cdecl("RenderViewScion_printRect")
func RenderViewScion_printRect(_ viewRaw: UnsafeRawPointer) -> IntRectRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let r = view.printRect()
  return IntRectRaw(
    location: IntPointRaw(x: r.location.x, y: r.location.y),
    size: IntSizeRaw(width: r.size.width, height: r.size.height))
}

@_cdecl("RenderViewScion_unscaledDocumentRect")
func RenderViewScion_unscaledDocumentRect(_ viewRaw: UnsafeRawPointer) -> IntRectRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let rect = view.unscaledDocumentRect()
  return IntRectRaw(
    location: IntPointRaw(x: rect.location.x, y: rect.location.y),
    size: IntSizeRaw(width: rect.size.width, height: rect.size.height))
}

@_cdecl("RenderViewScion_unextendedBackgroundRect")
func RenderViewScion_unextendedBackgroundRect(_ viewRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return convertLayoutRect(view.unextendedBackgroundRect())
}

@_cdecl("RenderViewScion_backgroundRect")
func RenderViewScion_backgroundRect(_ viewRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return convertLayoutRect(view.backgroundRect())
}

@_cdecl("RenderViewScion_documentRect")
func RenderViewScion_documentRect(_ viewRaw: UnsafeRawPointer) -> IntRectRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let rect = view.documentRect()
  return IntRectRaw(
    location: IntPointRaw(x: rect.location.x, y: rect.location.y),
    size: IntSizeRaw(width: rect.size.width, height: rect.size.height))
}

@_cdecl("RenderViewScion_rootElementShouldPaintBaseBackground")
func RenderViewScion_rootElementShouldPaintBaseBackground(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.rootElementShouldPaintBaseBackground()
}

@_cdecl("RenderViewScion_shouldPaintBaseBackground")
func RenderViewScion_shouldPaintBaseBackground(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.shouldPaintBaseBackground()
}

@_cdecl("RenderViewScion_hasQuotesNeedingUpdate")
func RenderViewScion_hasQuotesNeedingUpdate(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.hasQuotesNeedingUpdate()
}

@_cdecl("RenderViewScion_sizeForCSSDefaultViewportUnits")
func RenderViewScion_sizeForCSSDefaultViewportUnits(_ viewRaw: UnsafeRawPointer) -> FloatSizeRaw {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let size = view.sizeForCSSDefaultViewportUnits()
  return FloatSizeRaw(width: size.width, height: size.height)
}

@_cdecl("RenderViewScion_setHasQuotesNeedingUpdate")
func RenderViewScion_setHasQuotesNeedingUpdate(_ viewRaw: UnsafeMutableRawPointer, _ b: Bool) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.setHasQuotesNeedingUpdate(b)
}

@_cdecl("RenderViewScion_addCounterNeedingUpdate")
func RenderViewScion_addCounterNeedingUpdate(
  _ viewRaw: UnsafeMutableRawPointer, _ renderer: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.addCounterNeedingUpdate(RenderCounter(p: renderer))
}

@_cdecl("RenderViewScion_takeCountersNeedingUpdate")
func RenderViewScion_takeCountersNeedingUpdate(
  _ viewRaw: UnsafeMutableRawPointer, _ setRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let counters = view.takeCountersNeedingUpdate()
  for counter in counters {
    RenderCounterSet_add(setRaw, counter.id())
  }
}

@_cdecl("RenderViewScion_incrementRendersWithOutline")
func RenderViewScion_incrementRendersWithOutline(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.incrementRendersWithOutline()
}

@_cdecl("RenderViewScion_decrementRendersWithOutline")
func RenderViewScion_decrementRendersWithOutline(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.decrementRendersWithOutline()
}

@_cdecl("RenderViewScion_imageQualityRendererWillBeDestroyed")
func RenderViewScion_imageQualityRendererWillBeDestroyed(
  _ viewRaw: UnsafeMutableRawPointer, _ rendererRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let renderer = createRenderObjectWrapperOrNative(rendererRaw) as! RenderBoxModelObjectWrapper
  view.imageQualityController().rendererWillBeDestroyed(renderer)
}

@_cdecl("RenderViewScion_hasRenderersWithOutline")
func RenderViewScion_hasRenderersWithOutline(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.hasRenderersWithOutline()
}

@_cdecl("RenderViewScion_hasSoftwareFilters")
func RenderViewScion_hasSoftwareFilters(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.hasSoftwareFilters()
}

@_cdecl("RenderViewScion_rendererCount")
func RenderViewScion_rendererCount(_ viewRaw: UnsafeRawPointer) -> UInt64 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.rendererCount()
}

@_cdecl("RenderViewScion_didCreateRenderer")
func RenderViewScion_didCreateRenderer(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.didCreateRenderer()
}

@_cdecl("RenderViewScion_didDestroyRenderer")
func RenderViewScion_didDestroyRenderer(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.didDestroyRenderer()
}

func convertIntRect(_ r: IntRectRaw) -> IntRect {
  return IntRect(x: r.location.x, y: r.location.y, width: r.size.width, height: r.size.height)
}

@_cdecl("RenderViewScion_updateVisibleViewportRect")
func RenderViewScion_updateVisibleViewportRect(
  _ viewRaw: UnsafeRawPointer, _ visibleRectRaw: IntRectRaw
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.updateVisibleViewportRect(convertIntRect(visibleRectRaw))
}

@_cdecl("RenderViewScion_resumePausedImageAnimationsIfNeeded")
func RenderViewScion_resumePausedImageAnimationsIfNeeded(
  _ viewRaw: UnsafeRawPointer, _ visibleRectRaw: IntRectRaw
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.resumePausedImageAnimationsIfNeeded(convertIntRect(visibleRectRaw))
}

@_cdecl("RenderViewScion_layerChildrenChangedDuringStyleChange")
func RenderViewScion_layerChildrenChangedDuringStyleChange(
  _ viewRaw: UnsafeMutableRawPointer, _ layerRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let layer = RenderLayerWrapper(p: layerRaw)
  view.layerChildrenChangedDuringStyleChange(layer)
}

@_cdecl("RenderViewScion_takeStyleChangeLayerTreeMutationRoot")
func RenderViewScion_takeStyleChangeLayerTreeMutationRoot(_ viewRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  guard let root = view.takeStyleChangeLayerTreeMutationRoot() else { return nil }
  assert(!root.isNativeImpl())
  return root.layerId()
}

@_cdecl("RenderViewScion_viewTransitionRoot")
func RenderViewScion_viewTransitionRoot(_ viewRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  guard let root = view.viewTransitionRoot() else { return nil }
  assert(!root.isNativeImpl())
  return root.id()
}

@_cdecl("RenderViewScion_styleDidChange")
func RenderViewScion_styleDidChange(
  _ viewRaw: UnsafeMutableRawPointer, _ diffRaw: UInt8, _ oldStyleRaw: UnsafeRawPointer?
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let oldStyle = oldStyleRaw != nil ? convert_render_style(p: oldStyleRaw!) : nil
  view.styleDidChange(diff: StyleDifference(rawValue: diffRaw)!, oldStyle: oldStyle)
}

private func mapLocalToContainerImpl<T: RenderObjectWrapper>(
  _ renderer: T, _ ancestorContainerRaw: UnsafeMutableRawPointer?,
  _ transformStateRaw: UnsafeMutableRawPointer, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) {
  let ancestorContainer =
    ancestorContainerRaw != nil
    ? createRenderObjectWrapperOrNative(ancestorContainerRaw!) as! RenderLayerModelObjectWrapper?
    : nil
  let transformState = TransformState(transformStateRaw)
  let mode = MapCoordinatesMode(rawValue: modeRaw)
  var wasFixedCopy = wasFixed?.pointee
  renderer.mapLocalToContainer(ancestorContainer, transformState, mode, &wasFixedCopy)
}

@_cdecl("RenderViewScion_mapLocalToContainer")
func RenderViewScion_mapLocalToContainer(
  _ viewRaw: UnsafeRawPointer, _ ancestorContainerRaw: UnsafeMutableRawPointer?,
  _ transformStateRaw: UnsafeMutableRawPointer, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  mapLocalToContainerImpl(view, ancestorContainerRaw, transformStateRaw, modeRaw, wasFixed)
}

private func pushMappingToContainerImpl<T: RenderObjectWrapper>(
  _ renderer: T, _ ancestorToStopAtRaw: UnsafeRawPointer?, _ geometryMapRaw: UnsafeMutableRawPointer
) -> UnsafeRawPointer? {
  let ancestorToStopAt =
    ancestorToStopAtRaw != nil
    ? Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(ancestorToStopAtRaw!)
      .takeUnretainedValue()
    : nil
  if let renderObject = renderer.pushMappingToContainer(
    ancestorToStopAt, RenderGeometryMap(geometryMapRaw))
  {
    return UnsafeRawPointer(wkRenderObject(renderObject))
  }
  return nil
}

@_cdecl("RenderViewScion_pushMappingToContainer")
func RenderViewScion_pushMappingToContainer(
  _ viewRaw: UnsafeRawPointer, _ ancestorToStopAtRaw: UnsafeRawPointer?,
  _ geometryMapRaw: UnsafeMutableRawPointer
) -> UnsafeRawPointer? {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return pushMappingToContainerImpl(view, ancestorToStopAtRaw, geometryMapRaw)
}

private func mapAbsoluteToLocalPointImpl<T: RenderObjectWrapper>(
  _ renderer: T, _ modeRaw: UInt8, _ transformStateRaw: UnsafeMutableRawPointer
) {
  let transformState = TransformState(transformStateRaw)
  let mode = MapCoordinatesMode(rawValue: modeRaw)
  renderer.mapAbsoluteToLocalPoint(mode, transformState)
}

@_cdecl("RenderViewScion_mapAbsoluteToLocalPoint")
func RenderViewScion_mapAbsoluteToLocalPoint(
  _ viewRaw: UnsafeRawPointer, _ modeRaw: UInt8, _ transformStateRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  mapAbsoluteToLocalPointImpl(view, modeRaw, transformStateRaw)
}

@_cdecl("RenderViewScion_requiresColumns")
func RenderViewScion_requiresColumns(_ viewRaw: UnsafeRawPointer, _ desiredColumnCount: Int32)
  -> Bool
{
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.requiresColumns(desiredColumnCount: desiredColumnCount)
}

@_cdecl("RenderViewScion_computeColumnCountAndWidth")
func RenderViewScion_computeColumnCountAndWidth(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.computeColumnCountAndWidth()
}

@_cdecl("RenderViewScion_updateInitialContainingBlockSize")
func RenderViewScion_updateInitialContainingBlockSize(_ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.updateInitialContainingBlockSize()
}

@_cdecl("RenderViewScion_shouldUsePrintingLayout")
func RenderViewScion_shouldUsePrintingLayout(_ viewRaw: UnsafeRawPointer) -> Bool {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  return view.shouldUsePrintingLayout()
}

@_cdecl("RenderViewScion_registerBoxWithScrollSnapPositions")
func RenderViewScion_registerBoxWithScrollSnapPositions(
  _ viewRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.registerBoxWithScrollSnapPositions(
    createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper)
}

@_cdecl("RenderViewScion_unregisterBoxWithScrollSnapPositions")
func RenderViewScion_unregisterBoxWithScrollSnapPositions(
  _ viewRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.unregisterBoxWithScrollSnapPositions(
    createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper)
}

@_cdecl("RenderViewScion_registerContainerQueryBox")
func RenderViewScion_registerContainerQueryBox(
  _ viewRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.registerContainerQueryBox(createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper)
}

@_cdecl("RenderViewScion_unregisterContainerQueryBox")
func RenderViewScion_unregisterContainerQueryBox(
  _ viewRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.unregisterContainerQueryBox(createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper)
}

@_cdecl("RenderViewScion_boxesWithScrollSnapPositions")
func RenderViewScion_boxesWithScrollSnapPositions(
  _ viewRaw: UnsafeRawPointer, _ setRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  for box in view.boxesWithScrollSnapPositions() {
    RenderBoxSet_add(setRaw, wkRenderObject(box))
  }
}

@_cdecl("RenderViewScion_containerQueryBoxes")
func RenderViewScion_containerQueryBoxes(
  _ viewRaw: UnsafeRawPointer, _ setRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  for box in view.containerQueryBoxes() {
    RenderBoxSet_add(setRaw, wkRenderObject(box))
  }
}

@_cdecl("RenderViewScion_setWk")
func RenderViewScion_setWk(_ wk: UnsafeMutableRawPointer, _ viewRaw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  view.setWk(wk)
}

@_cdecl("RenderBlockFlowScion_setWk")
func RenderBlockFlowScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ blockFlowRaw: UnsafeMutableRawPointer
) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  blockFlow.setWk(wk)
}

@_cdecl("RenderTextScion_setWk")
func RenderTextScion_setWk(_ wk: UnsafeMutableRawPointer, _ textRaw: UnsafeMutableRawPointer) {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  text.setWk(wk)
}

@_cdecl("RenderLayerModelObjectNative_layer")
func RenderLayerModelObjectNative_layer(_ layerModelObjectRaw: UnsafeMutableRawPointer)
  -> UnsafeMutableRawPointer?
{
  let layerModelObject = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(layerModelObjectRaw)
    .takeUnretainedValue()
  assert(layerModelObject.isNativeImpl())
  guard let layer = layerModelObject.layer() else { return nil }
  assert(!layer.isNativeImpl())
  return layer.layerId()
}

@_cdecl("RenderLayerModelObjectScion_hasSelfPaintingLayer")
func RenderLayerModelObjectScion_hasSelfPaintingLayer(
  _ layerModelObjectRaw: UnsafeMutableRawPointer
) -> Bool {
  let layerModelObject = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(layerModelObjectRaw)
    .takeUnretainedValue()
  return layerModelObject.hasSelfPaintingLayer()
}

@_cdecl("RenderLayerModelObjectScion_shouldPlaceVerticalScrollbarOnLeft")
func RenderLayerModelObjectScion_shouldPlaceVerticalScrollbarOnLeft(
  _ layerModelObjectRaw: UnsafeMutableRawPointer
) -> Bool {
  let layerModelObject = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(layerModelObjectRaw)
    .takeUnretainedValue()
  return layerModelObject.shouldPlaceVerticalScrollbarOnLeftForLayerModelObject()
}

@_cdecl("RenderObjectScion_parent")
func RenderObjectScion_parent(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.parent())
}

@_cdecl("RenderObjectScion_layoutBox")
func RenderObjectScion_layoutBox(_ objectRaw: UnsafeMutableRawPointer) -> UnsafeRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.layoutBox()?.p
}

@_cdecl("RenderObjectScion_setLayoutBox")
func RenderObjectScion_setLayoutBox(
  _ objectRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setLayoutBox(RenderObjectWrapper.createLayoutBoxWrapper(boxRaw))
}

@_cdecl("RenderObjectScion_clearLayoutBox")
func RenderObjectScion_clearLayoutBox(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.clearLayoutBox()
}

@_cdecl("RenderObjectScion_previousSibling")
func RenderObjectScion_previousSibling(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.previousSibling())
}

@_cdecl("RenderObjectScion_nextSibling")
func RenderObjectScion_nextSibling(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.nextSibling())
}

@_cdecl("RenderObjectScion_firstChildSlow")
func RenderObjectScion_firstChildSlow(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.firstChildSlow())
}

@_cdecl("RenderObjectScion_lastChildSlow")
func RenderObjectScion_lastChildSlow(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.lastChildSlow())
}

@_cdecl("RenderObjectScion_setPreviousSibling")
func RenderObjectScion_setPreviousSibling(
  _ objectRaw: UnsafeMutableRawPointer, _ previousRaw: UnsafeMutableRawPointer?
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let previous = previousRaw != nil ? createRenderObjectWrapperOrNative(previousRaw!) : nil
  object.setPreviousSibling(previous: previous)
}

@_cdecl("RenderObjectScion_setNextSibling")
func RenderObjectScion_setNextSibling(
  _ objectRaw: UnsafeMutableRawPointer, _ nextRaw: UnsafeMutableRawPointer?
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let next = nextRaw != nil ? createRenderObjectWrapperOrNative(nextRaw!) : nil
  object.setNextSibling(next: next)
}

@_cdecl("RenderObjectScion_nextInPreOrder")
func RenderObjectScion_nextInPreOrder(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.nextInPreOrder())
}

@_cdecl("RenderObjectScion_nextInPreOrderStayWithin")
func RenderObjectScion_nextInPreOrderStayWithin(
  _ objectRaw: UnsafeRawPointer, stayWithin: UnsafeMutableRawPointer?
)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var stayWithinWrapper: RenderObjectWrapper? = nil
  if let stayWithin {
    stayWithinWrapper = createRenderObjectWrapperOrNative(stayWithin)
  }
  return wkRenderObject(object.nextInPreOrder(stayWithin: stayWithinWrapper))
}

@_cdecl("RenderObjectScion_previousInPreOrder")
func RenderObjectScion_previousInPreOrder(_ objectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.previousInPreOrder())
}

@_cdecl("RenderObjectScion_previousInPreOrderStayWithin")
func RenderObjectScion_previousInPreOrderStayWithin(
  _ objectRaw: UnsafeRawPointer, stayWithin: UnsafeMutableRawPointer?
) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var stayWithinWrapper: RenderObjectWrapper? = nil
  if let stayWithin {
    stayWithinWrapper = createRenderObjectWrapperOrNative(stayWithin)
  }
  return wkRenderObject(object.previousInPreOrder(stayWithin: stayWithinWrapper))
}

@_cdecl("RenderObjectScion_nextInPreOrderAfterChildren")
func RenderObjectScion_nextInPreOrderAfterChildren(_ objectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.nextInPreOrderAfterChildren())
}

@_cdecl("RenderObjectScion_firstNonAnonymousAncestor")
func RenderObjectScion_firstNonAnonymousAncestor(_ objectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.firstNonAnonymousAncestor())
}

@_cdecl("RenderObjectScion_enclosingLayer")
func RenderObjectScion_enclosingLayer(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  guard let layer = object.enclosingLayer() else { return nil }
  assert(!layer.isNativeImpl())
  return layer.layerId()
}

@_cdecl("RenderObjectScion_useDarkAppearance")
func RenderObjectScion_useDarkAppearance(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.useDarkAppearance()
}

@_cdecl("RenderObjectScion_enclosingBox")
func RenderObjectScion_enclosingBox(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.enclosingBox())
}

@_cdecl("RenderObjectScion_enclosingScrollableContainer")
func RenderObjectScion_enclosingScrollableContainer(_ objectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.enclosingScrollableContainer())
}

@_cdecl("RenderObjectScion_wasSkippedDuringLastLayoutDueToContentVisibility")
func RenderObjectScion_wasSkippedDuringLastLayoutDueToContentVisibility(
  _ objectRaw: UnsafeRawPointer, _ wasSkippedRaw: UnsafeMutablePointer<Bool>
) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  guard let wasSkipped = object.wasSkippedDuringLastLayoutDueToContentVisibility() else {
    return false
  }
  wasSkippedRaw.pointee = wasSkipped
  return true
}

@_cdecl("RenderObjectScion_shouldUseTransformFromContainer")
func RenderObjectScion_shouldUseTransformFromContainer(
  _ objectRaw: UnsafeRawPointer, _ containerRaw: UnsafeMutableRawPointer?
) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let container = containerRaw != nil ? createRenderObjectWrapperOrNative(containerRaw!) : nil
  return object.shouldUseTransformFromContainer(container)
}

@_cdecl("RenderObjectScion_enclosingFragmentedFlow")
func RenderObjectScion_enclosingFragmentedFlow(_ objectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.enclosingFragmentedFlow())
}

@_cdecl("RenderObjectScion_canHaveGeneratedChildren")
func RenderObjectScion_canHaveGeneratedChildren(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.canHaveGeneratedChildren()
}

@_cdecl("RenderButtonScion_canHaveGeneratedChildren")
func RenderButtonScion_canHaveGeneratedChildren(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderButtonWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.canHaveGeneratedChildren()
}

@_cdecl("RenderObjectScion_isPseudoElement")
func RenderObjectScion_isPseudoElement(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isPseudoElement()
}

@_cdecl("RenderObjectScion_isRenderElement")
func RenderObjectScion_isRenderElement(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderElement()
}

@_cdecl("RenderObjectScion_isRenderReplaced")
func RenderObjectScion_isRenderReplaced(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderReplaced()
}

@_cdecl("RenderObjectScion_isRenderBoxModelObject")
func RenderObjectScion_isRenderBoxModelObject(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderBoxModelObject()
}

@_cdecl("RenderObjectScion_isRenderBlock")
func RenderObjectScion_isRenderBlock(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderBlock()
}

@_cdecl("RenderObjectScion_isRenderBlockFlow")
func RenderObjectScion_isRenderBlockFlow(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderBlockFlow()
}

@_cdecl("RenderObjectScion_isRenderInline")
func RenderObjectScion_isRenderInline(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderInline()
}

@_cdecl("RenderObjectScion_isRenderLayerModelObject")
func RenderObjectScion_isRenderLayerModelObject(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderLayerModelObject()
}

@_cdecl("RenderObjectScion_isRenderQuote")
func RenderObjectScion_isRenderQuote(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderQuote()
}

@_cdecl("RenderObjectScion_isRenderDetailsMarker")
func RenderObjectScion_isRenderDetailsMarker(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderDetailsMarker()
}

@_cdecl("RenderObjectScion_isRenderEmbeddedObject")
func RenderObjectScion_isRenderEmbeddedObject(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderEmbeddedObject()
}

@_cdecl("RenderObjectScion_isFieldset")
func RenderObjectScion_isFieldset(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isFieldset()
}

@_cdecl("RenderObjectScion_isRenderFileUploadControl")
func RenderObjectScion_isRenderFileUploadControl(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderFileUploadControl()
}

@_cdecl("RenderObjectScion_isRenderFrameSet")
func RenderObjectScion_isRenderFrameSet(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderFrameSet()
}

@_cdecl("RenderObjectScion_isRenderListBox")
func RenderObjectScion_isRenderListBox(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderListBox()
}

@_cdecl("RenderObjectScion_isRenderListItem")
func RenderObjectScion_isRenderListItem(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderListItem()
}

@_cdecl("RenderObjectScion_isRenderListMarker")
func RenderObjectScion_isRenderListMarker(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderListMarker()
}

@_cdecl("RenderObjectScion_isRenderMedia")
func RenderObjectScion_isRenderMedia(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderMedia()
}

@_cdecl("RenderObjectScion_isRenderMenuList")
func RenderObjectScion_isRenderMenuList(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderMenuList()
}

@_cdecl("RenderObjectScion_isRenderMeter")
func RenderObjectScion_isRenderMeter(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderMeter()
}

@_cdecl("RenderObjectScion_isRenderButton")
func RenderObjectScion_isRenderButton(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderButton()
}

@_cdecl("RenderObjectScion_isRenderIFrame")
func RenderObjectScion_isRenderIFrame(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderIFrame()
}

@_cdecl("RenderObjectScion_isRenderImage")
func RenderObjectScion_isRenderImage(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderImage()
}

@_cdecl("RenderObjectScion_isRenderTextFragment")
func RenderObjectScion_isRenderTextFragment(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTextFragment()
}

@_cdecl("RenderObjectScion_isRenderReplica")
func RenderObjectScion_isRenderReplica(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderReplica()
}

@_cdecl("RenderObjectScion_isRenderTable")
func RenderObjectScion_isRenderTable(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTable()
}

@_cdecl("RenderObjectScion_isRenderTableCell")
func RenderObjectScion_isRenderTableCell(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTableCell()
}

@_cdecl("RenderObjectScion_isRenderTableCol")
func RenderObjectScion_isRenderTableCol(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTableCol()
}

@_cdecl("RenderObjectScion_isRenderTableCaption")
func RenderObjectScion_isRenderTableCaption(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTableCaption()
}

@_cdecl("RenderObjectScion_isRenderTableSection")
func RenderObjectScion_isRenderTableSection(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTableSection()
}

@_cdecl("RenderObjectScion_isRenderTextControl")
func RenderObjectScion_isRenderTextControl(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTextControl()
}

@_cdecl("RenderObjectScion_isRenderTextControlMultiLine")
func RenderObjectScion_isRenderTextControlMultiLine(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTextControlMultiLine()
}

@_cdecl("RenderObjectScion_isRenderTextControlSingleLine")
func RenderObjectScion_isRenderTextControlSingleLine(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTextControlSingleLine()
}

@_cdecl("RenderObjectScion_isRenderSearchField")
func RenderObjectScion_isRenderSearchField(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSearchField()
}

@_cdecl("RenderObjectScion_isRenderTextControlInnerBlock")
func RenderObjectScion_isRenderTextControlInnerBlock(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTextControlInnerBlock()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGResourceFilterPrimitive")
func RenderObjectScion_isLegacyRenderSVGResourceFilterPrimitive(_ objectRaw: UnsafeRawPointer)
  -> Bool
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGResourceFilterPrimitive()
}

@_cdecl("RenderObjectScion_isRenderSVGShape")
func RenderObjectScion_isRenderSVGShape(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGShape()
}

@_cdecl("RenderObjectScion_isRenderVideo")
func RenderObjectScion_isRenderVideo(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderVideo()
}

@_cdecl("RenderObjectScion_isRenderViewTransitionCapture")
func RenderObjectScion_isRenderViewTransitionCapture(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderViewTransitionCapture()
}

@_cdecl("RenderObjectScion_isRenderWidget")
func RenderObjectScion_isRenderWidget(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderWidget()
}

@_cdecl("RenderObjectScion_isRenderHTMLCanvas")
func RenderObjectScion_isRenderHTMLCanvas(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderHTMLCanvas()
}

@_cdecl("RenderObjectScion_isRenderGrid")
func RenderObjectScion_isRenderGrid(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderGrid()
}

@_cdecl("RenderObjectScion_isRenderMultiColumnSpannerPlaceholder")
func RenderObjectScion_isRenderMultiColumnSpannerPlaceholder(_ objectRaw: UnsafeRawPointer) -> Bool
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderMultiColumnSpannerPlaceholder()
}

@_cdecl("RenderObjectScion_isRenderMultiColumnFlow")
func RenderObjectScion_isRenderMultiColumnFlow(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderMultiColumnFlow()
}

@_cdecl("RenderObjectScion_isRenderScrollbarPart")
func RenderObjectScion_isRenderScrollbarPart(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderScrollbarPart()
}

@_cdecl("RenderObjectScion_isDocumentElementRenderer")
func RenderObjectScion_isDocumentElementRenderer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isDocumentElementRenderer()
}

@_cdecl("RenderObjectScion_isBody")
func RenderObjectScion_isBody(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isBody()
}

@_cdecl("RenderObjectScion_isHR")
func RenderObjectScion_isHR(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isHR()
}

@_cdecl("RenderObjectScion_beingDestroyed")
func RenderObjectScion_beingDestroyed(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.beingDestroyed()
}

@_cdecl("RenderObjectScion_hasRareData")
func RenderObjectScion_hasRareData(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasRareData()
}

@_cdecl("RenderObjectScion_isAnonymousForPercentageResolution")
func RenderObjectScion_isAnonymousForPercentageResolution(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isAnonymousForPercentageResolution()
}

@_cdecl("RenderObjectScion_isRenderTextOrLineBreak")
func RenderObjectScion_isRenderTextOrLineBreak(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTextOrLineBreak()
}

@_cdecl("RenderObjectScion_setIsExcludedFromNormalLayout")
func RenderObjectScion_setIsExcludedFromNormalLayout(
  _ objectRaw: UnsafeMutableRawPointer, _ excluded: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setIsExcludedFromNormalLayout(excluded: excluded)
}

@_cdecl("RenderObjectScion_isLegend")
func RenderObjectScion_isLegend(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegend()
}

@_cdecl("RenderObjectScion_isHTMLMarquee")
func RenderObjectScion_isHTMLMarquee(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isHTMLMarquee()
}

@_cdecl("RenderObjectScion_isTablePart")
func RenderObjectScion_isTablePart(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isTablePart()
}

@_cdecl("RenderObjectScion_isBeforeContent")
func RenderObjectScion_isBeforeContent(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isBeforeContent()
}

@_cdecl("RenderObjectScion_isBeforeOrAfterContent")
func RenderObjectScion_isBeforeOrAfterContent(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isBeforeOrAfterContent()
}

@_cdecl("RenderObjectScion_getTransformFromContainer")
func RenderObjectScion_getTransformFromContainer(
  _ objectRaw: UnsafeRawPointer, _ offsetInContainer: LayoutSizeRaw,
  _ transformRaw: UnsafeMutableRawPointer
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let offset = LayoutSizeWrapper(
    width: LayoutUnit.fromRawValue(value: offsetInContainer.width),
    height: LayoutUnit.fromRawValue(value: offsetInContainer.height))
  let transform = TransformationMatrix(transformRaw, false)
  transform.makeIdentity()
  transform.multiply(mat: object.getTransformFromContainer(offset))
}

@_cdecl("RenderObjectScion_isAfterContent")
func RenderObjectScion_isAfterContent(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isAfterContent()
}

@_cdecl("RenderObjectScion_everHadLayout")
func RenderObjectScion_everHadLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.everHadLayout()
}

@_cdecl("RenderObjectScion_childrenInline")
func RenderObjectScion_childrenInline(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.childrenInline()
}

@_cdecl("RenderObjectScion_setChildrenInline")
func RenderObjectScion_setChildrenInline(_ objectRaw: UnsafeMutableRawPointer, _ b: Bool) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setChildrenInline(b: b)
}

@_cdecl("RenderObjectScion_setFragmentedFlowState")
func RenderObjectScion_setFragmentedFlowState(_ objectRaw: UnsafeRawPointer, _ insideFlow: Bool) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setFragmentedFlowState(insideFlow ? .InsideFlow : .NotInsideFlow)
}

@_cdecl("RenderObjectScion_setFragmentedFlowStateIncludingDescendants")
func RenderObjectScion_setFragmentedFlowStateIncludingDescendants(
  _ objectRaw: UnsafeRawPointer, _ insideFlow: Bool, _ skipDescendentFragmentedFlow: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setFragmentedFlowStateIncludingDescendants(
    state: insideFlow ? .InsideFlow : .NotInsideFlow,
    skipDescendentFragmentedFlow: skipDescendentFragmentedFlow ? .Yes : .No)
}

@_cdecl("RenderObjectScion_setHasOutlineAutoAncestor")
func RenderObjectScion_setHasOutlineAutoAncestor(
  _ objectRaw: UnsafeRawPointer, _ hasOutlineAutoAncestor: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setHasOutlineAutoAncestor(hasOutlineAutoAncestor: hasOutlineAutoAncestor)
}

@_cdecl("RenderObjectScion_fragmentedFlowState")
func RenderObjectScion_fragmentedFlowState(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.fragmentedFlowState() == .InsideFlow
}

@_cdecl("RenderObjectScion_isRenderMathMLFenced")
func RenderObjectScion_isRenderMathMLFenced(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderMathMLFenced()
}

@_cdecl("RenderObjectScion_isRenderSVGModelObject")
func RenderObjectScion_isRenderSVGModelObject(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGModelObject()
}

@_cdecl("RenderObjectScion_isRenderSVGBlock")
func RenderObjectScion_isRenderSVGBlock(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGBlock()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGRoot")
func RenderObjectScion_isLegacyRenderSVGRoot(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGRoot()
}

@_cdecl("RenderObjectScion_isRenderSVGRoot")
func RenderObjectScion_isRenderSVGRoot(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGRoot()
}

@_cdecl("RenderObjectScion_isRenderSVGContainer")
func RenderObjectScion_isRenderSVGContainer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGContainer()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGContainer")
func RenderObjectScion_isLegacyRenderSVGContainer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGContainer()
}

@_cdecl("RenderObjectScion_isRenderSVGViewportContainer")
func RenderObjectScion_isRenderSVGViewportContainer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGViewportContainer()
}

@_cdecl("RenderObjectScion_isRenderSVGGradientStop")
func RenderObjectScion_isRenderSVGGradientStop(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGGradientStop()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGHiddenContainer")
func RenderObjectScion_isLegacyRenderSVGHiddenContainer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGHiddenContainer()
}

@_cdecl("RenderObjectScion_isRenderSVGHiddenContainer")
func RenderObjectScion_isRenderSVGHiddenContainer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGHiddenContainer()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGShape")
func RenderObjectScion_isLegacyRenderSVGShape(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGShape()
}

@_cdecl("RenderObjectScion_isRenderSVGText")
func RenderObjectScion_isRenderSVGText(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGText()
}

@_cdecl("RenderObjectScion_isRenderSVGInline")
func RenderObjectScion_isRenderSVGInline(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGInline()
}

@_cdecl("RenderObjectScion_isRenderSVGInlineText")
func RenderObjectScion_isRenderSVGInlineText(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderSVGInlineText()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGImage")
func RenderObjectScion_isLegacyRenderSVGImage(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGImage()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGForeignObject")
func RenderObjectScion_isLegacyRenderSVGForeignObject(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGForeignObject()
}

@_cdecl("RenderObjectScion_isLegacyRenderSVGResourceContainer")
func RenderObjectScion_isLegacyRenderSVGResourceContainer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLegacyRenderSVGResourceContainer()
}

@_cdecl("RenderObjectScion_isRenderOrLegacyRenderSVGRoot")
func RenderObjectScion_isRenderOrLegacyRenderSVGRoot(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderOrLegacyRenderSVGRoot()
}

@_cdecl("RenderObjectScion_isRenderOrLegacyRenderSVGModelObject")
func RenderObjectScion_isRenderOrLegacyRenderSVGModelObject(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderOrLegacyRenderSVGModelObject()
}

@_cdecl("RenderObjectScion_isSVGLayerAwareRenderer")
func RenderObjectScion_isSVGLayerAwareRenderer(_ objectRaw: UnsafeMutableRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isSVGLayerAwareRenderer()
}

@_cdecl("RenderObjectScion_isSVGRenderer")
func RenderObjectScion_isSVGRenderer(_ objectRaw: UnsafeMutableRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isSVGRenderer()
}

@_cdecl("RenderObjectScion_invalidateCachedBoundaries")
func RenderObjectScion_invalidateCachedBoundaries(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.invalidateCachedBoundaries()
}

@_cdecl("RenderObjectScion_hasIntrinsicAspectRatio")
func RenderObjectScion_hasIntrinsicAspectRatio(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasIntrinsicAspectRatio()
}

@_cdecl("RenderObjectScion_isAnonymous")
func RenderObjectScion_isAnonymous(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isAnonymous()
}

@_cdecl("RenderObjectScion_isAnonymousBlock")
func RenderObjectScion_isAnonymousBlock(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isAnonymousBlock()
}

@_cdecl("RenderObjectScion_isFloating")
func RenderObjectScion_isFloating(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isFloating()
}

@_cdecl("RenderObjectScion_isPositioned")
func RenderObjectScion_isPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isPositioned()
}

@_cdecl("RenderObjectScion_isInFlowPositioned")
func RenderObjectScion_isInFlowPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isInFlowPositioned()
}

@_cdecl("RenderObjectScion_isOutOfFlowPositioned")
func RenderObjectScion_isOutOfFlowPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isOutOfFlowPositioned()
}

@_cdecl("RenderObjectScion_isFixedPositioned")
func RenderObjectScion_isFixedPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isFixedPositioned()
}

@_cdecl("RenderObjectScion_isAbsolutelyPositioned")
func RenderObjectScion_isAbsolutelyPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isAbsolutelyPositioned()
}

@_cdecl("RenderObjectScion_isAtomicInlineLevelBox")
func RenderObjectScion_isAtomicInlineLevelBox(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isAtomicInlineLevelBox()
}

@_cdecl("RenderObjectScion_isRelativelyPositioned")
func RenderObjectScion_isRelativelyPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRelativelyPositioned()
}

@_cdecl("RenderObjectScion_isStickilyPositioned")
func RenderObjectScion_isStickilyPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isStickilyPositioned()
}

@_cdecl("RenderObjectScion_shouldUsePositionedClipping")
func RenderObjectScion_shouldUsePositionedClipping(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.shouldUsePositionedClipping()
}

@_cdecl("RenderObjectScion_isRenderText")
func RenderObjectScion_isRenderText(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderText()
}

@_cdecl("RenderObjectScion_isRenderLineBreak")
func RenderObjectScion_isRenderLineBreak(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderLineBreak()
}

@_cdecl("RenderObjectScion_isLineBreakOpportunity")
func RenderObjectScion_isLineBreakOpportunity(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isLineBreakOpportunity()
}

@_cdecl("RenderObjectScion_isBR")
func RenderObjectScion_isBR(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isBRForRenderObject()
}

@_cdecl("RenderObjectScion_isRenderBox")
func RenderObjectScion_isRenderBox(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderBox()
}

@_cdecl("RenderObjectScion_isRenderTableRow")
func RenderObjectScion_isRenderTableRow(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderTableRow()
}

@_cdecl("RenderObjectScion_isRenderView")
func RenderObjectScion_isRenderView(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderView()
}

@_cdecl("RenderObjectScion_isInline")
func RenderObjectScion_isInline(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isInline()
}

@_cdecl("RenderObjectScion_isReplacedOrInlineBlock")
func RenderObjectScion_isReplacedOrInlineBlock(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isReplacedOrInlineBlock()
}

@_cdecl("RenderObjectScion_isHorizontalWritingMode")
func RenderObjectScion_isHorizontalWritingMode(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isHorizontalWritingMode()
}

@_cdecl("RenderObjectScion_hasReflection")
func RenderObjectScion_hasReflection(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasReflection()
}

@_cdecl("RenderObjectScion_isRenderFragmentedFlow")
func RenderObjectScion_isRenderFragmentedFlow(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderFragmentedFlow()
}

@_cdecl("RenderObjectScion_hasOutlineAutoAncestor")
func RenderObjectScion_hasOutlineAutoAncestor(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasOutlineAutoAncestor()
}

@_cdecl("RenderObjectScion_isExcludedFromNormalLayout")
func RenderObjectScion_isExcludedFromNormalLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isExcludedFromNormalLayout()
}

@_cdecl("RenderObjectScion_isExcludedAndPlacedInBorder")
func RenderObjectScion_isExcludedAndPlacedInBorder(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isExcludedAndPlacedInBorder()
}

@_cdecl("RenderObjectScion_hasLayer")
func RenderObjectScion_hasLayer(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasLayer()
}

@_cdecl("RenderObjectScion_hasVisibleBoxDecorations")
func RenderObjectScion_hasVisibleBoxDecorations(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasVisibleBoxDecorations()
}

@_cdecl("RenderObjectScion_needsLayout")
func RenderObjectScion_needsLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.needsLayout()
}

@_cdecl("RenderObjectScion_selfNeedsLayout")
func RenderObjectScion_selfNeedsLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.selfNeedsLayout()
}

@_cdecl("RenderObjectScion_needsPositionedMovementLayout")
func RenderObjectScion_needsPositionedMovementLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.needsPositionedMovementLayout()
}

@_cdecl("RenderObjectScion_posChildNeedsLayout")
func RenderObjectScion_posChildNeedsLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.posChildNeedsLayout()
}

@_cdecl("RenderObjectScion_needsSimplifiedNormalFlowLayout")
func RenderObjectScion_needsSimplifiedNormalFlowLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.needsSimplifiedNormalFlowLayout()
}

@_cdecl("RenderObjectScion_needsSimplifiedNormalFlowLayoutOnly")
func RenderObjectScion_needsSimplifiedNormalFlowLayoutOnly(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.needsSimplifiedNormalFlowLayoutOnly()
}

@_cdecl("RenderObjectScion_normalChildNeedsLayout")
func RenderObjectScion_normalChildNeedsLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.normalChildNeedsLayout()
}

@_cdecl("RenderObjectScion_preferredLogicalWidthsDirty")
func RenderObjectScion_preferredLogicalWidthsDirty(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.preferredLogicalWidthsDirty()
}

@_cdecl("RenderObjectScion_isSelectionBorder")
func RenderObjectScion_isSelectionBorder(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isSelectionBorder()
}

@_cdecl("RenderObjectScion_hasNonVisibleOverflow")
func RenderObjectScion_hasNonVisibleOverflow(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasNonVisibleOverflow()
}

@_cdecl("RenderObjectScion_hasPotentiallyScrollableOverflow")
func RenderObjectScion_hasPotentiallyScrollableOverflow(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasPotentiallyScrollableOverflow()
}

@_cdecl("RenderObjectScion_hasTransformRelatedProperty")
func RenderObjectScion_hasTransformRelatedProperty(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasTransformRelatedProperty()
}

@_cdecl("RenderObjectScion_isTransformed")
func RenderObjectScion_isTransformed(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isTransformed()
}

@_cdecl("RenderObjectScion_hasTransformOrPerspective")
func RenderObjectScion_hasTransformOrPerspective(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.hasTransformOrPerspective()
}

@_cdecl("RenderObjectScion_capturedInViewTransition")
func RenderObjectScion_capturedInViewTransition(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.capturedInViewTransition()
}

@_cdecl("RenderObjectScion_effectiveCapturedInViewTransition")
func RenderObjectScion_effectiveCapturedInViewTransition(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.effectiveCapturedInViewTransition()
}

@_cdecl("RenderObjectScion_view")
func RenderObjectScion_view(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let view = object.view()
  return view.getWk()
}

@_cdecl("RenderObjectScion_isRooted")
func RenderObjectScion_isRooted(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRooted()
}

@_cdecl("RenderObjectScion_node")
func RenderObjectScion_node(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  guard let node = object.node() else { return nil }
  return node.p
}

@_cdecl("RenderObjectScion_generatingNode")
func RenderObjectScion_generatingNode(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  guard let node = object.generatingNode() else { return nil }
  return node.p
}

@_cdecl("RenderObjectScion_styleColorOptions")
func RenderObjectScion_styleColorOptions(_ objectRaw: UnsafeRawPointer) -> UInt8 {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return UInt8(object.styleColorOptions().rawValue)
}

@_cdecl("RenderObjectScion_nonPseudoNode")
func RenderObjectScion_nonPseudoNode(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  guard let node = object.nonPseudoNode() else { return nil }
  return node.p
}

@_cdecl("RenderObjectScion_document")
func RenderObjectScion_document(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.document().p
}

@_cdecl("RenderObjectScion_frame")
func RenderObjectScion_frame(_ objectRaw: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.frame().p
}

@_cdecl("RenderObjectScion_page")
func RenderObjectScion_page(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.page().p
}

@_cdecl("RenderObjectScion_settings")
func RenderObjectScion_settings(_ objectRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.settings().p
}

@_cdecl("RenderObjectScion_container")
func RenderObjectScion_container(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.container())
}

@_cdecl("RenderObjectScion_offsetParent")
func RenderObjectScion_offsetParent(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.offsetParent())
}

@_cdecl("RenderObjectScion_markContainingBlocksForLayout")
func RenderObjectScion_markContainingBlocksForLayout(
  _ objectRaw: UnsafeMutableRawPointer, _ layoutRootRaw: UnsafeMutableRawPointer?
) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let layoutRoot =
    layoutRootRaw != nil
    ? (createRenderObjectWrapperOrNative(layoutRootRaw!) as! RenderElementWrapper) : nil
  return wkRenderObject(object.markContainingBlocksForLayout(layoutRoot: layoutRoot))
}

@_cdecl("RenderObjectScion_setNeedsLayout")
func RenderObjectScion_setNeedsLayout(_ objectRaw: UnsafeMutableRawPointer, _ markParents: Bool) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setNeedsLayout(markParents: markParents ? .MarkContainingBlockChain : .MarkOnlyThis)
}

@_cdecl("RenderObjectScion_clearNeedsLayout")
func RenderObjectScion_clearNeedsLayout(
  _ objectRaw: UnsafeMutableRawPointer, _ hadSkippedLayout: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.clearNeedsLayout(hadSkippedLayout: hadSkippedLayout ? .Yes : .No)
}

@_cdecl("RenderObjectScion_setPreferredLogicalWidthsDirty")
func RenderObjectScion_setPreferredLogicalWidthsDirty(
  _ objectRaw: UnsafeMutableRawPointer, _ shouldBeDirty: Bool, _ markParents: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setPreferredLogicalWidthsDirty(
    shouldBeDirty: shouldBeDirty,
    markParents: markParents ? .MarkContainingBlockChain : .MarkOnlyThis)
}

@_cdecl("RenderObjectScion_setNeedsLayoutAndPrefWidthsRecalc")
func RenderObjectScion_setNeedsLayoutAndPrefWidthsRecalc(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setNeedsLayoutAndPrefWidthsRecalc()
}

@_cdecl("RenderObjectScion_invalidateBackgroundObscurationStatus")
func RenderObjectScion_invalidateBackgroundObscurationStatus(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.invalidateBackgroundObscurationStatus()
}

@_cdecl("RenderObjectScion_isComposited")
func RenderObjectScion_isComposited(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isComposited()
}

private func convertHitTestRequest(_ raw: HitTestRequestRaw) -> HitTestRequestWrapper {
  return HitTestRequestWrapper(
    raw.source ? .User : .Script, HitTestRequestWrapper.Type_(rawValue: raw.type))
}

private func convertHitTestLocation(_ r: HitTestLocationRaw) -> HitTestLocationWrapper {
  return HitTestLocationWrapper(
    convertLayoutPointRaw(r.point),
    convertLayoutRect(r.boundingBox),
    convertFloatPoint(r.transformedPoint),
    convertFloatQuad(r.transformedRect),
    isRectBased: r.isRectBased,
    isRectilinear: r.isRectilinear)
}

private func convertHitTestResult(_ raw: HitTestResultRaw) -> HitTestResultWrapper {
  var result = HitTestResultWrapper(
    convertHitTestLocation(raw.hitTestLocation),
    raw.innerNode != nil ? createNodeWrapper(raw.innerNode!) : nil,
    raw.innerNonSharedNode != nil ? createNodeWrapper(raw.innerNonSharedNode!) : nil,
    convertLayoutPointRaw(raw.localPoint))
  result.setIsOverWidget(raw.isOverWidget)
  return result
}

// Hit tests a C++ renderer.
func hitTestWk(
  _ renderer: RenderObjectWrapper, _ request: HitTestRequestWrapper,
  _ result: inout HitTestResultWrapper, _ locationInContainer: HitTestLocationWrapper,
  _ accumulatedOffset: LayoutPointWrapper, _ hitTestFilter: HitTestFilter
) -> Bool {
  // The list of nodes doesn't cross yet.
  assert(!request.resultIsElementList())
  var resultRaw = HitTestResultRaw(
    hitTestLocation: convertHitTestLocation(result.hitTestLocation),
    innerNode: result.innerNode()?.p, innerNonSharedNode: result.innerNonSharedNode()?.p,
    localPoint: convertLayoutPoint(result.localPoint), scrollbar: nil,
    isOverWidget: result.isOverWidget())
  let testResult = wk_interop.RenderObject_hitTest(
    renderer.id(),
    HitTestRequestRaw(type: request.type.rawValue, source: request.userTriggered()), &resultRaw,
    convertHitTestLocation(locationInContainer), convertLayoutPoint(accumulatedOffset),
    hitTestFilter.rawValue)
  let scrollbar = result.scrollbar()
  result = convertHitTestResult(resultRaw)
  if let raw = resultRaw.scrollbar {
    result.setScrollbar(Scrollbar(p: raw))
  } else if let scrollbar {
    result.setScrollbar(scrollbar)
  }
  return testResult
}

func convertLayoutPoint(_ p: LayoutPointWrapper) -> LayoutPointRaw {
  return LayoutPointRaw(x: p.x.rawValue(), y: p.y.rawValue())
}

func convertFloatPoint(_ p: FloatPoint) -> FloatPointRaw {
  return FloatPointRaw(x: p.x, y: p.y)
}

func convertFloatQuad(_ q: FloatQuad) -> FloatQuadRaw {
  return FloatQuadRaw(
    p1: convertFloatPoint(q.p1()), p2: convertFloatPoint(q.p2()), p3: convertFloatPoint(q.p3()),
    p4: convertFloatPoint(q.p4()))
}

private func convertHitTestLocation(_ r: HitTestLocationWrapper) -> HitTestLocationRaw {
  return HitTestLocationRaw(
    point: convertLayoutPoint(r.point()),
    boundingBox: convertLayoutRect(r.boundingBox()),
    transformedPoint: convertFloatPoint(r.transformedPoint()),
    transformedRect: convertFloatQuad(r.transformedRect()),
    isRectBased: r.isRectBasedTest(),
    isRectilinear: r.isRectilinear())
}

@_cdecl("HitTestResultScion_innerTextIfTruncated")
func HitTestResultScion_innerTextIfTruncated(
  _ resultRaw: HitTestResultRaw, _ dirRaw: UnsafeMutablePointer<UInt8>
) -> UnsafeRawPointer {
  let result = convertHitTestResult(resultRaw)
  var dir = TextDirection(rawValue: dirRaw.pointee)!
  let text = result.innerTextIfTruncated(&dir)
  dirRaw.pointee = dir.rawValue
  return wk_interop.String_new_copy(text.p)
}

@_cdecl("RenderObjectScion_hitTest")
func RenderObjectScion_hitTest(
  _ objectRaw: UnsafeMutableRawPointer, _ requestRaw: HitTestRequestRaw,
  _ resultRaw: UnsafeMutablePointer<HitTestResultRaw>, _ locationInContainerRaw: HitTestLocationRaw,
  _ accumulatedOffsetRaw: LayoutPointRaw, _ hitTestFilterRaw: UInt8
)
  -> Bool
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let request = convertHitTestRequest(requestRaw)
  var result = convertHitTestResult(resultRaw.pointee)
  let locationInContainer = convertHitTestLocation(locationInContainerRaw)
  let accumulatedOffset = convertLayoutPointRaw(accumulatedOffsetRaw)
  let hitTestFilter = HitTestFilter(rawValue: hitTestFilterRaw)!
  let testResult = object.hitTest(
    request, &result, locationInContainer, accumulatedOffset, hitTestFilter)
  resultRaw.pointee.hitTestLocation = convertHitTestLocation(result.hitTestLocation)
  resultRaw.pointee.innerNode = result.innerNode()?.p
  resultRaw.pointee.innerNonSharedNode = result.innerNonSharedNode()?.p
  resultRaw.pointee.scrollbar = result.scrollbar()?.p
  resultRaw.pointee.isOverWidget = result.isOverWidget()
  resultRaw.pointee.localPoint = convertLayoutPoint(result.localPoint)
  return testResult
}

@_cdecl("RenderObjectScion_containingBlock")
func RenderObjectScion_containingBlock(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.containingBlock())
}

@_cdecl("RenderObjectScion_localToAbsolute")
func RenderObjectScion_localToAbsolute(
  _ objectRaw: UnsafeRawPointer, _ localPointRaw: FloatPointRaw, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) -> FloatPointRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let localPoint = convertFloatPoint(localPointRaw)
  let mode = MapCoordinatesMode(rawValue: modeRaw)
  var wasFixedCopy = wasFixed?.pointee
  return convertFloatPoint(object.localToAbsolute(localPoint, mode, &wasFixedCopy))
}

@_cdecl("RenderObjectScion_canUpdateSelectionOnRootLineBoxes")
func RenderObjectScion_canUpdateSelectionOnRootLineBoxes(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.canUpdateSelectionOnRootLineBoxes()
}

@_cdecl("RenderObjectScion_localToContainerQuad")
func RenderObjectScion_localToContainerQuad(
  _ objectRaw: UnsafeRawPointer, _ quadRaw: FloatQuadRaw,
  _ containerRaw: UnsafeMutableRawPointer?, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) -> FloatQuadRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var container: RenderLayerModelObjectWrapper? = nil
  if let containerRaw {
    container = createRenderObjectWrapperOrNative(containerRaw) as? RenderLayerModelObjectWrapper
  }
  var wasFixedCopy = wasFixed?.pointee
  let quad = object.localToContainerQuad(
    localQuad: convertFloatQuad(quadRaw), container: container,
    mode: MapCoordinatesMode(rawValue: modeRaw), wasFixed: &wasFixedCopy)
  wasFixed?.pointee = wasFixedCopy ?? false
  return convertFloatQuad(quad)
}

@_cdecl("RenderObjectScion_localToContainerPoint")
func RenderObjectScion_localToContainerPoint(
  _ objectRaw: UnsafeRawPointer, _ pointRaw: FloatPointRaw,
  _ containerRaw: UnsafeMutableRawPointer?, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) -> FloatPointRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var container: RenderLayerModelObjectWrapper? = nil
  if let containerRaw {
    container = createRenderObjectWrapperOrNative(containerRaw) as? RenderLayerModelObjectWrapper
  }
  var wasFixedCopy = wasFixed?.pointee
  let point = object.localToContainerPoint(
    localPoint: FloatPoint(x: pointRaw.x, y: pointRaw.y), container: container,
    wasFixed: &wasFixedCopy, mode: MapCoordinatesMode(rawValue: modeRaw))
  wasFixed?.pointee = wasFixedCopy ?? false
  return FloatPointRaw(x: point.x, y: point.y)
}

@_cdecl("RenderObjectScion_childAt")
func RenderObjectScion_childAt(_ objectRaw: UnsafeRawPointer, _ index: UInt32)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.childAt(index))
}

@_cdecl("RenderObjectScion_firstLeafChild")
func RenderObjectScion_firstLeafChild(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.firstLeafChild())
}

@_cdecl("RenderObjectScion_lastLeafChild")
func RenderObjectScion_lastLeafChild(_ objectRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.lastLeafChild())
}

@_cdecl("RenderObjectScion_localToAbsoluteQuad")
func RenderObjectScion_localToAbsoluteQuad(
  _ objectRaw: UnsafeRawPointer, _ quadRaw: FloatQuadRaw, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) -> FloatQuadRaw {
  let object = Unmanaged<RenderViewWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let quad = convertFloatQuad(quadRaw)
  let mode = MapCoordinatesMode(rawValue: modeRaw)
  var wasFixedCopy = wasFixed?.pointee
  return convertFloatQuad(object.localToAbsoluteQuad(quad, mode, &wasFixedCopy))
}

@_cdecl("RenderObjectScion_absoluteToLocal")
func RenderObjectScion_absoluteToLocal(
  _ objectRaw: UnsafeRawPointer, _ containerPointRaw: FloatPointRaw, _ modeRaw: UInt8
) -> FloatPointRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let mode = MapCoordinatesMode(rawValue: modeRaw)
  return convertFloatPoint(object.absoluteToLocal(convertFloatPoint(containerPointRaw), mode))
}

@_cdecl("RenderObjectScion_absoluteToLocalQuad")
func RenderObjectScion_absoluteToLocalQuad(
  _ objectRaw: UnsafeRawPointer, _ quadRaw: FloatQuadRaw, _ modeRaw: UInt8
) -> FloatQuadRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let mode = MapCoordinatesMode(rawValue: modeRaw)
  return convertFloatQuad(object.absoluteToLocalQuad(convertFloatQuad(quadRaw), mode))
}

@_cdecl("RenderObjectScion_style")
func RenderObjectScion_style(_ objectRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.style().p!
}

@_cdecl("RenderObjectScion_firstLineStyle")
func RenderObjectScion_firstLineStyle(_ objectRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.firstLineStyle().p!
}

@_cdecl("RenderObjectScion_outlineStyleForRepaint")
func RenderObjectScion_outlineStyleForRepaint(_ objectRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.outlineStyleForRepaint().p!
}

@_cdecl("RenderObjectScion_containerForRepaint")
func RenderObjectScion_containerForRepaint(_ objectRaw: UnsafeRawPointer)
  -> RepaintContainerStatusRaw
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let r = object.containerForRepaint()
  let renderer = (r.renderer?.isNativeImpl() ?? false) ? r.renderer!.getWk() : r.renderer?.id()
  return RepaintContainerStatusRaw(
    fullRepaintIsScheduled: r.fullRepaintIsScheduled, renderer: renderer)
}

func createRenderObjectWrapperOrNative(_ raw: UnsafeMutableRawPointer)
  -> RenderObjectWrapper
{
  // Every level of a native renderer's C++ peer shares one Swift handle, and the RenderObject
  // level keeps it until the peer is fully destroyed, so this also works from base destructors.
  if let handle = wk_interop.RenderObject_scion(raw) {
    return Unmanaged<RenderObjectWrapper>.fromOpaque(handle).takeUnretainedValue()
  }
  return createRenderObjectWrapper(raw)
}

@_cdecl("RenderObjectScion_repaintUsingContainer")
func RenderObjectScion_repaintUsingContainer(
  _ objectRaw: UnsafeMutableRawPointer, _ repaintContainer: UnsafeMutableRawPointer?,
  _ r: LayoutRectRaw,
  _ shouldClipToLayer: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var container: RenderLayerModelObjectWrapper? = nil
  if let repaintContainer {
    container =
      createRenderObjectWrapperOrNative(repaintContainer)
      as! RenderLayerModelObjectWrapper?
  }
  object.repaintUsingContainer(container, convertLayoutRect(r), shouldClipToLayer)
}

@_cdecl("RenderObjectScion_repaint")
func RenderObjectScion_repaint(_ objectRaw: UnsafeRawPointer, _ forceRepaint: Bool) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.repaint(forceRepaint: forceRepaint ? .Yes : .No)
}

@_cdecl("RenderObjectScion_repaintRectangle")
func RenderObjectScion_repaintRectangle(
  _ objectRaw: UnsafeRawPointer, _ repaintRect: LayoutRectRaw, _ shouldClipToLayer: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.repaintRectangle(
    repaintRect: convertLayoutRect(repaintRect), shouldClipToLayer: shouldClipToLayer)
}

@_cdecl("RenderObjectScion_previousInFlowSibling")
func RenderObjectScion_previousInFlowSibling(_ objectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.previousInFlowSibling())
}

@_cdecl("RenderObjectScion_nextInFlowSibling")
func RenderObjectScion_nextInFlowSibling(_ objectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return wkRenderObject(object.nextInFlowSibling())
}

@_cdecl("RenderObjectScion_clippedOverflowRect")
func RenderObjectScion_clippedOverflowRect(
  _ objectRaw: UnsafeRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> LayoutRectRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let repaintContainer =
    repaintContainerRaw != nil
    ? createRenderObjectWrapperOrNative(repaintContainerRaw!) as! RenderLayerModelObjectWrapper?
    : nil
  return convertLayoutRect(
    object.clippedOverflowRect(repaintContainer, convertVisibleRectContext(contextRaw)))
}

@_cdecl("RenderObjectScion_clippedOverflowRectForRepaint")
func RenderObjectScion_clippedOverflowRectForRepaint(
  _ objectRaw: UnsafeRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?
) -> LayoutRectRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let repaintContainer =
    repaintContainerRaw != nil
    ? createRenderObjectWrapperOrNative(repaintContainerRaw!) as! RenderLayerModelObjectWrapper?
    : nil
  return convertLayoutRect(object.clippedOverflowRectForRepaint(repaintContainer))
}

@_cdecl("RenderObjectScion_absoluteClippedOverflowRectForRepaint")
func RenderObjectScion_absoluteClippedOverflowRectForRepaint(_ objectRaw: UnsafeRawPointer)
  -> LayoutRectRaw
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return convertLayoutRect(object.absoluteClippedOverflowRectForRepaint())
}

@_cdecl("RenderBlockScion_selectionGapRectsForRepaint")
func RenderBlockScion_selectionGapRectsForRepaint(
  _ blockRaw: UnsafeRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ leftRaw: UnsafeMutablePointer<LayoutRectRaw>, _ centerRaw: UnsafeMutablePointer<LayoutRectRaw>,
  _ rightRaw: UnsafeMutablePointer<LayoutRectRaw>
) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  let repaintContainer =
    repaintContainerRaw != nil
    ? createRenderObjectWrapperOrNative(repaintContainerRaw!) as? RenderLayerModelObjectWrapper
    : nil
  let rects = block.selectionGapRectsForRepaint(repaintContainer: repaintContainer)
  leftRaw.pointee = convertLayoutRect(rects.left())
  centerRaw.pointee = convertLayoutRect(rects.center())
  rightRaw.pointee = convertLayoutRect(rects.right())
}

@_cdecl("RenderObjectScion_absoluteQuads")
func RenderObjectScion_absoluteQuads(
  _ objectRaw: UnsafeRawPointer, _ quadsRaw: UnsafeMutableRawPointer,
  _ wasFixedRaw: UnsafeMutablePointer<Bool>?
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var wasFixed: Bool? = wasFixedRaw != nil ? wasFixedRaw!.pointee : nil
  var quads: [FloatQuad] = []
  object.absoluteQuads(&quads, &wasFixed)
  if let wasFixedRaw {
    wasFixedRaw.pointee = wasFixed!
  }
  for quad in quads {
    wk_interop.FloatQuadVector_append(quadsRaw, convertFloatQuad(quad))
  }
}

@_cdecl("RenderTextScion_absoluteQuadsForRange")
func RenderTextScion_absoluteQuadsForRange(
  _ renderTextRaw: UnsafeRawPointer, _ startOffset: UInt32, _ endOffset: UInt32,
  _ behaviorRaw: UInt8, _ quadsRaw: UnsafeMutableRawPointer,
  _ wasFixedRaw: UnsafeMutablePointer<Bool>?
) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  var wasFixed: Bool? = wasFixedRaw != nil ? wasFixedRaw!.pointee : nil
  let quads = renderText.absoluteQuadsForRange(
    startOffset, endOffset, RenderObjectWrapper.BoundingRectBehavior(rawValue: behaviorRaw),
    &wasFixed)
  if let wasFixedRaw {
    wasFixedRaw.pointee = wasFixed!
  }
  for quad in quads {
    wk_interop.FloatQuadVector_append(quadsRaw, convertFloatQuad(quad))
  }
}

@_cdecl("RenderTextScion_collectSelectionGeometriesForLineBoxes")
func RenderTextScion_collectSelectionGeometriesForLineBoxes(
  _ renderTextRaw: UnsafeRawPointer, _ containerRaw: UnsafeRawPointer?,
  _ clipToVisibleContent: Bool,
  _ quadsRaw: UnsafeMutableRawPointer?
) -> LayoutRectRaw {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  var container: RenderLayerModelObjectWrapper? = nil
  if let containerRaw {
    container = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(containerRaw)
      .takeUnretainedValue()
  }
  var quads: [FloatQuad]? = quadsRaw != nil ? [] : nil
  let rect = renderText.collectSelectionGeometriesForLineBoxes(
    container, clipToVisibleContent, &quads)
  if let quadsRaw {
    for quad in quads! {
      wk_interop.FloatQuadVector_append(quadsRaw, convertFloatQuad(quad))
    }
  }
  return convertLayoutRect(rect)
}

@_cdecl("RenderObjectScion_absoluteBoundingBoxRect")
func RenderObjectScion_absoluteBoundingBoxRect(
  _ objectRaw: UnsafeRawPointer, _ useTransforms: Bool, _ wasFixedRaw: UnsafeMutablePointer<Bool>?
) -> IntRectRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var wasFixed: Bool? = wasFixedRaw != nil ? wasFixedRaw!.pointee : nil
  let r = object.absoluteBoundingBoxRect(useTransforms, &wasFixed)
  if let wasFixedRaw {
    wasFixedRaw.pointee = wasFixed!
  }
  return IntRectRaw(
    location: IntPointRaw(x: r.location.x, y: r.location.y),
    size: IntSizeRaw(width: r.size.width, height: r.size.height))
}

private func rectsForRepaintingAfterLayoutImpl<T: RenderObjectWrapper>(
  _ object: T, _ repaintContainerRaw: UnsafeMutableRawPointer?, _ repaintOutlineBounds: Bool
) -> RepaintRectsRaw {
  let repaintContainer =
    repaintContainerRaw != nil
    ? createRenderObjectWrapperOrNative(repaintContainerRaw!) as! RenderLayerModelObjectWrapper?
    : nil
  return convertRepaintRects(
    object.rectsForRepaintingAfterLayout(repaintContainer, repaintOutlineBounds ? .Yes : .No))
}

@_cdecl("RenderObjectScion_rectsForRepaintingAfterLayout")
func RenderObjectScion_rectsForRepaintingAfterLayout(
  _ objectRaw: UnsafeRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ repaintOutlineBounds: Bool
) -> RepaintRectsRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return rectsForRepaintingAfterLayoutImpl(object, repaintContainerRaw, repaintOutlineBounds)
}

@_cdecl("LegacyRenderSVGRootScion_rectsForRepaintingAfterLayout")
func LegacyRenderSVGRootScion_rectsForRepaintingAfterLayout(
  _ objectRaw: UnsafeRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ repaintOutlineBounds: Bool
) -> RepaintRectsRaw {
  let object = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return rectsForRepaintingAfterLayoutImpl(object, repaintContainerRaw, repaintOutlineBounds)
}

@_cdecl("RenderTableRowScion_rectsForRepaintingAfterLayout")
func RenderTableRowScion_rectsForRepaintingAfterLayout(
  _ objectRaw: UnsafeRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ repaintOutlineBounds: Bool
) -> RepaintRectsRaw {
  let object = Unmanaged<RenderTableRowWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return rectsForRepaintingAfterLayoutImpl(object, repaintContainerRaw, repaintOutlineBounds)
}

@_cdecl("RenderObjectScion_isFloatingOrOutOfFlowPositioned")
func RenderObjectScion_isFloatingOrOutOfFlowPositioned(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isFloatingOrOutOfFlowPositioned()
}

@_cdecl("RenderObjectScion_isInFlow")
func RenderObjectScion_isInFlow(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isInFlow()
}

@_cdecl("RenderObjectScion_setSelectionStateIfNeeded")
func RenderObjectScion_setSelectionStateIfNeeded(
  _ objectRaw: UnsafeMutableRawPointer, _ stateRaw: UInt8
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setSelectionStateIfNeeded(RenderObjectWrapper.HighlightState(rawValue: stateRaw)!)
}

@_cdecl("RenderObjectScion_setSelectionState")
func RenderObjectScion_setSelectionState(_ objectRaw: UnsafeMutableRawPointer, _ stateRaw: UInt8) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setSelectionState(RenderObjectWrapper.HighlightState(rawValue: stateRaw)!)
}

@_cdecl("RenderObjectScion_selectionState")
func RenderObjectScion_selectionState(_ objectRaw: UnsafeRawPointer) -> UInt8 {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.selectionState().rawValue
}

@_cdecl("RenderObjectScion_renderTreeBeingDestroyed")
func RenderObjectScion_renderTreeBeingDestroyed(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.renderTreeBeingDestroyed()
}

@_cdecl("RenderObjectScion_destroy")
func RenderObjectScion_destroy(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.destroy()
}

@_cdecl("RenderObjectScion_setWasDeleted")
func RenderObjectScion_setWasDeleted(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setWasDeleted()
}

@_cdecl("RenderObjectScion_isRenderDeprecatedFlexibleBox")
func RenderObjectScion_isRenderDeprecatedFlexibleBox(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderDeprecatedFlexibleBox()
}

@_cdecl("RenderObjectScion_isRenderFlexibleBox")
func RenderObjectScion_isRenderFlexibleBox(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderFlexibleBox()
}

@_cdecl("RenderObjectScion_isFlexibleBoxIncludingDeprecated")
func RenderObjectScion_isFlexibleBoxIncludingDeprecated(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isFlexibleBoxIncludingDeprecated()
}

@_cdecl("RenderObjectScion_isRenderCombineText")
func RenderObjectScion_isRenderCombineText(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isRenderCombineText()
}

@_cdecl("RenderObjectScion_insertedIntoTree")
func RenderObjectScion_insertedIntoTree(_ objectRaw: UnsafeRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.insertedIntoTree()
}

@_cdecl("RenderObjectScion_willBeRemovedFromTree")
func RenderObjectScion_willBeRemovedFromTree(_ objectRaw: UnsafeRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willBeRemovedFromTree()
}

@_cdecl("RenderObjectScion_resetFragmentedFlowStateOnRemoval")
func RenderObjectScion_resetFragmentedFlowStateOnRemoval(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.resetFragmentedFlowStateOnRemoval()
}

@_cdecl("RenderObjectScion_initializeFragmentedFlowStateOnInsertion")
func RenderObjectScion_initializeFragmentedFlowStateOnInsertion(
  _ objectRaw: UnsafeMutableRawPointer
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.initializeFragmentedFlowStateOnInsertion()
}

@_cdecl("RenderObjectScion_isSkippedContent")
func RenderObjectScion_isSkippedContent(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isSkippedContent()
}

@_cdecl("RenderObjectScion_isSkippedContentRoot")
func RenderObjectScion_isSkippedContentRoot(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isSkippedContentRootForRenderObject()
}

@_cdecl("RenderObjectScion_offsetFromAncestorContainer")
func RenderObjectScion_offsetFromAncestorContainer(
  _ objectRaw: UnsafeRawPointer, _ containerRaw: UnsafeMutableRawPointer
) -> LayoutSizeRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let container = createRenderObjectWrapperOrNative(containerRaw) as! RenderElementWrapper
  let offset = object.offsetFromAncestorContainer(container)
  return LayoutSizeRaw(width: offset.width().rawValue(), height: offset.height().rawValue())
}

@_cdecl("RenderObjectScion_isSkippedContentForLayout")
func RenderObjectScion_isSkippedContentForLayout(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isSkippedContentForLayout()
}

@_cdecl("RenderObjectScion_usedPointerEvents")
func RenderObjectScion_usedPointerEvents(_ objectRaw: UnsafeRawPointer) -> UInt8 {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.usedPointerEvents().rawValue
}

@_cdecl("RenderObjectScion_setParent")
func RenderObjectScion_setParent(
  _ objectRaw: UnsafeMutableRawPointer, _ parent: UnsafeMutableRawPointer?
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setParent(
    parent: parent != nil
      ? (createRenderObjectWrapperOrNative(parent!) as! RenderElementWrapper) : nil)
}

@_cdecl("RenderObjectScion_setNormalChildNeedsLayoutBit")
func RenderObjectScion_setNormalChildNeedsLayoutBit(_ objectRaw: UnsafeMutableRawPointer, _ b: Bool)
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setNormalChildNeedsLayoutBit(b: b)
}

@_cdecl("RenderObjectScion_setPosChildNeedsLayoutBit")
func RenderObjectScion_setPosChildNeedsLayoutBit(_ objectRaw: UnsafeMutableRawPointer, _ b: Bool) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setPosChildNeedsLayoutBit(b: b)
}

@_cdecl("RenderObjectScion_setNeedsSimplifiedNormalFlowLayoutBit")
func RenderObjectScion_setNeedsSimplifiedNormalFlowLayoutBit(
  _ objectRaw: UnsafeMutableRawPointer, _ b: Bool
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setNeedsSimplifiedNormalFlowLayoutBit(b: b)
}

@_cdecl("RenderObjectScion_isSetNeedsLayoutForbidden")
func RenderObjectScion_isSetNeedsLayoutForbidden(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isSetNeedsLayoutForbidden()
}

@_cdecl("RenderObjectScion_setNeedsLayoutIsForbidden")
func RenderObjectScion_setNeedsLayoutIsForbidden(_ objectRaw: UnsafeRawPointer, _ flag: Bool) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setNeedsLayoutIsForbidden(flag)
}

@_cdecl("RenderTextScion_containsCaretOffset")
func RenderTextScion_containsCaretOffset(_ raw: UnsafeRawPointer, _ offset: UInt32) -> Bool {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(raw).takeUnretainedValue()
  return text.containsCaretOffset(offset)
}

@_cdecl("RenderTextScion_containsRenderedCharacterOffset")
func RenderTextScion_containsRenderedCharacterOffset(_ raw: UnsafeRawPointer, _ offset: UInt32)
  -> Bool
{
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(raw).takeUnretainedValue()
  return text.containsRenderedCharacterOffset(offset)
}

@_cdecl("RenderTextScion_caretMinOffset")
func RenderTextScion_caretMinOffset(_ raw: UnsafeRawPointer) -> Int32 {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(raw).takeUnretainedValue()
  return text.caretMinOffset()
}

@_cdecl("RenderTextScion_caretMaxOffset")
func RenderTextScion_caretMaxOffset(_ raw: UnsafeRawPointer) -> Int32 {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(raw).takeUnretainedValue()
  return text.caretMaxOffset()
}

@_cdecl("RenderTextScion_textNode")
func RenderTextScion_textNode(_ renderTextRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return text.textNode()?.p
}

@_cdecl("RenderTextScion_style")
func RenderTextScion_style(_ renderTextRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.textStyle().p!
}

@_cdecl("RenderTextScion_firstLineStyle")
func RenderTextScion_firstLineStyle(_ renderTextRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.firstLineStyle().p!
}

@_cdecl("RenderTextScion_spellingErrorPseudoStyle")
func RenderTextScion_spellingErrorPseudoStyle(_ renderTextRaw: UnsafeRawPointer)
  -> UnsafeRawPointer?
{
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.spellingErrorPseudoStyle()?.p
}

@_cdecl("RenderTextScion_grammarErrorPseudoStyle")
func RenderTextScion_grammarErrorPseudoStyle(_ renderTextRaw: UnsafeRawPointer) -> UnsafeRawPointer?
{
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.grammarErrorPseudoStyle()?.p
}

@_cdecl("RenderTextScion_text")
func RenderTextScion_text(_ renderTextRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let text = renderText.text()
  return text.p
}

@_cdecl("RenderTextScion_originalText")
func RenderTextScion_originalText(_ renderTextRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  // A copy for the caller to adopt: the original text may be a temporary from the original text map,
  // which must stay alive until it is copied.
  let originalText = renderText.originalText()
  return withExtendedLifetime(originalText) { wk_interop.String_new_copy(originalText.p)! }
}

@_cdecl("RenderTextScion_textWithoutConvertingBackslashToYenSymbol")
func RenderTextScion_textWithoutConvertingBackslashToYenSymbol(_ renderTextRaw: UnsafeRawPointer)
  -> UnsafeRawPointer
{
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let text = renderText.textWithoutConvertingBackslashToYenSymbol()
  return text.p
}

@_cdecl("RenderTextScion_linesBoundingBox")
func RenderTextScion_linesBoundingBox(_ renderTextRaw: UnsafeRawPointer) -> IntRectRaw {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let r = renderText.linesBoundingBox()
  return IntRectRaw(
    location: IntPointRaw(x: r.location.x, y: r.location.y),
    size: IntSizeRaw(width: r.size.width, height: r.size.height))
}

@_cdecl("RenderTextScion_setTextWithOffset")
func RenderTextScion_setTextWithOffset(
  _ renderTextRaw: UnsafeRawPointer, _ newTextRaw: UnsafeRawPointer, _ offset: UInt32, _ force: Bool
) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let newText = StringWrapper(p: wk_interop.String_new_copy(newTextRaw), owner: true)
  renderText.setTextWithOffset(newText: newText, offset: offset, force: force)
}

@_cdecl("RenderTextScion_setText")
func RenderTextScion_setText(
  _ renderTextRaw: UnsafeRawPointer, _ newContentRaw: UnsafeRawPointer, _ force: Bool
) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let newContent = StringWrapper(p: wk_interop.String_new_copy(newContentRaw), owner: true)
  renderText.setText(newContent: newContent, force: force)
}

@_cdecl("RenderTextScion_hasRenderedText")
func RenderTextScion_hasRenderedText(_ renderTextRaw: UnsafeRawPointer) -> Bool {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.hasRenderedText()
}

@_cdecl("RenderTextScion_needsVisualReordering")
func RenderTextScion_needsVisualReordering(_ renderTextRaw: UnsafeRawPointer) -> Bool {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.needsVisualReordering()
}

@_cdecl("RenderTextScion_previousOffset")
func RenderTextScion_previousOffset(_ renderTextRaw: UnsafeRawPointer, _ current: Int32) -> Int32 {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.previousOffset(current)
}

@_cdecl("RenderTextScion_previousOffsetForBackwardDeletion")
func RenderTextScion_previousOffsetForBackwardDeletion(
  _ renderTextRaw: UnsafeRawPointer, _ current: Int32
) -> Int32 {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.previousOffsetForBackwardDeletion(current)
}

@_cdecl("RenderTextScion_nextOffset")
func RenderTextScion_nextOffset(_ renderTextRaw: UnsafeRawPointer, _ current: Int32) -> Int32 {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.nextOffset(current)
}

@_cdecl("RenderTextScion_removeAndDestroyLegacyTextBoxes")
func RenderTextScion_removeAndDestroyLegacyTextBoxes(_ renderTextRaw: UnsafeRawPointer) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  renderText.removeAndDestroyLegacyTextBoxes()
}

@_cdecl("RenderTextScion_setNeedsVisualReordering")
func RenderTextScion_setNeedsVisualReordering(_ renderTextRaw: UnsafeRawPointer) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  renderText.setNeedsVisualReordering()
}

@_cdecl("RenderTextScion_canUseSimpleFontCodePath")
func RenderTextScion_canUseSimpleFontCodePath(_ renderTextRaw: UnsafeRawPointer) -> Bool {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.canUseSimpleFontCodePath()
}

@_cdecl("RenderTextScion_styleDidChange")
func RenderTextScion_styleDidChange(
  _ textRaw: UnsafeMutableRawPointer, _ diffRaw: UInt8, _ oldStyleRaw: UnsafeRawPointer?
) {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  let oldStyle = oldStyleRaw != nil ? convert_render_style(p: oldStyleRaw!) : nil
  text.styleDidChange(diff: StyleDifference(rawValue: diffRaw)!, oldStyle: oldStyle)
}

@_cdecl("RenderTextScion_inlineWrapperForDisplayContents")
func RenderTextScion_inlineWrapperForDisplayContents(_ renderTextRaw: UnsafeMutableRawPointer)
  -> UnsafeMutableRawPointer?
{
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return wkRenderObject(renderText.inlineWrapperForDisplayContents())
}

@_cdecl("RenderTextScion_setInlineWrapperForDisplayContents")
func RenderTextScion_setInlineWrapperForDisplayContents(
  _ renderTextRaw: UnsafeMutableRawPointer, _ wrapperRaw: UnsafeMutableRawPointer?
) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let wrapper =
    wrapperRaw != nil
    ? (createRenderObjectWrapperOrNative(wrapperRaw!) as? RenderInlineWrapper) : nil
  renderText.setInlineWrapperForDisplayContents(wrapper: wrapper)
}

@_cdecl("RenderTextScion_resetMinMaxWidth")
func RenderTextScion_resetMinMaxWidth(_ renderTextRaw: UnsafeMutableRawPointer) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  renderText.resetMinMaxWidth()
}

@_cdecl("RenderTextScion_setCanUseSimplifiedTextMeasuring")
func RenderTextScion_setCanUseSimplifiedTextMeasuring(
  _ renderTextRaw: UnsafeMutableRawPointer, _ canUseSimplifiedTextMeasuring: Bool
) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  renderText.setCanUseSimplifiedTextMeasuring(canUseSimplifiedTextMeasuring)
}

@_cdecl("RenderTextScion_canUseSimplifiedTextMeasuring")
func RenderTextScion_canUseSimplifiedTextMeasuring(_ renderTextRaw: UnsafeRawPointer)
  -> OptionalBool
{
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let b = renderText.canUseSimplifiedTextMeasuring()
  return OptionalBool(value: b ?? false, is_valid: b != nil)
}

@_cdecl("RenderTextScion_setHasPositionDependentContentWidth")
func RenderTextScion_setHasPositionDependentContentWidth(
  _ renderTextRaw: UnsafeMutableRawPointer, _ hasPositionDependentContentWidth: Bool
) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  renderText.setHasPositionDependentContentWidth(hasPositionDependentContentWidth)
}

@_cdecl("RenderTextScion_hasPositionDependentContentWidth")
func RenderTextScion_hasPositionDependentContentWidth(_ renderTextRaw: UnsafeRawPointer)
  -> OptionalBool
{
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let b = renderText.hasPositionDependentContentWidth()
  return OptionalBool(value: b ?? false, is_valid: b != nil)
}

@_cdecl("RenderTextScion_setHasStrongDirectionalityContent")
func RenderTextScion_setHasStrongDirectionalityContent(
  _ renderTextRaw: UnsafeMutableRawPointer, _ hasStrongDirectionalityContent: Bool
) {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  renderText.setHasStrongDirectionalityContent(
    hasStrongDirectionalityContent: hasStrongDirectionalityContent)
}

@_cdecl("RenderTextScion_hasStrongDirectionalityContent")
func RenderTextScion_hasStrongDirectionalityContent(_ renderTextRaw: UnsafeRawPointer)
  -> OptionalBool
{
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let b = renderText.hasStrongDirectionalityContent()
  return OptionalBool(value: b ?? false, is_valid: b != nil)
}

@_cdecl("RenderSelectionScion_create")
func RenderSelectionScion_create(_ viewRaw: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let renderSelection = RenderSelection(view)
  let unmanaged = Unmanaged.passRetained(renderSelection)
  return unmanaged.toOpaque()
}

@_cdecl("RenderElementScion_style")
func RenderElementScion_style(_ elementRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.elementStyle().p!
}

@_cdecl("RenderElementScion_firstLineStyle")
func RenderElementScion_firstLineStyle(_ elementRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.elementFirstLineStyle().p!
}

@_cdecl("RenderElementScion_mutableStyle")
func RenderElementScion_mutableStyle(_ elementRaw: UnsafeMutableRawPointer) -> UnsafeRawPointer {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  // C++ writes the style it gets back in place.
  RenderStyleWrapper.copiesMayChange()
  return element.mutableStyle().p!
}

@_cdecl("RenderElementScion_initializeStyle")
func RenderElementScion_initializeStyle(_ elementRaw: UnsafeMutableRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.initializeStyle()
}

@_cdecl("RenderObjectScion_isBlockLevelBox")
func RenderObjectScion_isBlockLevelBox(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isBlockLevelBox()
}

@_cdecl("RenderElementScion_paintAsInlineBlock")
func RenderElementScion_paintAsInlineBlock(
  _ elementRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ childPoint: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.paintAsInlineBlock(paintInfo: &paintInfo, childPoint: convertLayoutPointRaw(childPoint))
}

@_cdecl("RenderElementScion_setStyle")
func RenderElementScion_setStyle(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer,
  _ minimalStyleDifferenceRaw: UInt8
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  let style = convert_render_style(p: styleRaw)
  style.p = styleRaw
  let minimalStyleDifferenceRaw = StyleDifference(rawValue: minimalStyleDifferenceRaw)!
  element.setStyle(style: style, minimalStyleDifference: minimalStyleDifferenceRaw)
}

// C++'s AllParts has every bit set.
private func convertToScrollbarPart(_ part: UInt32) -> ScrollbarPart {
  return part == UInt32.max ? .AllParts : ScrollbarPart(rawValue: UInt16(part))
}

private func convertToStyleScrollbarState(_ s: StyleScrollbarStateRaw) -> StyleScrollbarState {
  return StyleScrollbarState(
    scrollbarPart: convertToScrollbarPart(s.scrollbarPart),
    hoveredPart: convertToScrollbarPart(s.hoveredPart),
    pressedPart: convertToScrollbarPart(s.pressedPart),
    orientation: s.isVertical ? .Vertical : .Horizontal,
    buttonsPlacement: ScrollbarButtonsPlacement(rawValue: s.buttonsPlacement)!,
    enabled: s.enabled,
    scrollCornerIsVisible: s.scrollCornerIsVisible
  )
}

@_cdecl("RenderElementScion_getUncachedPseudoStyle")
func RenderElementScion_getUncachedPseudoStyle(
  _ elementRaw: UnsafeMutableRawPointer, _ pseudoElementRequestRaw: PseudoElementRequestRaw,
  _ parentStyleRaw: UnsafeRawPointer?, _ ownStyleRaw: UnsafeRawPointer?
) -> UnsafeRawPointer? {
  let pseudoId = PseudoId(rawValue: pseudoElementRequestRaw.identifier.pseudoId)!
  let nameArgument = AtomStringWrapper(p: pseudoElementRequestRaw.identifier.nameArgument!)
  let pseudoElementIdentifier = Style.PseudoElementIdentifier(
    pseudoId: pseudoId, nameArgument: nameArgument)
  let scrollbarState =
    pseudoElementRequestRaw.scrollbarState.is_valid
    ? convertToStyleScrollbarState(pseudoElementRequestRaw.scrollbarState.value) : nil
  let pseudoElementRequest = Style.PseudoElementRequest(pseudoElementIdentifier, scrollbarState)
  let parentStyle = parentStyleRaw != nil ? convert_render_style(p: parentStyleRaw!) : nil
  let ownStyle = ownStyleRaw != nil ? convert_render_style(p: ownStyleRaw!) : nil
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  let uncachedPseudoStyle = element.getUncachedPseudoStyle(
    pseudoElementRequest: pseudoElementRequest, parentStyle: parentStyle, ownStyle: ownStyle)
  return uncachedPseudoStyle?.release()
}

@_cdecl("RenderElementScion_element")
func RenderElementScion_element(_ elementRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let renderElement = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return renderElement.element()?.p
}

@_cdecl("RenderElementScion_firstChild")
func RenderElementScion_firstChild(_ elementRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return wkRenderObject(element.firstChild())
}

@_cdecl("RenderElementScion_lastChild")
func RenderElementScion_lastChild(_ elementRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return wkRenderObject(element.lastChild())
}

@_cdecl("RenderElementScion_layoutBox")
func RenderElementScion_layoutBox(_ elementRaw: UnsafeRawPointer) -> UnsafeRawPointer? {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return object.layoutBox()?.p
}

@_cdecl("RenderElementScion_canContainFixedPositionObjects")
func RenderElementScion_canContainFixedPositionObjects(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.canContainFixedPositionObjects()
}

@_cdecl("RenderElementScion_canContainAbsolutelyPositionedObjects")
func RenderElementScion_canContainAbsolutelyPositionedObjects(_ elementRaw: UnsafeRawPointer)
  -> Bool
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.canContainAbsolutelyPositionedObjects()
}

@_cdecl("RenderElementScion_shouldApplyLayoutContainment")
func RenderElementScion_shouldApplyLayoutContainment(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.shouldApplyLayoutContainment()
}

@_cdecl("RenderElementScion_shouldApplySizeContainment")
func RenderElementScion_shouldApplySizeContainment(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.shouldApplySizeContainment()
}

@_cdecl("RenderElementScion_shouldApplyStyleContainment")
func RenderElementScion_shouldApplyStyleContainment(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.shouldApplyStyleContainment()
}

@_cdecl("RenderElementScion_shouldApplyPaintContainment")
func RenderElementScion_shouldApplyPaintContainment(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.shouldApplyPaintContainment()
}

@_cdecl("RenderElementScion_spellingErrorPseudoStyle")
func RenderElementScion_spellingErrorPseudoStyle(_ elementRaw: UnsafeRawPointer)
  -> UnsafeRawPointer?
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.spellingErrorPseudoStyle()?.p
}

@_cdecl("RenderElementScion_grammarErrorPseudoStyle")
func RenderElementScion_grammarErrorPseudoStyle(_ elementRaw: UnsafeRawPointer) -> UnsafeRawPointer?
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.grammarErrorPseudoStyle()?.p
}

@_cdecl("RenderElementScion_didAttachChild")
func RenderElementScion_didAttachChild(
  _ elementRaw: UnsafeMutableRawPointer, _ child: UnsafeMutableRawPointer
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.didAttachChild(child: createRenderObjectWrapperOrNative(child))
}

@_cdecl("RenderElementScion_moveLayers")
func RenderElementScion_moveLayers(
  _ elementRaw: UnsafeMutableRawPointer, _ newParentRaw: UnsafeMutableRawPointer
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.moveLayers(RenderLayerWrapper(p: newParentRaw))
}

@_cdecl("RenderElementScion_removeLayers")
func RenderElementScion_removeLayers(_ elementRaw: UnsafeMutableRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.removeLayers()
}

@_cdecl("RenderElementScion_setChildNeedsLayout")
func RenderElementScion_setChildNeedsLayout(
  _ elementRaw: UnsafeMutableRawPointer, _ markParents: Bool
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setChildNeedsLayout(markParents: markParents ? .MarkContainingBlockChain : .MarkOnlyThis)
}

@_cdecl("RenderElementScion_setOutOfFlowChildNeedsStaticPositionLayout")
func RenderElementScion_setOutOfFlowChildNeedsStaticPositionLayout(
  _ elementRaw: UnsafeMutableRawPointer
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setOutOfFlowChildNeedsStaticPositionLayout()
}

@_cdecl("RenderElementScion_layerParent")
func RenderElementScion_layerParent(_ elementRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  guard let layer = element.layerParent() else { return nil }
  assert(!layer.isNativeImpl())
  return layer.layerId()
}

@_cdecl("RenderElementScion_layerNextSibling")
func RenderElementScion_layerNextSibling(
  _ elementRaw: UnsafeRawPointer, _ parentLayerRaw: UnsafeMutableRawPointer
) -> UnsafeMutableRawPointer? {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  guard let layer = element.layerNextSibling(RenderLayerWrapper(p: parentLayerRaw)) else {
    return nil
  }
  assert(!layer.isNativeImpl())
  return layer.layerId()
}

@_cdecl("RenderElementScion_hasEligibleContainmentForSizeQuery")
func RenderElementScion_hasEligibleContainmentForSizeQuery(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasEligibleContainmentForSizeQuery()
}

@_cdecl("RenderElementScion_shouldApplyLayoutOrPaintContainment")
func RenderElementScion_shouldApplyLayoutOrPaintContainment(_ elementRaw: UnsafeRawPointer) -> Bool
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.shouldApplyLayoutOrPaintContainment()
}

@_cdecl("RenderElementScion_setNeedsSimplifiedNormalFlowLayout")
func RenderElementScion_setNeedsSimplifiedNormalFlowLayout(_ elementRaw: UnsafeMutableRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setNeedsSimplifiedNormalFlowLayout()
}

@_cdecl("RenderElementScion_layoutIfNeeded")
func RenderElementScion_layoutIfNeeded(_ objectRaw: UnsafeMutableRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  element.layoutIfNeeded()
}

@_cdecl("RenderElementScion_repaintAfterLayoutIfNeeded")
func RenderElementScion_repaintAfterLayoutIfNeeded(
  _ elementRaw: UnsafeMutableRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ repaintContainerIsScionView: Bool,
  _ requiresFullRepaint: Bool, _ oldRectsRaw: RepaintRectsRaw, _ newRectsRaw: RepaintRectsRaw
) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  var repaintContainer: RenderLayerModelObjectWrapper? = nil
  if repaintContainerIsScionView {
    repaintContainer = Unmanaged<RenderViewWrapper>.fromOpaque(repaintContainerRaw!)
      .takeUnretainedValue()
  } else if repaintContainerRaw != nil {
    repaintContainer =
      createRenderObjectWrapperOrNative(repaintContainerRaw!) as! RenderLayerModelObjectWrapper?
  }
  let oldRects = convertRepaintRects(oldRectsRaw)
  let newRects = convertRepaintRects(newRectsRaw)
  return element.repaintAfterLayoutIfNeeded(
    repaintContainer, requiresFullRepaint ? .Yes : .No, oldRects: oldRects, newRects: newRects)
}

@_cdecl("RenderElementScion_createsGroup")
func RenderElementScion_createsGroup(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.createsGroup()
}

@_cdecl("RenderElementScion_isTransparent")
func RenderElementScion_isTransparent(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.isTransparent()
}

@_cdecl("RenderElementScion_opacity")
func RenderElementScion_opacity(_ elementRaw: UnsafeRawPointer) -> Float32 {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.opacity()
}

@_cdecl("RenderElementScion_visibleToHitTesting")
func RenderElementScion_visibleToHitTesting(
  _ elementRaw: UnsafeRawPointer, _ requestRaw: OptionalHitTestRequestRaw
) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  let request = requestRaw.is_valid ? convertHitTestRequest(requestRaw.value) : nil
  return element.visibleToHitTesting(request: request)
}

@_cdecl("RenderElementScion_hasBackground")
func RenderElementScion_hasBackground(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasBackground()
}

@_cdecl("RenderElementScion_hasMask")
func RenderElementScion_hasMask(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasMask()
}

@_cdecl("RenderElementScion_hasClip")
func RenderElementScion_hasClip(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasClip()
}

@_cdecl("RenderElementScion_hasClipOrNonVisibleOverflow")
func RenderElementScion_hasClipOrNonVisibleOverflow(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasClipOrNonVisibleOverflow()
}

@_cdecl("RenderElementScion_hasClipPath")
func RenderElementScion_hasClipPath(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasClipPath()
}

@_cdecl("RenderElementScion_isViewTransitionRoot")
func RenderElementScion_isViewTransitionRoot(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.isViewTransitionRoot()
}

@_cdecl("RenderElementScion_requiresRenderingConsolidationForViewTransition")
func RenderElementScion_requiresRenderingConsolidationForViewTransition(
  _ elementRaw: UnsafeRawPointer
) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.requiresRenderingConsolidationForViewTransition()
}

@_cdecl("RenderElementScion_hasOutline")
func RenderElementScion_hasOutline(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasOutline()
}

@_cdecl("RenderElementScion_hasSelfPaintingLayer")
func RenderElementScion_hasSelfPaintingLayer(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasSelfPaintingLayer()
}

@_cdecl("RenderElementScion_checkForRepaintDuringLayout")
func RenderElementScion_checkForRepaintDuringLayout(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.checkForRepaintDuringLayout()
}

@_cdecl("RenderElementScion_absoluteAnchorRectWithScrollMargin")
func RenderElementScion_absoluteAnchorRectWithScrollMargin(
  _ elementRaw: UnsafeRawPointer, _ insideFixed: UnsafeMutablePointer<Bool>?
) -> MarginRectRaw {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  let (marginRect, insideFixedRet) = element.absoluteAnchorRectWithScrollMargin()
  if insideFixed != nil {
    insideFixed!.pointee = insideFixedRet
  }
  return MarginRectRaw(
    marginRect: convertLayoutRect(marginRect.marginRect),
    anchorRect: convertLayoutRect(marginRect.anchorRect))
}

@_cdecl("RenderElementScion_hasFilter")
func RenderElementScion_hasFilter(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasFilter()
}

@_cdecl("RenderElementScion_hasBackdropFilter")
func RenderElementScion_hasBackdropFilter(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasBackdropFilter()
}

@_cdecl("RenderElementScion_hasBlendMode")
func RenderElementScion_hasBlendMode(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasBlendMode()
}

@_cdecl("RenderElementScion_setIsContinuation")
func RenderElementScion_setIsContinuation(_ elementRaw: UnsafeRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setIsContinuation()
}

@_cdecl("RenderElementScion_setIsFirstLetter")
func RenderElementScion_setIsFirstLetter(_ elementRaw: UnsafeRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setIsFirstLetter()
}

@_cdecl("RenderElementScion_generatingElement")
func RenderElementScion_generatingElement(_ elementRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.generatingElement()?.p
}

@_cdecl("RenderElementScion_hasCounterNodeMap")
func RenderElementScion_hasCounterNodeMap(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasCounterNodeMap()
}

@_cdecl("RenderElementScion_setHasCounterNodeMap")
func RenderElementScion_setHasCounterNodeMap(_ elementRaw: UnsafeRawPointer, _ f: Bool) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setHasCounterNodeMap(f)
}

@_cdecl("RenderElementScion_hasContinuationChainNode")
func RenderElementScion_hasContinuationChainNode(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasContinuationChainNode()
}

@_cdecl("RenderElementScion_isContinuation")
func RenderElementScion_isContinuation(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.isContinuation()
}

func createRenderObjectWrapper(_ p: UnsafeMutableRawPointer) -> RenderObjectWrapper {
  assert(!wk_interop.RenderObject_isRenderView(p))
  if wk_interop.RenderObject_isRenderListBox(p) {
    return RenderListBoxWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderListItem(p) {
    return RenderListItemWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderSVGText(p) {
    assert(wk_interop.RenderObject_scion(p) == nil)
    return RenderSVGTextWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderFragmentedFlow(p) {
    assert(wk_interop.RenderObject_scion(p) == nil)
    return RenderFragmentedFlowWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderBlockFlow(p) {
    assert(wk_interop.RenderObject_scion(p) == nil)
    return RenderBlockFlowWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderFlexibleBox(p) {
    return RenderFlexibleBoxWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderBlock(p) {
    return RenderBlockWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderListMarker(p) {
    return RenderListMarkerWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderBox(p) {
    return RenderBoxWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderLineBreak(p) {
    return RenderLineBreakWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderInline(p) {
    assert(wk_interop.RenderObject_scion(p) == nil)
    return RenderInlineWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderElement(p) {
    return RenderElementWrapper(p: p)
  }
  if wk_interop.RenderObject_isRenderText(p) {
    assert(wk_interop.RenderObject_scion(p) == nil)
    return RenderTextWrapper(p: p)
  }
  return RenderObjectWrapper(p: p)
}

// Keep in sync with ScionElementWrapperType in Element.cpp.
enum ElementWrapperType: UInt8 {
  case Element
  case PseudoElement
  case TextControlInnerTextElement
  case HTMLDivElement
  case HTMLAreaElement
  case HTMLAnchorElement
  case HTMLBRElement
  case HTMLWBRElement
  case HTMLCanvasElement
  case HTMLIFrameElement
  case HTMLFrameOwnerElement
  case HTMLFrameSetElement
  case HTMLImageElement
  case HTMLInputElement
  case HTMLTextAreaElement
  case HTMLButtonElement
  case HTMLSelectElement
  case HTMLFormControlElement
  case HTMLLegendElement
  case HTMLMapElement
  case HTMLOListElement
  case HTMLUListElement
  case HTMLOptGroupElement
  case HTMLOptionElement
  case HTMLSlotElement
  case HTMLTableCellElement
  case HTMLTableColElement
  case HTMLTableElement
  case HTMLTablePartElement
  case HTMLDetailsElement
  case HTMLParagraphElement
  case HTMLHtmlElement
  case HTMLBodyElement
  case HTMLElement
  case SVGSVGElement
  case SVGGraphicsElement
  case SVGElement
}

// Wraps a C++ element in the Swift wrapper of its most derived class, so that as? and is work like
// dynamicDowncast and is<> upstream.
func createElementWrapper(_ p: UnsafeMutableRawPointer) -> ElementWrapper {
  switch ElementWrapperType(rawValue: wk_interop.Element_wrapperType(p))! {
  case .Element:
    return ElementWrapper(p: p)
  case .PseudoElement:
    return PseudoElementWrapper(p: p)
  case .TextControlInnerTextElement:
    return TextControlInnerTextElementWrapper(p: p)
  case .HTMLDivElement:
    return HTMLDivElementWrapper(p: p)
  case .HTMLAreaElement:
    return HTMLAreaElementWrapper(p: p)
  case .HTMLAnchorElement:
    return HTMLAnchorElementWrapper(p: p)
  case .HTMLBRElement:
    return HTMLBRElementWrapper(p: p)
  case .HTMLWBRElement:
    return HTMLWBRElementWrapper(p: p)
  case .HTMLCanvasElement:
    return HTMLCanvasElementWrapper(p: p)
  case .HTMLIFrameElement:
    return HTMLIFrameElementWrapper(p: p)
  case .HTMLFrameOwnerElement:
    return HTMLFrameOwnerElementWrapper(p: p)
  case .HTMLFrameSetElement:
    return HTMLFrameSetElementWrapper(p: p)
  case .HTMLImageElement:
    return HTMLImageElementWrapper(p: p)
  case .HTMLInputElement:
    return HTMLInputElementWrapper(p: p)
  case .HTMLTextAreaElement:
    return HTMLTextAreaElementWrapper(p: p)
  case .HTMLButtonElement:
    return HTMLButtonElementWrapper(p: p)
  case .HTMLSelectElement:
    return HTMLSelectElementWrapper(p: p)
  case .HTMLFormControlElement:
    return HTMLFormControlElementWrapper(p: p)
  case .HTMLLegendElement:
    return HTMLLegendElementWrapper(p: p)
  case .HTMLMapElement:
    return HTMLMapElementWrapper(p: p)
  case .HTMLOListElement:
    return HTMLOListElementWrapper(p: p)
  case .HTMLUListElement:
    return HTMLUListElementWrapper(p: p)
  case .HTMLOptGroupElement:
    return HTMLOptGroupElementWrapper(p: p)
  case .HTMLOptionElement:
    return HTMLOptionElementWrapper(p: p)
  case .HTMLSlotElement:
    return HTMLSlotElementWrapper(p: p)
  case .HTMLTableCellElement:
    return HTMLTableCellElementWrapper(p: p)
  case .HTMLTableColElement:
    return HTMLTableColElementWrapper(p: p)
  case .HTMLTableElement:
    return HTMLTableElementWrapper(p: p)
  case .HTMLTablePartElement:
    return HTMLTablePartElementWrapper(p: p)
  case .HTMLDetailsElement:
    return HTMLDetailsElementWrapper(p: p)
  case .HTMLParagraphElement:
    return HTMLParagraphElementWrapper(p: p)
  case .HTMLHtmlElement:
    return HTMLHtmlElement(p: p)
  case .HTMLBodyElement:
    return HTMLBodyElement(p: p)
  case .HTMLElement:
    return HTMLElementWrapper(p: p)
  case .SVGSVGElement:
    return SVGSVGElementWrapper(p: p)
  case .SVGGraphicsElement:
    return SVGGraphicsElementWrapper(p: p)
  case .SVGElement:
    return SVGElementWrapper(p: p)
  }
}

func createNodeWrapper(_ p: UnsafeMutableRawPointer) -> NodeWrapper {
  if wk_interop.Node_isTextNode(p) {
    return TextWrapper(p: p)
  }
  return wk_interop.Node_isElementNode(p) ? createElementWrapper(p) : NodeWrapper(p: p)
}

// Elements get their own wrapper type; other container nodes (documents, fragments) do not have one.
func createContainerNodeWrapper(_ p: UnsafeMutableRawPointer) -> ContainerNodeWrapper {
  return wk_interop.Node_isElementNode(p) ? createElementWrapper(p) : ContainerNodeWrapper(p: p)
}

func createHTMLElementWrapper(_ p: UnsafeMutableRawPointer) -> HTMLElementWrapper {
  return createElementWrapper(p) as! HTMLElementWrapper
}

@_cdecl("RenderElementScion_attachRendererInternal")
func RenderElementScion_attachRendererInternal(
  _ elementRaw: UnsafeMutableRawPointer, _ childRaw: UnsafeMutableRawPointer,
  _ beforeChildRaw: UnsafeMutableRawPointer?
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  let child = createRenderObjectWrapperOrNative(childRaw)
  let beforeChild = beforeChildRaw != nil ? createRenderObjectWrapperOrNative(beforeChildRaw!) : nil
  element.attachRendererInternal(child: child, beforeChild: beforeChild)
}

@_cdecl("RenderElementScion_detachRendererInternal")
func RenderElementScion_detachRendererInternal(
  _ elementRaw: UnsafeMutableRawPointer, _ rendererRaw: UnsafeMutableRawPointer
)
  -> UnsafeMutableRawPointer?
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  let renderer = createRenderObjectWrapperOrNative(rendererRaw)
  return wkRenderObject(element.detachRendererInternal(renderer: renderer))
}

@_cdecl("RenderElementScion_transformReferenceBoxRect")
func RenderElementScion_transformReferenceBoxRect(
  _ elementRaw: UnsafeRawPointer, _ styleRaw: UnsafeRawPointer
) -> FloatRectRaw {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  let style = convert_render_style(p: styleRaw)
  return toFloatRectRaw(element.transformReferenceBoxRect(style: style))
}

@_cdecl("RenderElementScion_backdropRenderer")
func RenderElementScion_backdropRenderer(_ elementRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer?
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  assert(element.backdropRenderer() == nil)
  return nil
}

@_cdecl("RenderElementScion_effectiveOverflowX")
func RenderElementScion_effectiveOverflowX(_ elementRaw: UnsafeRawPointer) -> UInt8 {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.effectiveOverflowX().rawValue
}

@_cdecl("RenderElementScion_effectiveOverflowY")
func RenderElementScion_effectiveOverflowY(_ elementRaw: UnsafeRawPointer) -> UInt8 {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.effectiveOverflowY().rawValue
}

@_cdecl("RenderElementScion_isWritingModeRoot")
func RenderElementScion_isWritingModeRoot(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.isWritingModeRoot()
}

@_cdecl("RenderElementScion_createsNewFormattingContext")
func RenderElementScion_createsNewFormattingContext(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.createsNewFormattingContext()
}

@_cdecl("RenderElementScion_hasCachedSVGResource")
func RenderElementScion_hasCachedSVGResource(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.hasCachedSVGResource()
}

@_cdecl("RenderElementScion_insertedIntoTree")
func RenderElementScion_insertedIntoTree(_ elementRaw: UnsafeMutableRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.insertedIntoTree()
}

@_cdecl("RenderElementScion_willBeRemovedFromTree")
func RenderElementScion_willBeRemovedFromTree(_ elementRaw: UnsafeMutableRawPointer) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.willBeRemovedFromTree()
}

@_cdecl("RenderElementScion_renderBlockHasRareData")
func RenderElementScion_renderBlockHasRareData(_ elementRaw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.renderBlockHasRareData
}

@_cdecl("RenderElementScion_didVisitSinceLayout")
func RenderElementScion_didVisitSinceLayout(_ elementRaw: UnsafeRawPointer, _ identifier: UInt32)
  -> Bool
{
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.didVisitSinceLayout(identifier)
}

@_cdecl("RenderElementScion_firstChildSlow")
func RenderElementScion_firstChildSlow(_ elementRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return wkRenderObject(element.firstChildSlow())
}

@_cdecl("RenderElementScion_setFirstChild")
func RenderElementScion_setFirstChild(
  _ elementRaw: UnsafeMutableRawPointer, _ firstChildRaw: UnsafeMutableRawPointer?
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setFirstChild(firstChildRaw != nil ? createRenderObjectWrapper(firstChildRaw!) : nil)
}

@_cdecl("RenderElementScion_setLastChild")
func RenderElementScion_setLastChild(
  _ elementRaw: UnsafeMutableRawPointer, _ lastChildRaw: UnsafeMutableRawPointer?
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.setLastChild(lastChildRaw != nil ? createRenderObjectWrapper(lastChildRaw!) : nil)
}

@_cdecl("RenderInlineScion_create")
func RenderInlineScion_create(
  _ typeRaw: UInt8, _ element: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  assert(typeRaw == 15)
  let renderBlockFlow = RenderInlineWrapper(
    type: .Inline, element: createElementWrapper(element), style: style)
  let unmanaged = Unmanaged.passRetained(renderBlockFlow)
  return unmanaged.toOpaque()
}

@_cdecl("RenderCounterScion_create")
func RenderCounterScion_create(_ document: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
  return Unmanaged.passRetained(RenderCounter(document: Document(document))).toOpaque()
}

@_cdecl("RenderDetailsMarkerScion_create")
func RenderDetailsMarkerScion_create(
  _ element: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let marker = RenderDetailsMarker(element: DetailsMarkerControlWrapper(p: element), style: style)
  return Unmanaged.passRetained(marker).toOpaque()
}

@_cdecl("RenderImageScion_create")
func RenderImageScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer,
  _ imageDevicePixelRatio: Float32
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderImageWrapper(
    .Image, createElementWrapper(elementRaw), style, imageDevicePixelRatio)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderQuoteScion_create")
func RenderQuoteScion_create(
  _ document: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer, _ quoteRaw: UInt8
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let quote = RenderQuoteWrapper(
    document: Document(document), style: style, quote: QuoteType(rawValue: quoteRaw)!)
  return Unmanaged.passRetained(quote).toOpaque()
}

@_cdecl("RenderInlineScion_createFromDocument")
func RenderInlineScion_createFromDocument(
  _ typeRaw: UInt8, _ document: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  assert(typeRaw == 15)
  let renderInline = RenderInlineWrapper(type: .Inline, document: Document(document), style: style)
  let unmanaged = Unmanaged.passRetained(renderInline)
  return unmanaged.toOpaque()
}

@_cdecl("RenderLineBreakScion_create")
func RenderLineBreakScion_create(
  _ isWBR: Bool, _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let element = createElementWrapper(elementRaw) as! HTMLElementWrapper
  assert(isWBR ? element is HTMLWBRElementWrapper : element is HTMLBRElementWrapper)
  let lineBreak = RenderLineBreakWrapper(element, style)
  let unmanaged = Unmanaged.passRetained(lineBreak)
  return unmanaged.toOpaque()
}

@_cdecl("RenderCombineTextScion_create")
func RenderCombineTextScion_create(_ textNode: UnsafeMutableRawPointer, _ text: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let renderCombineText = RenderCombineTextWrapper(
    TextWrapper(p: textNode), StringWrapper(p: wk_interop.String_new_copy(text), owner: true))
  let unmanaged = Unmanaged.passRetained(renderCombineText)
  return unmanaged.toOpaque()
}

@_cdecl("RenderTextFragmentScion_create")
func RenderTextFragmentScion_create(
  _ textNode: UnsafeMutableRawPointer, _ text: UnsafeRawPointer, _ startOffset: Int32,
  _ length: Int32
) -> UnsafeMutableRawPointer {
  let renderTextFragment = RenderTextFragmentWrapper(
    textNode: TextWrapper(p: textNode),
    text: StringWrapper(p: wk_interop.String_new_copy(text), owner: true),
    startOffset: startOffset, length: length)
  let unmanaged = Unmanaged.passRetained(renderTextFragment)
  return unmanaged.toOpaque()
}

@_cdecl("RenderTextFragmentScion_createFromDocument")
func RenderTextFragmentScion_createFromDocument(
  _ document: UnsafeMutableRawPointer, _ text: UnsafeRawPointer, _ startOffset: Int32,
  _ length: Int32
) -> UnsafeMutableRawPointer {
  let renderTextFragment = RenderTextFragmentWrapper(
    document: Document(document),
    text: StringWrapper(p: wk_interop.String_new_copy(text), owner: true),
    startOffset: startOffset, length: length)
  let unmanaged = Unmanaged.passRetained(renderTextFragment)
  return unmanaged.toOpaque()
}

@_cdecl("RenderTextFragmentScion_createFromContentString")
func RenderTextFragmentScion_createFromContentString(
  _ document: UnsafeMutableRawPointer, _ text: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let renderTextFragment = RenderTextFragmentWrapper(
    document: Document(document),
    text: StringWrapper(p: wk_interop.String_new_copy(text), owner: true))
  let unmanaged = Unmanaged.passRetained(renderTextFragment)
  return unmanaged.toOpaque()
}

@_cdecl("RenderMenuListScion_create")
func RenderMenuListScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let element = createElementWrapper(elementRaw) as! HTMLSelectElementWrapper
  let menuList = RenderMenuListWrapper(element: element, style: style)
  let unmanaged = Unmanaged.passRetained(menuList)
  return unmanaged.toOpaque()
}

@_cdecl("RenderMenuListScion_innerRenderer")
func RenderMenuListScion_innerRenderer(_ menuListRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer?
{
  let menuList = Unmanaged<RenderMenuListWrapper>.fromOpaque(menuListRaw).takeUnretainedValue()
  return wkRenderObject(menuList.innerRenderer())
}

@_cdecl("RenderMenuListScion_setInnerRenderer")
func RenderMenuListScion_setInnerRenderer(
  _ menuListRaw: UnsafeMutableRawPointer, _ innerRendererRaw: UnsafeMutableRawPointer
) {
  let menuList = Unmanaged<RenderMenuListWrapper>.fromOpaque(menuListRaw).takeUnretainedValue()
  menuList.setInnerRenderer(
    innerRenderer: createRenderObjectWrapperOrNative(innerRendererRaw) as! RenderBlockWrapper)
}

@_cdecl("RenderMenuListScion_setOptionsChanged")
func RenderMenuListScion_setOptionsChanged(_ menuListRaw: UnsafeMutableRawPointer, _ changed: Bool)
{
  let menuList = Unmanaged<RenderMenuListWrapper>.fromOpaque(menuListRaw).takeUnretainedValue()
  menuList.setOptionsChanged(changed)
}

@_cdecl("RenderMenuListScion_updateFromElement")
func RenderMenuListScion_updateFromElement(_ menuListRaw: UnsafeMutableRawPointer) {
  let menuList = Unmanaged<RenderMenuListWrapper>.fromOpaque(menuListRaw).takeUnretainedValue()
  menuList.updateFromElement()
}

@_cdecl("RenderMenuListScion_didAttachChild")
func RenderMenuListScion_didAttachChild(
  _ menuListRaw: UnsafeMutableRawPointer, _ childRaw: UnsafeMutableRawPointer
) {
  let menuList = Unmanaged<RenderMenuListWrapper>.fromOpaque(menuListRaw).takeUnretainedValue()
  menuList.didAttachChild(createRenderObjectWrapperOrNative(childRaw), nil)
}

@_cdecl("RenderTextScion_createAnonymous")
func RenderTextScion_createAnonymous(_ document: UnsafeMutableRawPointer, _ text: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let renderText = RenderTextWrapper(
    type: .Text, document: Document(document),
    text: StringWrapper(p: wk_interop.String_new_copy(text), owner: true))
  let unmanaged = Unmanaged.passRetained(renderText)
  return unmanaged.toOpaque()
}

@_cdecl("RenderButtonScion_create")
func RenderButtonScion_create(_ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let element = createElementWrapper(elementRaw) as! HTMLFormControlElementWrapper
  let button = RenderButtonWrapper(element, style)
  let unmanaged = Unmanaged.passRetained(button)
  return unmanaged.toOpaque()
}

@_cdecl("LegacyRenderSVGRootScion_create")
func LegacyRenderSVGRootScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let element = createElementWrapper(elementRaw) as! SVGSVGElementWrapper
  let renderer = LegacyRenderSVGRootWrapper(element, style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTextControlSingleLineScion_create")
func RenderTextControlSingleLineScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let element = createElementWrapper(elementRaw) as! HTMLInputElementWrapper
  let renderer = RenderTextControlSingleLineWrapper(
    type: .TextControlSingleLine, element: element, style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTextControlMultiLineScion_create")
func RenderTextControlMultiLineScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let element = createElementWrapper(elementRaw) as! HTMLTextAreaElementWrapper
  let renderer = RenderTextControlMultiLineWrapper(element, style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTextControlInnerBlockScion_create")
func RenderTextControlInnerBlockScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTextControlInnerBlockWrapper(createElementWrapper(elementRaw), style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTextControlInnerContainerScion_create")
func RenderTextControlInnerContainerScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTextControlInnerContainerWrapper(createElementWrapper(elementRaw), style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableScion_create")
func RenderTableScion_create(_ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableWrapper(
    type: .Table, element: createElementWrapper(elementRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableScion_createFromDocument")
func RenderTableScion_createFromDocument(
  _ documentRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableWrapper(type: .Table, document: Document(documentRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableSectionScion_create")
func RenderTableSectionScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableSectionWrapper(element: createElementWrapper(elementRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableSectionScion_createFromDocument")
func RenderTableSectionScion_createFromDocument(
  _ documentRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableSectionWrapper(document: Document(documentRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableRowScion_create")
func RenderTableRowScion_create(_ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableRowWrapper(element: createElementWrapper(elementRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableRowScion_createFromDocument")
func RenderTableRowScion_createFromDocument(
  _ documentRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableRowWrapper(document: Document(documentRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableCellScion_create")
func RenderTableCellScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableCellWrapper(element: createElementWrapper(elementRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableCellScion_createFromDocument")
func RenderTableCellScion_createFromDocument(
  _ documentRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableCellWrapper(document: Document(documentRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableColScion_create")
func RenderTableColScion_create(_ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableColWrapper(element: createElementWrapper(elementRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableColScion_createFromDocument")
func RenderTableColScion_createFromDocument(
  _ documentRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableColWrapper(document: Document(documentRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderTableCaptionScion_create")
func RenderTableCaptionScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderTableCaptionWrapper(element: createElementWrapper(elementRaw), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderMultiColumnFlowScion_create")
func RenderMultiColumnFlowScion_create(
  _ document: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let renderer = RenderMultiColumnFlowWrapper(document: Document(document), style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderMultiColumnSetScion_create")
func RenderMultiColumnSetScion_create(
  _ fragmentedFlowRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let fragmentedFlow =
    createRenderObjectWrapperOrNative(fragmentedFlowRaw) as! RenderFragmentedFlowWrapper
  let renderer = RenderMultiColumnSetWrapper(fragmentedFlow: fragmentedFlow, style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderMultiColumnSpannerPlaceholderScion_create")
func RenderMultiColumnSpannerPlaceholderScion_create(
  _ fragmentedFlowRaw: UnsafeMutableRawPointer, _ spannerRaw: UnsafeMutableRawPointer,
  _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let fragmentedFlow =
    createRenderObjectWrapperOrNative(fragmentedFlowRaw) as! RenderMultiColumnFlowWrapper
  let spanner = createRenderObjectWrapperOrNative(spannerRaw) as! RenderBoxWrapper
  let renderer = RenderMultiColumnSpannerPlaceholderWrapper(
    fragmentedFlow: fragmentedFlow, spanner: spanner, style: style)
  return Unmanaged.passRetained(renderer).toOpaque()
}

@_cdecl("RenderMultiColumnSpannerPlaceholderScion_setWk")
func RenderMultiColumnSpannerPlaceholderScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ placeholderRaw: UnsafeMutableRawPointer
) {
  let placeholder = Unmanaged<RenderMultiColumnSpannerPlaceholderWrapper>.fromOpaque(placeholderRaw)
    .takeUnretainedValue()
  placeholder.setWk(wk)
}

@_cdecl("RenderListItemScion_create")
func RenderListItemScion_create(_ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let listItem = RenderListItemWrapper(createElementWrapper(elementRaw), style)
  let unmanaged = Unmanaged.passRetained(listItem)
  return unmanaged.toOpaque()
}

@_cdecl("RenderListMarkerScion_create")
func RenderListMarkerScion_create(
  _ listItemRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let listItem = createRenderObjectWrapperOrNative(listItemRaw) as! RenderListItemWrapper
  assert(listItem.isNativeImpl())
  let marker = RenderListMarkerWrapper(listItem: listItem, style: style)
  let unmanaged = Unmanaged.passRetained(marker)
  return unmanaged.toOpaque()
}

@_cdecl("RenderFileUploadControlScion_create")
func RenderFileUploadControlScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> UnsafeMutableRawPointer {
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let fileUploadControl = RenderFileUploadControlWrapper(
    createElementWrapper(elementRaw) as! HTMLInputElementWrapper, style)
  let unmanaged = Unmanaged.passRetained(fileUploadControl)
  return unmanaged.toOpaque()
}

@_cdecl("RenderFlexibleBoxScion_create")
func RenderFlexibleBoxScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let flexibleBox = RenderFlexibleBoxWrapper(
    type: .FlexibleBox, element: createElementWrapper(elementRaw), style: style)
  let unmanaged = Unmanaged.passRetained(flexibleBox)
  return unmanaged.toOpaque()
}

@_cdecl("RenderGridScion_create")
func RenderGridScion_create(_ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let grid = RenderGridWrapper(element: createElementWrapper(elementRaw), style: style)
  let unmanaged = Unmanaged.passRetained(grid)
  return unmanaged.toOpaque()
}

@_cdecl("RenderDeprecatedFlexibleBoxScion_create")
func RenderDeprecatedFlexibleBoxScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let flexibleBox = RenderDeprecatedFlexibleBoxWrapper(
    element: createElementWrapper(elementRaw), style: style)
  let unmanaged = Unmanaged.passRetained(flexibleBox)
  return unmanaged.toOpaque()
}

@_cdecl("RenderHTMLCanvasScion_create")
func RenderHTMLCanvasScion_create(
  _ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let canvas = RenderHTMLCanvasWrapper(
    createElementWrapper(elementRaw) as! HTMLCanvasElementWrapper, style)
  let unmanaged = Unmanaged.passRetained(canvas)
  return unmanaged.toOpaque()
}

@_cdecl("RenderIFrameScion_create")
func RenderIFrameScion_create(_ elementRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let style = convert_render_style(p: styleRaw)
  style.pOwner = true
  let iframe = RenderIFrameWrapper(
    createElementWrapper(elementRaw) as! HTMLIFrameElementWrapper, style)
  let unmanaged = Unmanaged.passRetained(iframe)
  return unmanaged.toOpaque()
}

@_cdecl("RenderInlineScion_offsetForInFlowPositionedInline")
func RenderInlineScion_offsetForInFlowPositionedInline(
  _ inlineRaw: UnsafeRawPointer, _ childRaw: UnsafeMutableRawPointer?
) -> LayoutSizeRaw {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  let child =
    childRaw != nil ? createRenderObjectWrapperOrNative(childRaw!) as! RenderBoxWrapper? : nil
  let offset = inline.offsetForInFlowPositionedInline(child)
  return LayoutSizeRaw(width: offset.width().rawValue(), height: offset.height().rawValue())
}

@_cdecl("RenderInlineScion_linesBoundingBox")
func RenderInlineScion_linesBoundingBox(_ inlineRaw: UnsafeRawPointer) -> IntRectRaw {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  let r = inline.linesBoundingBox()
  return IntRectRaw(
    location: IntPointRaw(x: r.location.x, y: r.location.y),
    size: IntSizeRaw(width: r.size.width, height: r.size.height))
}

@_cdecl("RenderInlineScion_linesVisualOverflowBoundingBox")
func RenderInlineScion_linesVisualOverflowBoundingBox(_ inlineRaw: UnsafeRawPointer)
  -> LayoutRectRaw
{
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  return convertLayoutRect(inline.linesVisualOverflowBoundingBox())
}

@_cdecl("RenderInlineScion_offsetLeft")
func RenderInlineScion_offsetLeft(_ inlineRaw: UnsafeRawPointer) -> Int32 {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  return inline.offsetLeft().rawValue()
}

@_cdecl("RenderInlineScion_offsetTop")
func RenderInlineScion_offsetTop(_ inlineRaw: UnsafeRawPointer) -> Int32 {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  return inline.offsetTop().rawValue()
}

@_cdecl("RenderInlineScion_offsetWidth")
func RenderInlineScion_offsetWidth(_ inlineRaw: UnsafeRawPointer) -> Int32 {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  return inline.offsetWidth().rawValue()
}

@_cdecl("RenderInlineScion_offsetHeight")
func RenderInlineScion_offsetHeight(_ inlineRaw: UnsafeRawPointer) -> Int32 {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  return inline.offsetHeight().rawValue()
}

@_cdecl("RenderInlineScion_paint")
func RenderInlineScion_paint(
  _ inlineRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ paintOffset: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  inline.paint(paintInfo: &paintInfo, paintOffset: convertLayoutPointRaw(paintOffset))
}

@_cdecl("RenderInlineScion_rectsForRepaintingAfterLayout")
func RenderInlineScion_rectsForRepaintingAfterLayout(
  _ inlineRaw: UnsafeRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ repaintOutlineBounds: Bool
) -> RepaintRectsRaw {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  return rectsForRepaintingAfterLayoutImpl(inline, repaintContainerRaw, repaintOutlineBounds)
}

@_cdecl("RenderInlineScion_setWk")
func RenderInlineScion_setWk(_ wk: UnsafeMutableRawPointer, _ inlineRaw: UnsafeMutableRawPointer) {
  let inline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  inline.setWk(wk)
}

@_cdecl("RenderLineBreakScion_linesBoundingBox")
func RenderLineBreakScion_linesBoundingBox(_ lineBreakRaw: UnsafeRawPointer) -> IntRectRaw {
  let lineBreak = Unmanaged<RenderLineBreakWrapper>.fromOpaque(lineBreakRaw).takeUnretainedValue()
  let r = lineBreak.linesBoundingBox()
  return IntRectRaw(
    location: IntPointRaw(x: r.location.x, y: r.location.y),
    size: IntSizeRaw(width: r.size.width, height: r.size.height))
}

@_cdecl("RenderLineBreakScion_isBR")
func RenderLineBreakScion_isBR(_ lineBreakRaw: UnsafeRawPointer) -> Bool {
  let lineBreak = Unmanaged<RenderLineBreakWrapper>.fromOpaque(lineBreakRaw).takeUnretainedValue()
  return lineBreak.isBR()
}

@_cdecl("RenderLineBreakScion_isWBR")
func RenderLineBreakScion_isWBR(_ lineBreakRaw: UnsafeRawPointer) -> Bool {
  let lineBreak = Unmanaged<RenderLineBreakWrapper>.fromOpaque(lineBreakRaw).takeUnretainedValue()
  return lineBreak.isWBR()
}

@_cdecl("RenderLineBreakScion_setWk")
func RenderLineBreakScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ lineBreakRaw: UnsafeMutableRawPointer
) {
  let lineBreak = Unmanaged<RenderLineBreakWrapper>.fromOpaque(lineBreakRaw).takeUnretainedValue()
  lineBreak.setWk(wk)
}

@_cdecl("RenderWidgetScion_widget")
func RenderWidgetScion_widget(_ widgetRendererRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let renderWidget = Unmanaged<RenderWidgetWrapper>.fromOpaque(widgetRendererRaw)
    .takeUnretainedValue()
  return renderWidget.widget().map(widgetRaw)
}

@_cdecl("RenderWidgetScion_setWidget")
func RenderWidgetScion_setWidget(
  _ widgetRendererRaw: UnsafeMutableRawPointer, _ widgetRaw: UnsafeMutableRawPointer?
) {
  let renderWidget = Unmanaged<RenderWidgetWrapper>.fromOpaque(widgetRendererRaw)
    .takeUnretainedValue()
  renderWidget.setWidget(widgetRaw.map(createWidgetWrapper))
}

@_cdecl("RenderWidgetScion_updateWidgetPosition")
func RenderWidgetScion_updateWidgetPosition(_ widgetRendererRaw: UnsafeMutableRawPointer) -> UInt8 {
  let renderWidget = Unmanaged<RenderWidgetWrapper>.fromOpaque(widgetRendererRaw)
    .takeUnretainedValue()
  return renderWidget.updateWidgetPosition().rawValue
}

@_cdecl("RenderTextFragmentScion_firstLetter")
func RenderTextFragmentScion_firstLetter(_ textFragmentRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let textFragment = Unmanaged<RenderTextFragmentWrapper>.fromOpaque(textFragmentRaw)
    .takeUnretainedValue()
  return wkRenderObject(textFragment.firstLetter())
}

@_cdecl("RenderTextFragmentScion_setFirstLetter")
func RenderTextFragmentScion_setFirstLetter(
  _ textFragmentRaw: UnsafeMutableRawPointer, _ firstLetterRaw: UnsafeMutableRawPointer
) {
  let textFragment = Unmanaged<RenderTextFragmentWrapper>.fromOpaque(textFragmentRaw)
    .takeUnretainedValue()
  textFragment.setFirstLetter(
    firstLetter: createRenderObjectWrapperOrNative(firstLetterRaw) as! RenderBoxModelObjectWrapper)
}

@_cdecl("RenderButtonScion_updateFromElement")
func RenderButtonScion_updateFromElement(_ buttonRaw: UnsafeMutableRawPointer) {
  let button = Unmanaged<RenderButtonWrapper>.fromOpaque(buttonRaw).takeUnretainedValue()
  button.updateFromElement()
}

@_cdecl("RenderFileUploadControlScion_updateFromElement")
func RenderFileUploadControlScion_updateFromElement(_ fileUploadControlRaw: UnsafeMutableRawPointer)
{
  let fileUploadControl = Unmanaged<RenderFileUploadControlWrapper>.fromOpaque(
    fileUploadControlRaw
  ).takeUnretainedValue()
  fileUploadControl.updateFromElement()
}

@_cdecl("RenderFileUploadControlScion_fileTextValue")
func RenderFileUploadControlScion_fileTextValue(_ fileUploadControlRaw: UnsafeRawPointer)
  -> UnsafeRawPointer
{
  let fileUploadControl = Unmanaged<RenderFileUploadControlWrapper>.fromOpaque(
    fileUploadControlRaw
  ).takeUnretainedValue()
  return wk_interop.String_new_copy(fileUploadControl.fileTextValue().p)
}

@_cdecl("RenderButtonScion_innerRenderer")
func RenderButtonScion_innerRenderer(_ buttonRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let button = Unmanaged<RenderButtonWrapper>.fromOpaque(buttonRaw).takeUnretainedValue()
  return wkRenderObject(button.innerRenderer())
}

@_cdecl("RenderButtonScion_setInnerRenderer")
func RenderButtonScion_setInnerRenderer(
  _ buttonRaw: UnsafeMutableRawPointer, _ innerRendererRaw: UnsafeMutableRawPointer
) {
  let button = Unmanaged<RenderButtonWrapper>.fromOpaque(buttonRaw).takeUnretainedValue()
  button.setInnerRenderer(
    innerRenderer: createRenderObjectWrapperOrNative(innerRendererRaw) as! RenderBlockWrapper)
}

@_cdecl("RenderTextFragmentScion_canBeSelectionLeaf")
func RenderTextFragmentScion_canBeSelectionLeaf(_ textFragmentRaw: UnsafeRawPointer) -> Bool {
  let textFragment = Unmanaged<RenderTextFragmentWrapper>.fromOpaque(textFragmentRaw)
    .takeUnretainedValue()
  return textFragment.canBeSelectionLeaf()
}

@_cdecl("RenderTextFragmentScion_setAltText")
func RenderTextFragmentScion_setAltText(
  _ textFragmentRaw: UnsafeMutableRawPointer, _ altText: UnsafeRawPointer
) {
  let textFragment = Unmanaged<RenderTextFragmentWrapper>.fromOpaque(textFragmentRaw)
    .takeUnretainedValue()
  textFragment.setAltText(StringWrapper(p: wk_interop.String_new_copy(altText), owner: true))
}

@_cdecl("RenderCombineTextScion_isCombined")
func RenderCombineTextScion_isCombined(_ combineTextRaw: UnsafeRawPointer) -> Bool {
  let combineText = Unmanaged<RenderCombineTextWrapper>.fromOpaque(combineTextRaw)
    .takeUnretainedValue()
  return combineText.isCombined()
}

@_cdecl("RenderGridScion_dirtyGrid")
func RenderGridScion_dirtyGrid(_ gridRaw: UnsafeMutableRawPointer, _ subgridChanged: Bool) {
  let grid = Unmanaged<RenderGridWrapper>.fromOpaque(gridRaw).takeUnretainedValue()
  grid.dirtyGrid(subgridChanged: subgridChanged)
}

@_cdecl("RenderDeprecatedFlexibleBoxScion_setWk")
func RenderDeprecatedFlexibleBoxScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ flexibleBoxRaw: UnsafeMutableRawPointer
) {
  let flexibleBox = Unmanaged<RenderDeprecatedFlexibleBoxWrapper>.fromOpaque(flexibleBoxRaw)
    .takeUnretainedValue()
  flexibleBox.setWk(wk)
}

@_cdecl("RenderDeprecatedFlexibleBoxScion_isStretchingChildren")
func RenderDeprecatedFlexibleBoxScion_isStretchingChildren(_ flexibleBoxRaw: UnsafeRawPointer)
  -> Bool
{
  let flexibleBox = Unmanaged<RenderDeprecatedFlexibleBoxWrapper>.fromOpaque(flexibleBoxRaw)
    .takeUnretainedValue()
  return flexibleBox.isStretchingChildren()
}

@_cdecl("RenderGridScion_setWk")
func RenderGridScion_setWk(_ wk: UnsafeMutableRawPointer, _ gridRaw: UnsafeMutableRawPointer) {
  let grid = Unmanaged<RenderGridWrapper>.fromOpaque(gridRaw).takeUnretainedValue()
  grid.setWk(wk)
}

@_cdecl("RenderFlexibleBoxScion_clearCachedFlexItemIntrinsicContentLogicalHeight")
func RenderFlexibleBoxScion_clearCachedFlexItemIntrinsicContentLogicalHeight(
  _ flexBoxRaw: UnsafeMutableRawPointer, _ flexItemRaw: UnsafeRawPointer
) {
  let flexBox = Unmanaged<RenderFlexibleBoxWrapper>.fromOpaque(flexBoxRaw).takeUnretainedValue()
  flexBox.clearCachedFlexItemIntrinsicContentLogicalHeight(
    flexItem: createRenderObjectWrapperOrNative(UnsafeMutableRawPointer(mutating: flexItemRaw))
      as! RenderBoxWrapper)
}

@_cdecl("RenderFlexibleBoxScion_clearCachedMainSizeForFlexItem")
func RenderFlexibleBoxScion_clearCachedMainSizeForFlexItem(
  _ flexBoxRaw: UnsafeMutableRawPointer, _ flexItemRaw: UnsafeRawPointer
) {
  let flexBox = Unmanaged<RenderFlexibleBoxWrapper>.fromOpaque(flexBoxRaw).takeUnretainedValue()
  flexBox.clearCachedMainSizeForFlexItem(
    flexItem: createRenderObjectWrapperOrNative(UnsafeMutableRawPointer(mutating: flexItemRaw))
      as! RenderBoxWrapper)
}

@_cdecl("RenderFlexibleBoxScion_setWk")
func RenderFlexibleBoxScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ flexibleBoxRaw: UnsafeMutableRawPointer
) {
  let flexibleBox = Unmanaged<RenderFlexibleBoxWrapper>.fromOpaque(flexibleBoxRaw)
    .takeUnretainedValue()
  flexibleBox.setWk(wk)
}

@_cdecl("RenderListItemScion_computeMarkerStyle")
func RenderListItemScion_computeMarkerStyle(_ listItemRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let listItem = Unmanaged<RenderListItemWrapper>.fromOpaque(listItemRaw).takeUnretainedValue()
  let style = listItem.computeMarkerStyle()
  assert(style.p != nil && style.pOwner)
  style.pOwner = false
  return UnsafeMutableRawPointer(mutating: style.p!)
}

@_cdecl("RenderListItemScion_setNotInList")
func RenderListItemScion_setNotInList(_ listItemRaw: UnsafeMutableRawPointer, _ notInList: Bool) {
  let listItem = Unmanaged<RenderListItemWrapper>.fromOpaque(listItemRaw).takeUnretainedValue()
  listItem.setNotInList(notInList)
}

@_cdecl("RenderListItemScion_notInList")
func RenderListItemScion_notInList(_ listItemRaw: UnsafeRawPointer) -> Bool {
  let listItem = Unmanaged<RenderListItemWrapper>.fromOpaque(listItemRaw).takeUnretainedValue()
  return listItem.notInList()
}

@_cdecl("RenderListItemScion_updateListMarkerNumbers")
func RenderListItemScion_updateListMarkerNumbers(_ listItemRaw: UnsafeMutableRawPointer) {
  let listItem = Unmanaged<RenderListItemWrapper>.fromOpaque(listItemRaw).takeUnretainedValue()
  listItem.updateListMarkerNumbers()
}

@_cdecl("RenderListItemScion_markerRenderer")
func RenderListItemScion_markerRenderer(_ listItemRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer?
{
  let listItem = Unmanaged<RenderListItemWrapper>.fromOpaque(listItemRaw).takeUnretainedValue()
  return wkRenderObject(listItem.markerRenderer())
}

@_cdecl("RenderListItemScion_setMarkerRenderer")
func RenderListItemScion_setMarkerRenderer(
  _ listItemRaw: UnsafeMutableRawPointer, _ markerRaw: UnsafeMutableRawPointer
) {
  let listItem = Unmanaged<RenderListItemWrapper>.fromOpaque(listItemRaw).takeUnretainedValue()
  listItem.setMarkerRenderer(
    marker: createRenderObjectWrapperOrNative(markerRaw) as! RenderListMarkerWrapper)
}

@_cdecl("RenderListMarkerScion_isImage")
func RenderListMarkerScion_isImage(_ markerRaw: UnsafeRawPointer) -> Bool {
  let marker = Unmanaged<RenderListMarkerWrapper>.fromOpaque(markerRaw).takeUnretainedValue()
  return marker.isImage()
}

@_cdecl("RenderListMarkerScion_isInside")
func RenderListMarkerScion_isInside(_ markerRaw: UnsafeRawPointer) -> Bool {
  let marker = Unmanaged<RenderListMarkerWrapper>.fromOpaque(markerRaw).takeUnretainedValue()
  return marker.isInside()
}

@_cdecl("RenderListMarkerScion_listItem")
func RenderListMarkerScion_listItem(_ markerRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let marker = Unmanaged<RenderListMarkerWrapper>.fromOpaque(markerRaw).takeUnretainedValue()
  return wkRenderObject(marker.listItem())
}

@_cdecl("RenderListMarkerScion_textWithSuffix")
func RenderListMarkerScion_textWithSuffix(_ markerRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let marker = Unmanaged<RenderListMarkerWrapper>.fromOpaque(markerRaw).takeUnretainedValue()
  return wk_interop.StringView_new_copy(marker.textWithSuffix().p)
}

@_cdecl("RenderListMarkerScion_textWithoutSuffix")
func RenderListMarkerScion_textWithoutSuffix(_ markerRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let marker = Unmanaged<RenderListMarkerWrapper>.fromOpaque(markerRaw).takeUnretainedValue()
  return wk_interop.StringView_new_copy(marker.textWithoutSuffix().p)
}

@_cdecl("RenderTableScion_setWk")
func RenderTableScion_setWk(_ wk: UnsafeMutableRawPointer, _ raw: UnsafeMutableRawPointer) {
  let renderer = Unmanaged<RenderTableWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.setWk(wk)
}

@_cdecl("RenderTableSectionScion_setWk")
func RenderTableSectionScion_setWk(_ wk: UnsafeMutableRawPointer, _ raw: UnsafeMutableRawPointer) {
  let renderer = Unmanaged<RenderTableSectionWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.setWk(wk)
}

@_cdecl("RenderTableRowScion_setWk")
func RenderTableRowScion_setWk(_ wk: UnsafeMutableRawPointer, _ raw: UnsafeMutableRawPointer) {
  let renderer = Unmanaged<RenderTableRowWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.setWk(wk)
}

@_cdecl("RenderTableColScion_setWk")
func RenderTableColScion_setWk(_ wk: UnsafeMutableRawPointer, _ raw: UnsafeMutableRawPointer) {
  let renderer = Unmanaged<RenderTableColWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.setWk(wk)
}

@_cdecl("RenderTableScion_willInsertTableSection")
func RenderTableScion_willInsertTableSection(
  _ objectRaw: UnsafeMutableRawPointer, _ childRaw: UnsafeMutableRawPointer,
  _ beforeChildRaw: UnsafeMutableRawPointer?
) {
  let object = Unmanaged<RenderTableWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willInsertTableSection(
    child: createRenderObjectWrapperOrNative(childRaw) as! RenderTableSectionWrapper,
    beforeChild: beforeChildRaw.map { createRenderObjectWrapperOrNative($0) })
}

@_cdecl("RenderTableScion_willInsertTableColumn")
func RenderTableScion_willInsertTableColumn(
  _ objectRaw: UnsafeMutableRawPointer, _ childRaw: UnsafeMutableRawPointer,
  _ beforeChildRaw: UnsafeMutableRawPointer?
) {
  let object = Unmanaged<RenderTableWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willInsertTableColumn(
    child: createRenderObjectWrapperOrNative(childRaw) as! RenderTableColWrapper,
    beforeChild: beforeChildRaw.map { createRenderObjectWrapperOrNative($0) })
}

@_cdecl("RenderTableSectionScion_willInsertTableRow")
func RenderTableSectionScion_willInsertTableRow(
  _ objectRaw: UnsafeMutableRawPointer, _ childRaw: UnsafeMutableRawPointer,
  _ beforeChildRaw: UnsafeMutableRawPointer?
) {
  let object = Unmanaged<RenderTableSectionWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willInsertTableRow(
    child: createRenderObjectWrapperOrNative(childRaw) as! RenderTableRowWrapper,
    beforeChild: beforeChildRaw.map { createRenderObjectWrapperOrNative($0) })
}

@_cdecl("RenderTableRowScion_didInsertTableCell")
func RenderTableRowScion_didInsertTableCell(
  _ objectRaw: UnsafeMutableRawPointer, _ childRaw: UnsafeMutableRawPointer,
  _ beforeChildRaw: UnsafeMutableRawPointer?
) {
  let object = Unmanaged<RenderTableRowWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.didInsertTableCell(
    child: createRenderObjectWrapperOrNative(childRaw) as! RenderTableCellWrapper,
    beforeChild: beforeChildRaw.map { createRenderObjectWrapperOrNative($0) })
}

@_cdecl("RenderTableScion_borderBottom")
func RenderTableScion_borderBottom(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderBottom().rawValue()
}

@_cdecl("RenderTableScion_borderLeft")
func RenderTableScion_borderLeft(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderLeft().rawValue()
}

@_cdecl("RenderTableScion_borderRight")
func RenderTableScion_borderRight(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderRight().rawValue()
}

@_cdecl("RenderTableScion_borderTop")
func RenderTableScion_borderTop(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderTop().rawValue()
}

@_cdecl("RenderTableCellScion_intrinsicPaddingBefore")
func RenderTableCellScion_intrinsicPaddingBefore(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.intrinsicPaddingBefore().rawValue()
}

@_cdecl("RenderTableCellScion_intrinsicPaddingAfter")
func RenderTableCellScion_intrinsicPaddingAfter(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.intrinsicPaddingAfter().rawValue()
}

@_cdecl("RenderTableCellScion_colSpan")
func RenderTableCellScion_colSpan(_ objectRaw: UnsafeRawPointer) -> UInt32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.colSpan()
}

@_cdecl("RenderTableCellScion_rowSpan")
func RenderTableCellScion_rowSpan(_ objectRaw: UnsafeRawPointer) -> UInt32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.rowSpan()
}

@_cdecl("RenderTableCellScion_col")
func RenderTableCellScion_col(_ objectRaw: UnsafeRawPointer) -> UInt32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.col()
}

@_cdecl("RenderTableCellScion_rowIndex")
func RenderTableCellScion_rowIndex(_ objectRaw: UnsafeRawPointer) -> UInt32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.rowIndex()
}

@_cdecl("RenderTableCellScion_paddingTop")
func RenderTableCellScion_paddingTop(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.paddingTop().rawValue()
}

@_cdecl("RenderTableCellScion_paddingBottom")
func RenderTableCellScion_paddingBottom(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.paddingBottom().rawValue()
}

@_cdecl("RenderTableCellScion_paddingLeft")
func RenderTableCellScion_paddingLeft(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.paddingLeft().rawValue()
}

@_cdecl("RenderTableCellScion_paddingRight")
func RenderTableCellScion_paddingRight(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.paddingRight().rawValue()
}

@_cdecl("RenderTableCellScion_paddingBefore")
func RenderTableCellScion_paddingBefore(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.paddingBefore().rawValue()
}

@_cdecl("RenderTableCellScion_paddingAfter")
func RenderTableCellScion_paddingAfter(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.paddingAfter().rawValue()
}

@_cdecl("RenderTableCellScion_borderLeft")
func RenderTableCellScion_borderLeft(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderLeft().rawValue()
}

@_cdecl("RenderTableCellScion_borderRight")
func RenderTableCellScion_borderRight(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderRight().rawValue()
}

@_cdecl("RenderTableCellScion_borderTop")
func RenderTableCellScion_borderTop(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderTop().rawValue()
}

@_cdecl("RenderTableCellScion_borderBottom")
func RenderTableCellScion_borderBottom(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderBottom().rawValue()
}

@_cdecl("RenderTableCellScion_borderStart")
func RenderTableCellScion_borderStart(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderStart().rawValue()
}

@_cdecl("RenderTableCellScion_borderEnd")
func RenderTableCellScion_borderEnd(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderEnd().rawValue()
}

@_cdecl("RenderTableCellScion_borderBefore")
func RenderTableCellScion_borderBefore(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderBefore().rawValue()
}

@_cdecl("RenderTableCellScion_borderAfter")
func RenderTableCellScion_borderAfter(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.borderAfter().rawValue()
}

@_cdecl("RenderMultiColumnFlowScion_multiColumnBlockFlow")
func RenderMultiColumnFlowScion_multiColumnBlockFlow(_ objRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.multiColumnBlockFlow())
}

@_cdecl("RenderMultiColumnFlowScion_firstMultiColumnSet")
func RenderMultiColumnFlowScion_firstMultiColumnSet(_ objRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.firstMultiColumnSet())
}

@_cdecl("RenderMultiColumnFlowScion_lastMultiColumnSet")
func RenderMultiColumnFlowScion_lastMultiColumnSet(_ objRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.lastMultiColumnSet())
}

@_cdecl("RenderMultiColumnFlowScion_columnCount")
func RenderMultiColumnFlowScion_columnCount(_ objRaw: UnsafeRawPointer) -> UInt32 {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.columnCount()
}

@_cdecl("RenderMultiColumnFlowScion_columnWidth")
func RenderMultiColumnFlowScion_columnWidth(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.columnWidth().rawValue()
}

@_cdecl("RenderMultiColumnFlowScion_columnHeightAvailable")
func RenderMultiColumnFlowScion_columnHeightAvailable(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.columnHeightAvailable.rawValue()
}

@_cdecl("RenderMultiColumnFlowScion_inBalancingPass")
func RenderMultiColumnFlowScion_inBalancingPass(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.inBalancingPass
}

@_cdecl("RenderMultiColumnFlowScion_shouldRelayoutForPagination")
func RenderMultiColumnFlowScion_shouldRelayoutForPagination(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.shouldRelayoutForPagination()
}

@_cdecl("RenderMultiColumnFlowScion_progressionIsInline")
func RenderMultiColumnFlowScion_progressionIsInline(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.progressionIsInline()
}

@_cdecl("RenderMultiColumnFlowScion_progressionIsReversed")
func RenderMultiColumnFlowScion_progressionIsReversed(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.progressionIsReversed()
}

@_cdecl("RenderFragmentedFlowScion_invalidateFragments")
func RenderFragmentedFlowScion_invalidateFragments(
  _ objRaw: UnsafeMutableRawPointer, _ markingParents: UInt8
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  obj.invalidateFragments(markingParents: MarkingBehavior(rawValue: markingParents)!)
}

@_cdecl("RenderFragmentedFlowScion_hasFragments")
func RenderFragmentedFlowScion_hasFragments(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.hasFragments()
}

@_cdecl("RenderFragmentedFlowScion_hasValidFragmentInfo")
func RenderFragmentedFlowScion_hasValidFragmentInfo(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.hasValidFragmentInfo()
}

@_cdecl("RenderFragmentedFlowScion_fragmentsHaveUniformLogicalHeight")
func RenderFragmentedFlowScion_fragmentsHaveUniformLogicalHeight(_ objRaw: UnsafeRawPointer) -> Bool
{
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.fragmentsHaveUniformLogicalHeight
}

@_cdecl("RenderFragmentedFlowScion_pageLogicalSizeChanged")
func RenderFragmentedFlowScion_pageLogicalSizeChanged(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageLogicalSizeChanged
}

@_cdecl("RenderFragmentedFlowScion_removeFlowChildInfo")
func RenderFragmentedFlowScion_removeFlowChildInfo(
  _ objRaw: UnsafeMutableRawPointer, _ childRaw: UnsafeMutableRawPointer
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let child = createRenderObjectWrapperOrNative(childRaw) as! RenderElementWrapper
  obj.removeFlowChildInfo(child)
}

@_cdecl("RenderFragmentedFlowScion_repaintRectangleInFragments")
func RenderFragmentedFlowScion_repaintRectangleInFragments(
  _ objRaw: UnsafeRawPointer, _ repaintRect: LayoutRectRaw
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  obj.repaintRectangleInFragments(convertLayoutRect(repaintRect))
}

@_cdecl("RenderMultiColumnSetScion_nextSiblingMultiColumnSet")
func RenderMultiColumnSetScion_nextSiblingMultiColumnSet(_ objRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderMultiColumnSetWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.nextSiblingMultiColumnSet())
}

@_cdecl("RenderMultiColumnSetScion_previousSiblingMultiColumnSet")
func RenderMultiColumnSetScion_previousSiblingMultiColumnSet(_ objRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderMultiColumnSetWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.previousSiblingMultiColumnSet())
}

@_cdecl("RenderMultiColumnSetScion_containsRendererInFragmentedFlow")
func RenderMultiColumnSetScion_containsRendererInFragmentedFlow(
  _ objRaw: UnsafeRawPointer, _ rendererRaw: UnsafeMutableRawPointer
) -> Bool {
  let obj = Unmanaged<RenderMultiColumnSetWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let renderer = createRenderObjectWrapperOrNative(rendererRaw)
  return obj.containsRendererInFragmentedFlow(renderer: renderer)
}

@_cdecl("RenderBoxScion_hasTrimmedMargin")
func RenderBoxScion_hasTrimmedMargin(
  _ objRaw: UnsafeRawPointer, _ hasMarginTrimType: Bool, _ marginTrimTypeRaw: UInt8
) -> Bool {
  let obj = Unmanaged<RenderBoxWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.hasTrimmedMargin(
    marginTrimType: hasMarginTrimType ? MarginTrimType(rawValue: marginTrimTypeRaw) : nil)
}

@_cdecl("RenderBoxScion_previousSiblingBox")
func RenderBoxScion_previousSiblingBox(_ objRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let obj = Unmanaged<RenderBoxWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.previousSiblingBox())
}

@_cdecl("RenderBoxScion_previousInFlowSiblingBox")
func RenderBoxScion_previousInFlowSiblingBox(_ objRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderBoxWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.previousInFlowSiblingBox())
}

@_cdecl("RenderBlockFlowScion_setMultiColumnFlow")
func RenderBlockFlowScion_setMultiColumnFlow(
  _ objRaw: UnsafeMutableRawPointer, _ fragmentedFlowRaw: UnsafeMutableRawPointer
) {
  let obj = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let fragmentedFlow =
    createRenderObjectWrapperOrNative(fragmentedFlowRaw) as! RenderMultiColumnFlowWrapper
  obj.setMultiColumnFlow(fragmentedFlow: fragmentedFlow)
}

@_cdecl("RenderBlockFlowScion_clearMultiColumnFlow")
func RenderBlockFlowScion_clearMultiColumnFlow(_ objRaw: UnsafeMutableRawPointer) {
  let obj = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  obj.clearMultiColumnFlow()
}

@_cdecl("RenderLayerModelObjectScion_destroyLayer")
func RenderLayerModelObjectScion_destroyLayer(_ objRaw: UnsafeMutableRawPointer) {
  let obj = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  obj.destroyLayer()
}

@_cdecl("RenderBoxScion_shrinkToAvoidFloats")
func RenderBoxScion_shrinkToAvoidFloats(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderBoxWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.shrinkToAvoidFloats()
}

@_cdecl("RenderBoxScion_canBeProgramaticallyScrolled")
func RenderBoxScion_canBeProgramaticallyScrolled(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderBoxWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.canBeProgramaticallyScrolled()
}

@_cdecl("RenderElementScion_isFirstLetter")
func RenderElementScion_isFirstLetter(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderElementWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.isFirstLetter()
}

@_cdecl("RenderBoxModelObjectScion_paddingTop")
func RenderBoxModelObjectScion_paddingTop(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingTop().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_paddingBottom")
func RenderBoxModelObjectScion_paddingBottom(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingBottom().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_paddingLeft")
func RenderBoxModelObjectScion_paddingLeft(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingLeft().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_paddingRight")
func RenderBoxModelObjectScion_paddingRight(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingRight().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_paddingBefore")
func RenderBoxModelObjectScion_paddingBefore(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingBefore().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_paddingAfter")
func RenderBoxModelObjectScion_paddingAfter(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingAfter().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_paddingStart")
func RenderBoxModelObjectScion_paddingStart(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingStart().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_paddingEnd")
func RenderBoxModelObjectScion_paddingEnd(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.paddingEnd().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_marginLogicalHeight")
func RenderBoxModelObjectScion_marginLogicalHeight(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.marginLogicalHeight().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_marginLogicalWidth")
func RenderBoxModelObjectScion_marginLogicalWidth(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.marginLogicalWidth().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderAndPaddingLogicalLeft")
func RenderBoxModelObjectScion_borderAndPaddingLogicalLeft(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.borderAndPaddingLogicalLeft().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderAndPaddingLogicalRight")
func RenderBoxModelObjectScion_borderAndPaddingLogicalRight(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.borderAndPaddingLogicalRight().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderBefore")
func RenderBoxModelObjectScion_borderBefore(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.borderBefore().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderAfter")
func RenderBoxModelObjectScion_borderAfter(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.borderAfter().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderStart")
func RenderBoxModelObjectScion_borderStart(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.borderStart().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderEnd")
func RenderBoxModelObjectScion_borderEnd(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.borderEnd().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_firstLetterRemainingText")
func RenderBoxModelObjectScion_firstLetterRemainingText(_ objRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.firstLetterRemainingText())
}

@_cdecl("RenderFragmentedFlowScion_logicalWidthChangedInFragmentsForBlock")
func RenderFragmentedFlowScion_logicalWidthChangedInFragmentsForBlock(
  _ objRaw: UnsafeRawPointer, _ blockRaw: UnsafeMutableRawPointer,
  _ relayoutChildren: UnsafeMutablePointer<Bool>
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let block = createRenderObjectWrapperOrNative(blockRaw) as! RenderBlockWrapper
  obj.logicalWidthChangedInFragmentsForBlock(
    block: block, relayoutChildren: &relayoutChildren.pointee)
}

@_cdecl("RenderBoxScion_removeFloatingOrPositionedChildFromBlockLists")
func RenderBoxScion_removeFloatingOrPositionedChildFromBlockLists(_ objRaw: UnsafeMutableRawPointer)
{
  let obj = Unmanaged<RenderBoxWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  obj.removeFloatingOrPositionedChildFromBlockLists()
}

@_cdecl("RenderFragmentedFlowScion_offsetFromLogicalTopOfFirstFragment")
func RenderFragmentedFlowScion_offsetFromLogicalTopOfFirstFragment(
  _ objRaw: UnsafeRawPointer, _ currentBlockRaw: UnsafeMutableRawPointer?
) -> Int32 {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let currentBlock =
    currentBlockRaw != nil
    ? (createRenderObjectWrapperOrNative(currentBlockRaw!) as! RenderBlockWrapper) : nil
  return obj.offsetFromLogicalTopOfFirstFragment(currentBlock: currentBlock).rawValue()
}

@_cdecl("RenderObjectScion_isRenderFragmentContainer")
func RenderObjectScion_isRenderFragmentContainer(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.isRenderFragmentContainer()
}

@_cdecl("RenderObjectScion_isRenderMultiColumnSet")
func RenderObjectScion_isRenderMultiColumnSet(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderObjectWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.isRenderMultiColumnSet()
}

@_cdecl("RenderFragmentedFlowScion_pageLogicalHeightForOffset")
func RenderFragmentedFlowScion_pageLogicalHeightForOffset(
  _ objRaw: UnsafeRawPointer, _ offset: Int32
) -> Int32 {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageLogicalHeightForOffsetFromFragmentedFlow(
    offset: LayoutUnit.fromRawValue(value: offset)
  ).rawValue()
}

@_cdecl("RenderFragmentedFlowScion_pageRemainingLogicalHeightForOffset")
func RenderFragmentedFlowScion_pageRemainingLogicalHeightForOffset(
  _ objRaw: UnsafeRawPointer, _ offset: Int32, _ includePageBoundary: Bool
) -> Int32 {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageRemainingLogicalHeightForOffsetFromFragmentedFlow(
    offset: LayoutUnit.fromRawValue(value: offset),
    pageBoundaryRule: includePageBoundary ? .IncludePageBoundary : .ExcludePageBoundary
  ).rawValue()
}

@_cdecl("RenderFragmentedFlowScion_contentLogicalWidthOfFirstFragment")
func RenderFragmentedFlowScion_contentLogicalWidthOfFirstFragment(_ objRaw: UnsafeRawPointer)
  -> Int32
{
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.contentLogicalWidthOfFirstFragment().rawValue()
}

@_cdecl("RenderFragmentedFlowScion_contentLogicalHeightOfFirstFragment")
func RenderFragmentedFlowScion_contentLogicalHeightOfFirstFragment(_ objRaw: UnsafeRawPointer)
  -> Int32
{
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.contentLogicalHeightOfFirstFragment().rawValue()
}

@_cdecl("RenderMultiColumnFlowScion_setPageBreak")
func RenderMultiColumnFlowScion_setPageBreak(
  _ objRaw: UnsafeMutableRawPointer, _ blockRaw: UnsafeMutableRawPointer?, _ offset: Int32,
  _ spaceShortage: Int32
) {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let block =
    blockRaw != nil ? (createRenderObjectWrapperOrNative(blockRaw!) as! RenderBlockWrapper) : nil
  obj.setPageBreak(
    block!, offset: LayoutUnit.fromRawValue(value: offset),
    spaceShortage: LayoutUnit.fromRawValue(value: spaceShortage))
}

@_cdecl("RenderMultiColumnFlowScion_updateMinimumPageHeight")
func RenderMultiColumnFlowScion_updateMinimumPageHeight(
  _ objRaw: UnsafeMutableRawPointer, _ blockRaw: UnsafeMutableRawPointer?, _ offset: Int32,
  _ minHeight: Int32
) {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let block =
    blockRaw != nil ? (createRenderObjectWrapperOrNative(blockRaw!) as! RenderBlockWrapper) : nil
  obj.updateMinimumPageHeight(
    block!, offset: LayoutUnit.fromRawValue(value: offset),
    minHeight: LayoutUnit.fromRawValue(value: minHeight))
}

@_cdecl("RenderMultiColumnFlowScion_updateSpaceShortageForSizeContainment")
func RenderMultiColumnFlowScion_updateSpaceShortageForSizeContainment(
  _ objRaw: UnsafeMutableRawPointer, _ blockRaw: UnsafeMutableRawPointer?, _ offset: Int32,
  _ shortage: Int32
) {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let block =
    blockRaw != nil ? (createRenderObjectWrapperOrNative(blockRaw!) as! RenderBlockWrapper) : nil
  obj.updateSpaceShortageForSizeContainment(
    block: block!, offset: LayoutUnit.fromRawValue(value: offset),
    shortage: LayoutUnit.fromRawValue(value: shortage))
}

@_cdecl("RenderMultiColumnFlowScion_fragmentedFlowDescendantBoxLaidOut")
func RenderMultiColumnFlowScion_fragmentedFlowDescendantBoxLaidOut(
  _ objRaw: UnsafeMutableRawPointer, _ descendantRaw: UnsafeMutableRawPointer?
) {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let descendant =
    descendantRaw != nil
    ? (createRenderObjectWrapperOrNative(descendantRaw!) as! RenderBoxWrapper) : nil
  obj.fragmentedFlowDescendantBoxLaidOut(descendant: descendant!)
}

@_cdecl("RenderMultiColumnFlowScion_fragmentAtBlockOffset")
func RenderMultiColumnFlowScion_fragmentAtBlockOffset(
  _ objRaw: UnsafeRawPointer, _ boxRaw: UnsafeMutableRawPointer?, _ offset: Int32,
  _ extendLastFragment: Bool
) -> UnsafeMutableRawPointer? {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let box = boxRaw != nil ? (createRenderObjectWrapperOrNative(boxRaw!) as! RenderBoxWrapper) : nil
  return wkRenderObject(
    obj.fragmentAtBlockOffset(
      clampBox: box, offset: LayoutUnit.fromRawValue(value: offset),
      extendLastFragment: extendLastFragment))
}

@_cdecl("RenderMultiColumnFlowScion_isPageLogicalHeightKnown")
func RenderMultiColumnFlowScion_isPageLogicalHeightKnown(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.isPageLogicalHeightKnown()
}

@_cdecl("RenderMultiColumnFlowScion_shouldCheckColumnBreaks")
func RenderMultiColumnFlowScion_shouldCheckColumnBreaks(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.shouldCheckColumnBreaks()
}

@_cdecl("RenderMultiColumnFlowScion_setFragmentRangeForBox")
func RenderMultiColumnFlowScion_setFragmentRangeForBox(
  _ objRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer,
  _ startFragmentRaw: UnsafeMutableRawPointer?, _ endFragmentRaw: UnsafeMutableRawPointer?
) {
  let obj = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let box = createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper
  let startFragment =
    startFragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(startFragmentRaw!) as! RenderFragmentContainerWrapper)
    : nil
  let endFragment =
    endFragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(endFragmentRaw!) as! RenderFragmentContainerWrapper) : nil
  obj.setFragmentRangeForBox(box: box, startFragment: startFragment!, endFragment: endFragment!)
}

@_cdecl("RenderFragmentContainerScion_isFirstFragment")
func RenderFragmentContainerScion_isFirstFragment(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.isFirstFragment()
}

@_cdecl("RenderFragmentContainerScion_isLastFragment")
func RenderFragmentContainerScion_isLastFragment(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.isLastFragment()
}

@_cdecl("RenderFragmentContainerScion_fragmentedFlowPortionRect")
func RenderFragmentContainerScion_fragmentedFlowPortionRect(_ objRaw: UnsafeRawPointer)
  -> LayoutRectRaw
{
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return convertLayoutRect(obj.fragmentedFlowPortionRect())
}

@_cdecl("RenderFragmentContainerScion_fragmentedFlow")
func RenderFragmentContainerScion_fragmentedFlow(_ objRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return wkRenderObject(obj.fragmentedFlow())
}

@_cdecl("RenderFragmentContainerScion_isValid")
func RenderFragmentContainerScion_isValid(_ objRaw: UnsafeRawPointer) -> Bool {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.isValid
}

@_cdecl("RenderFragmentContainerScion_logicalTopOfFragmentedFlowContentRect")
func RenderFragmentContainerScion_logicalTopOfFragmentedFlowContentRect(
  _ objRaw: UnsafeRawPointer, _ rect: LayoutRectRaw
) -> Int32 {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.logicalTopOfFragmentedFlowContentRect(convertLayoutRect(rect)).rawValue()
}

@_cdecl("RenderFragmentContainerScion_logicalBottomOfFragmentedFlowContentRect")
func RenderFragmentContainerScion_logicalBottomOfFragmentedFlowContentRect(
  _ objRaw: UnsafeRawPointer, _ rect: LayoutRectRaw
) -> Int32 {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.logicalBottomOfFragmentedFlowContentRect(convertLayoutRect(rect)).rawValue()
}

@_cdecl("RenderFragmentContainerScion_pageLogicalWidth")
func RenderFragmentContainerScion_pageLogicalWidth(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageLogicalWidth().rawValue()
}

@_cdecl("RenderFragmentContainerScion_pageLogicalHeight")
func RenderFragmentContainerScion_pageLogicalHeight(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageLogicalHeight().rawValue()
}

@_cdecl("RenderFragmentContainerScion_logicalHeightOfAllFragmentedFlowContent")
func RenderFragmentContainerScion_logicalHeightOfAllFragmentedFlowContent(
  _ objRaw: UnsafeRawPointer
) -> Int32 {
  let obj = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.logicalHeightOfAllFragmentedFlowContent().rawValue()
}

@_cdecl("RenderMultiColumnSetScion_pageLogicalWidth")
func RenderMultiColumnSetScion_pageLogicalWidth(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderMultiColumnSetWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageLogicalWidth().rawValue()
}

@_cdecl("RenderMultiColumnSetScion_pageLogicalHeight")
func RenderMultiColumnSetScion_pageLogicalHeight(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderMultiColumnSetWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageLogicalHeight().rawValue()
}

@_cdecl("RenderMultiColumnSetScion_logicalHeightOfAllFragmentedFlowContent")
func RenderMultiColumnSetScion_logicalHeightOfAllFragmentedFlowContent(_ objRaw: UnsafeRawPointer)
  -> Int32
{
  let obj = Unmanaged<RenderMultiColumnSetWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.logicalHeightOfAllFragmentedFlowContent().rawValue()
}

@_cdecl("RenderMultiColumnSetScion_pageLogicalTopForOffset")
func RenderMultiColumnSetScion_pageLogicalTopForOffset(_ objRaw: UnsafeRawPointer, _ offset: Int32)
  -> Int32
{
  let obj = Unmanaged<RenderMultiColumnSetWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.pageLogicalTopForOffset(offset: LayoutUnit.fromRawValue(value: offset)).rawValue()
}

@_cdecl("RenderFragmentedFlowScion_clearFragmentsOverflow")
func RenderFragmentedFlowScion_clearFragmentsOverflow(
  _ objRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let box = createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper
  obj.clearFragmentsOverflow(box)
}

@_cdecl("RenderFragmentedFlowScion_addFragmentsVisualEffectOverflow")
func RenderFragmentedFlowScion_addFragmentsVisualEffectOverflow(
  _ objRaw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let box = createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper
  obj.addFragmentsVisualEffectOverflow(box: box)
}

@_cdecl("RenderFragmentedFlowScion_addFragmentsVisualOverflowFromTheme")
func RenderFragmentedFlowScion_addFragmentsVisualOverflowFromTheme(
  _ objRaw: UnsafeMutableRawPointer, _ blockRaw: UnsafeMutableRawPointer
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  let block = createRenderObjectWrapperOrNative(blockRaw) as! RenderBlockWrapper
  obj.addFragmentsVisualOverflowFromTheme(block: block)
}

@_cdecl("RenderBlockScion_offsetFromLogicalTopOfFirstPage")
func RenderBlockScion_offsetFromLogicalTopOfFirstPage(_ objRaw: UnsafeRawPointer) -> Int32 {
  let obj = Unmanaged<RenderBlockWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return obj.offsetFromLogicalTopOfFirstPage().rawValue()
}

@_cdecl("LegacyRenderSVGRootScion_layout")
func LegacyRenderSVGRootScion_layout(_ objRaw: UnsafeMutableRawPointer) {
  let obj = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  obj.layout()
}

@_cdecl("RenderFragmentedFlowScion_collectLayerFragments")
func RenderFragmentedFlowScion_collectLayerFragments(
  _ objRaw: UnsafeRawPointer, _ layerFragmentsRaw: UnsafeMutableRawPointer,
  _ layerBoundingBox: LayoutRectRaw, _ dirtyRect: LayoutRectRaw
) {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  // Start from the fragments already collected, so that the maximum fragment count applies.
  let existingCount = Int(wk_interop.LayerFragments_size(layerFragmentsRaw))
  var layerFragments: LayerFragments = []
  for _ in 0..<existingCount {
    layerFragments.append(LayerFragment())
  }
  obj.collectLayerFragments(
    &layerFragments, layerBoundingBox: convertLayoutRect(layerBoundingBox),
    dirtyRect: convertLayoutRect(dirtyRect))
  var index = existingCount
  while index < layerFragments.count {
    let fragment = layerFragments[index]
    wk_interop.LayerFragments_append(
      layerFragmentsRaw, fragment.paginationOffset.width().rawValue(),
      fragment.paginationOffset.height().rawValue(), fragment.paginationClip.x().rawValue(),
      fragment.paginationClip.y().rawValue(), fragment.paginationClip.width().rawValue(),
      fragment.paginationClip.height().rawValue())
    index += 1
  }
}

@_cdecl("RenderFragmentedFlowScion_fragmentsBoundingBox")
func RenderFragmentedFlowScion_fragmentsBoundingBox(
  _ objRaw: UnsafeMutableRawPointer, _ layerBoundingBox: LayoutRectRaw
) -> LayoutRectRaw {
  let obj = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(objRaw).takeUnretainedValue()
  return convertLayoutRect(
    obj.fragmentsBoundingBox(layerBoundingBox: convertLayoutRect(layerBoundingBox)))
}

@_cdecl("RenderTableCaptionScion_insertedIntoTree")
func RenderTableCaptionScion_insertedIntoTree(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderTableCaptionWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.insertedIntoTree()
}

@_cdecl("RenderTableCaptionScion_willBeRemovedFromTree")
func RenderTableCaptionScion_willBeRemovedFromTree(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderTableCaptionWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willBeRemovedFromTree()
}

@_cdecl("RenderTableCellScion_row")
func RenderTableCellScion_row(_ cellRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let cell = Unmanaged<RenderTableCellWrapper>.fromOpaque(cellRaw).takeUnretainedValue()
  return wkRenderObject(cell.row())
}

@_cdecl("RenderTableCellScion_nextCell")
func RenderTableCellScion_nextCell(_ cellRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let cell = Unmanaged<RenderTableCellWrapper>.fromOpaque(cellRaw).takeUnretainedValue()
  return wkRenderObject(cell.nextCell())
}

@_cdecl("RenderTableCellScion_previousCell")
func RenderTableCellScion_previousCell(_ cellRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let cell = Unmanaged<RenderTableCellWrapper>.fromOpaque(cellRaw).takeUnretainedValue()
  return wkRenderObject(cell.previousCell())
}

@_cdecl("RenderTableCellScion_willBeRemovedFromTree")
func RenderTableCellScion_willBeRemovedFromTree(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willBeRemovedFromTree()
}

@_cdecl("RenderTableColScion_isTableColumnGroupWithColumnChildren")
func RenderTableColScion_isTableColumnGroupWithColumnChildren(_ objectRaw: UnsafeMutableRawPointer)
  -> Bool
{
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isTableColumnGroupWithColumnChildren()
}

@_cdecl("RenderTableColScion_isTableColumn")
func RenderTableColScion_isTableColumn(_ objectRaw: UnsafeMutableRawPointer) -> Bool {
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isTableColumn()
}

@_cdecl("RenderTableColScion_isTableColumnGroup")
func RenderTableColScion_isTableColumnGroup(_ objectRaw: UnsafeMutableRawPointer) -> Bool {
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isTableColumnGroup()
}

@_cdecl("RenderTableColScion_isChildAllowed")
func RenderTableColScion_isChildAllowed(
  _ objectRaw: UnsafeRawPointer, _ childRaw: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer
) -> Bool {
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  let style = convert_render_style(p: styleRaw)
  return object.isChildAllowed(createRenderObjectWrapperOrNative(childRaw), style)
}

@_cdecl("RenderTableColScion_canHaveChildren")
func RenderTableColScion_canHaveChildren(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.canHaveChildren()
}

@_cdecl("RenderTableColScion_insertedIntoTree")
func RenderTableColScion_insertedIntoTree(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.insertedIntoTree()
}

@_cdecl("RenderTableColScion_willBeRemovedFromTree")
func RenderTableColScion_willBeRemovedFromTree(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willBeRemovedFromTree()
}

@_cdecl("RenderTableRowScion_firstCell")
func RenderTableRowScion_firstCell(_ rowRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let row = Unmanaged<RenderTableRowWrapper>.fromOpaque(rowRaw).takeUnretainedValue()
  return wkRenderObject(row.firstCell())
}

@_cdecl("RenderTableRowScion_lastCell")
func RenderTableRowScion_lastCell(_ rowRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let row = Unmanaged<RenderTableRowWrapper>.fromOpaque(rowRaw).takeUnretainedValue()
  return wkRenderObject(row.lastCell())
}

@_cdecl("RenderTableRowScion_nextRow")
func RenderTableRowScion_nextRow(_ rowRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let row = Unmanaged<RenderTableRowWrapper>.fromOpaque(rowRaw).takeUnretainedValue()
  return wkRenderObject(row.nextRow())
}

@_cdecl("RenderTableRowScion_previousRow")
func RenderTableRowScion_previousRow(_ rowRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let row = Unmanaged<RenderTableRowWrapper>.fromOpaque(rowRaw).takeUnretainedValue()
  return wkRenderObject(row.previousRow())
}

@_cdecl("RenderTableRowScion_willBeRemovedFromTree")
func RenderTableRowScion_willBeRemovedFromTree(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderTableRowWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willBeRemovedFromTree()
}

@_cdecl("RenderTableSectionScion_firstRow")
func RenderTableSectionScion_firstRow(_ sectionRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let section = Unmanaged<RenderTableSectionWrapper>.fromOpaque(sectionRaw).takeUnretainedValue()
  return wkRenderObject(section.firstRow())
}

@_cdecl("RenderTableSectionScion_lastRow")
func RenderTableSectionScion_lastRow(_ sectionRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let section = Unmanaged<RenderTableSectionWrapper>.fromOpaque(sectionRaw).takeUnretainedValue()
  return wkRenderObject(section.lastRow())
}

@_cdecl("RenderTableSectionScion_willBeRemovedFromTree")
func RenderTableSectionScion_willBeRemovedFromTree(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<RenderTableSectionWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.willBeRemovedFromTree()
}

@_cdecl("RenderListMarkerScion_setWk")
func RenderListMarkerScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ markerRaw: UnsafeMutableRawPointer
) {
  let marker = Unmanaged<RenderListMarkerWrapper>.fromOpaque(markerRaw).takeUnretainedValue()
  marker.setWk(wk)
}

@_cdecl("LegacyRenderSVGRootScion_setWk")
func LegacyRenderSVGRootScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ rootRaw: UnsafeMutableRawPointer
) {
  let root = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(rootRaw).takeUnretainedValue()
  root.setWk(wk)
}

@_cdecl("LegacyRenderSVGRootScion_computeFloatVisibleRectInContainer")
func LegacyRenderSVGRootScion_computeFloatVisibleRectInContainer(
  _ rootRaw: UnsafeRawPointer, _ rectRaw: UnsafeMutablePointer<FloatRectRaw>,
  _ containerRaw: UnsafeRawPointer?, _ contextRaw: VisibleRectContextRaw
) -> Bool {
  let root = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(rootRaw).takeUnretainedValue()
  let container =
    containerRaw.map {
      createRenderObjectWrapperOrNative(UnsafeMutableRawPointer(mutating: $0))
        as! RenderLayerModelObjectWrapper
    }
  let r = rectRaw.pointee
  guard
    let result = root.computeFloatVisibleRectInContainer(
      FloatRectWrapper(x: r.x, y: r.y, width: r.width, height: r.height), container,
      convertVisibleRectContext(contextRaw))
  else {
    return false
  }
  rectRaw.pointee = FloatRectRaw(
    x: result.x(), y: result.y(), width: result.width(), height: result.height())
  return true
}

@_cdecl("LegacyRenderSVGRootScion_isLayoutSizeChanged")
func LegacyRenderSVGRootScion_isLayoutSizeChanged(_ rootRaw: UnsafeRawPointer) -> Bool {
  let root = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(rootRaw).takeUnretainedValue()
  return root.isLayoutSizeChanged
}

@_cdecl("LegacyRenderSVGRootScion_isInLayout")
func LegacyRenderSVGRootScion_isInLayout(_ rootRaw: UnsafeRawPointer) -> Bool {
  let root = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(rootRaw).takeUnretainedValue()
  return root.isInLayout()
}

@_cdecl("LegacyRenderSVGRootScion_localToBorderBoxTransform")
func LegacyRenderSVGRootScion_localToBorderBoxTransform(
  _ rootRaw: UnsafeRawPointer, _ transform: UnsafeMutablePointer<Float64>
) {
  let root = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(rootRaw).takeUnretainedValue()
  let t = root.localToBorderBoxTransform
  transform[0] = t.a()
  transform[1] = t.b()
  transform[2] = t.c()
  transform[3] = t.d()
  transform[4] = t.e()
  transform[5] = t.f()
}

@_cdecl("LegacyRenderSVGRootScion_localToParentTransform")
func LegacyRenderSVGRootScion_localToParentTransform(
  _ rootRaw: UnsafeRawPointer, _ transform: UnsafeMutablePointer<Float64>
) {
  let root = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(rootRaw).takeUnretainedValue()
  let t = root.localToParentTransform()
  transform[0] = t.a()
  transform[1] = t.b()
  transform[2] = t.c()
  transform[3] = t.d()
  transform[4] = t.e()
  transform[5] = t.f()
}

@_cdecl("RenderImageScion_setWk")
func RenderImageScion_setWk(_ wk: UnsafeMutableRawPointer, _ imageRaw: UnsafeMutableRawPointer) {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  image.setWk(wk)
}

@_cdecl("RenderImageScion_setImageResource")
func RenderImageScion_setImageResource(
  _ imageRaw: UnsafeMutableRawPointer, _ imageResourceRaw: UnsafeMutableRawPointer
) {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  image.setImageResource(RenderImageResource(p: imageResourceRaw))
}

@_cdecl("RenderImageScion_intrinsicSizeChanged")
func RenderImageScion_intrinsicSizeChanged(_ imageRaw: UnsafeMutableRawPointer) {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  image.intrinsicSizeChanged()
}

@_cdecl("RenderImageScion_paint")
func RenderImageScion_paint(
  _ imageRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ paintOffset: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  image.paint(paintInfo: &paintInfo, paintOffset: convertLayoutPointRaw(paintOffset))
}

@_cdecl("RenderImageScion_setImageSizeForAltText")
func RenderImageScion_setImageSizeForAltText(
  _ imageRaw: UnsafeMutableRawPointer, _ newImageRaw: UnsafeMutableRawPointer?
) -> UInt8 {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  return image.setImageSizeForAltText(newImageRaw.map { CachedImageWrapper(p: $0) }).rawValue
}

@_cdecl("RenderImageScion_notifyFinished")
func RenderImageScion_notifyFinished(
  _ imageRaw: UnsafeMutableRawPointer, _ newImageRaw: UnsafeMutableRawPointer
) {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  image.notifyFinished(CachedResourceWrapper(p: newImageRaw))
}

@_cdecl("RenderImageScion_imageChanged")
func RenderImageScion_imageChanged(
  _ imageRaw: UnsafeMutableRawPointer, _ newImage: UnsafeRawPointer?, _ hasRect: Bool,
  _ rect: IntRectRaw
) {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  image.imageChanged(newImage, hasRect ? convertIntRect(rect) : nil)
}

@_cdecl("RenderImageScion_imageResource")
func RenderImageScion_imageResource(_ imageRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(imageRaw).takeUnretainedValue()
  return image.imageResource().p
}

@_cdecl("RenderHTMLCanvasScion_setWk")
func RenderHTMLCanvasScion_setWk(
  _ wk: UnsafeMutableRawPointer, _ canvasRaw: UnsafeMutableRawPointer
) {
  let canvas = Unmanaged<RenderHTMLCanvasWrapper>.fromOpaque(canvasRaw).takeUnretainedValue()
  canvas.setWk(wk)
}

@_cdecl("RenderReplacedScion_intrinsicSize")
func RenderReplacedScion_intrinsicSize(_ replacedRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let replaced = Unmanaged<RenderReplacedWrapper>.fromOpaque(replacedRaw).takeUnretainedValue()
  let size = replaced.intrinsicSize()
  return LayoutSizeRaw(width: size.width().rawValue(), height: size.height().rawValue())
}

@_cdecl("RenderReplacedScion_replacedContentRect")
func RenderReplacedScion_replacedContentRect(_ replacedRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let replaced = Unmanaged<RenderReplacedWrapper>.fromOpaque(replacedRaw).takeUnretainedValue()
  return convertLayoutRect(replaced.replacedContentRect())
}

@_cdecl("RenderReplacedScion_selectionRectForRepaint")
func RenderReplacedScion_selectionRectForRepaint(
  _ replacedRaw: UnsafeMutableRawPointer, _ repaintContainerRaw: UnsafeMutableRawPointer?,
  _ clipToVisibleContent: Bool
) -> LayoutRectRaw {
  let replaced = Unmanaged<RenderReplacedWrapper>.fromOpaque(replacedRaw).takeUnretainedValue()
  let repaintContainer =
    repaintContainerRaw != nil
    ? createRenderObjectWrapperOrNative(repaintContainerRaw!) as! RenderLayerModelObjectWrapper?
    : nil
  return convertLayoutRect(
    replaced.selectionRectForRepaint(
      repaintContainer: repaintContainer, clipToVisibleContent: clipToVisibleContent))
}

@_cdecl("RenderReplacedScion_paint")
func RenderReplacedScion_paint(
  _ replacedRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ paintOffset: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let replaced = Unmanaged<RenderReplacedWrapper>.fromOpaque(replacedRaw).takeUnretainedValue()
  replaced.paint(paintInfo: &paintInfo, paintOffset: convertLayoutPointRaw(paintOffset))
}

@_cdecl("RenderIFrameScion_setWk")
func RenderIFrameScion_setWk(_ wk: UnsafeMutableRawPointer, _ iframeRaw: UnsafeMutableRawPointer) {
  let iframe = Unmanaged<RenderIFrameWrapper>.fromOpaque(iframeRaw).takeUnretainedValue()
  iframe.setWk(wk)
}

@_cdecl("RenderBoxModelObjectScion_hasAcceleratedCompositing")
func RenderBoxModelObjectScion_hasAcceleratedCompositing(_ boxModelObjectRaw: UnsafeRawPointer)
  -> Bool
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.hasAcceleratedCompositing()
}

@_cdecl("RenderBoxModelObjectScion_offsetForInFlowPosition")
func RenderBoxModelObjectScion_offsetForInFlowPosition(_ boxModelObjectRaw: UnsafeRawPointer)
  -> LayoutSizeRaw
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  let position = boxModelObject.offsetForInFlowPosition()
  return LayoutSizeRaw(width: position.width().rawValue(), height: position.height().rawValue())
}

@_cdecl("RenderBoxModelObjectScion_borderAndPaddingLogicalWidth")
func RenderBoxModelObjectScion_borderAndPaddingLogicalWidth(
  _ boxModelObjectRaw: UnsafeRawPointer
) -> Int32 {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderAndPaddingLogicalWidth().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_verticalMarginExtent")
func RenderBoxModelObjectScion_verticalMarginExtent(_ boxModelObjectRaw: UnsafeRawPointer) -> Int32
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.verticalMarginExtent().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_horizontalMarginExtent")
func RenderBoxModelObjectScion_horizontalMarginExtent(_ boxModelObjectRaw: UnsafeRawPointer)
  -> Int32
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.horizontalMarginExtent().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_setFirstLetterRemainingText")
func RenderBoxModelObjectScion_setFirstLetterRemainingText(
  _ boxModelObjectRaw: UnsafeMutableRawPointer, _ remainingTextRaw: UnsafeMutableRawPointer
) {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  boxModelObject.setFirstLetterRemainingText(
    remainingText: createRenderObjectWrapperOrNative(remainingTextRaw) as! RenderTextFragmentWrapper
  )
}

@_cdecl("RenderBoxModelObjectScion_borderTop")
func RenderBoxModelObjectScion_borderTop(_ boxModelObjectRaw: UnsafeRawPointer) -> Int32 {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderTop().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderBottom")
func RenderBoxModelObjectScion_borderBottom(_ boxModelObjectRaw: UnsafeRawPointer) -> Int32 {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderBottom().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderLeft")
func RenderBoxModelObjectScion_borderLeft(_ boxModelObjectRaw: UnsafeRawPointer) -> Int32 {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderLeft().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderRight")
func RenderBoxModelObjectScion_borderRight(_ boxModelObjectRaw: UnsafeRawPointer) -> Int32 {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderRight().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderAndPaddingLogicalHeight")
func RenderBoxModelObjectScion_borderAndPaddingLogicalHeight(_ boxModelObjectRaw: UnsafeRawPointer)
  -> Int32
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderAndPaddingLogicalHeight().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_horizontalBorderAndPaddingExtent")
func RenderBoxModelObjectScion_horizontalBorderAndPaddingExtent(
  _ boxModelObjectRaw: UnsafeRawPointer
) -> Int32 {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.horizontalBorderAndPaddingExtent().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderAndPaddingBefore")
func RenderBoxModelObjectScion_borderAndPaddingBefore(_ boxModelObjectRaw: UnsafeRawPointer)
  -> Int32
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderAndPaddingBefore().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderAndPaddingAfter")
func RenderBoxModelObjectScion_borderAndPaddingAfter(_ boxModelObjectRaw: UnsafeRawPointer) -> Int32
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderAndPaddingAfter().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_borderLogicalLeft")
func RenderBoxModelObjectScion_borderLogicalLeft(_ boxModelObjectRaw: UnsafeRawPointer) -> Int32 {
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return boxModelObject.borderLogicalLeft().rawValue()
}

@_cdecl("RenderBoxModelObjectScion_continuation")
func RenderBoxModelObjectScion_continuation(_ boxModelObjectRaw: UnsafeMutableRawPointer)
  -> UnsafeMutableRawPointer?
{
  let boxModelObject =
    createRenderObjectWrapperOrNative(boxModelObjectRaw) as! RenderBoxModelObjectWrapper
  return wkRenderObject(boxModelObject.continuation())
}

@_cdecl("RenderBoxModelObjectScion_continuationForHandle")
func RenderBoxModelObjectScion_continuationForHandle(_ boxModelObjectRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let boxModelObject = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(boxModelObjectRaw)
    .takeUnretainedValue()
  return wkRenderObject(boxModelObject.continuation())
}

@_cdecl("RenderBoxModelObjectScion_inlineContinuation")
func RenderBoxModelObjectScion_inlineContinuation(_ boxModelObjectRaw: UnsafeMutableRawPointer)
  -> UnsafeMutableRawPointer?
{
  let boxModelObject =
    createRenderObjectWrapperOrNative(boxModelObjectRaw) as! RenderBoxModelObjectWrapper
  return wkRenderObject(boxModelObject.inlineContinuation())
}

@_cdecl("RenderBoxModelObjectScion_insertIntoContinuationChainAfter")
func RenderBoxModelObjectScion_insertIntoContinuationChainAfter(
  _ boxModelObjectRaw: UnsafeMutableRawPointer, _ afterRendererRaw: UnsafeMutableRawPointer
) {
  let boxModelObject =
    createRenderObjectWrapperOrNative(boxModelObjectRaw) as! RenderBoxModelObjectWrapper
  let afterRenderer =
    createRenderObjectWrapperOrNative(afterRendererRaw) as! RenderBoxModelObjectWrapper
  boxModelObject.insertIntoContinuationChainAfter(afterRenderer: afterRenderer)
}

@_cdecl("RenderBoxModelObjectScion_removeFromContinuationChain")
func RenderBoxModelObjectScion_removeFromContinuationChain(
  _ boxModelObjectRaw: UnsafeMutableRawPointer
) {
  let boxModelObject =
    createRenderObjectWrapperOrNative(boxModelObjectRaw) as! RenderBoxModelObjectWrapper
  boxModelObject.removeFromContinuationChain()
}

@_cdecl("RenderBoxScion_requiresLayerWithScrollableArea")
func RenderBoxScion_requiresLayerWithScrollableArea(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.requiresLayerWithScrollableArea()
}

@_cdecl("RenderBoxScion_backgroundIsKnownToBeOpaqueInRect")
func RenderBoxScion_backgroundIsKnownToBeOpaqueInRect(
  _ boxRaw: UnsafeRawPointer, _ localRect: LayoutRectRaw
) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.backgroundIsKnownToBeOpaqueInRect(convertLayoutRect(localRect))
}

@_cdecl("RenderBoxScion_width")
func RenderBoxScion_width(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.width().rawValue()
}

@_cdecl("RenderBoxScion_height")
func RenderBoxScion_height(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.height().rawValue()
}

@_cdecl("RenderBoxScion_x")
func RenderBoxScion_x(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.x().rawValue()
}

@_cdecl("RenderBoxScion_y")
func RenderBoxScion_y(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.y().rawValue()
}

@_cdecl("RenderBoxScion_setXLayoutUnit")
func RenderBoxScion_setXLayoutUnit(_ boxRaw: UnsafeMutableRawPointer, _ xRaw: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setX(x: LayoutUnit.fromRawValue(value: xRaw))
}

@_cdecl("RenderBoxScion_setYLayoutUnit")
func RenderBoxScion_setYLayoutUnit(_ boxRaw: UnsafeMutableRawPointer, _ yRaw: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setY(y: LayoutUnit.fromRawValue(value: yRaw))
}

@_cdecl("RenderBoxScion_logicalTop")
func RenderBoxScion_logicalTop(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.logicalTop().rawValue()
}

@_cdecl("RenderBoxScion_setLogicalTop")
func RenderBoxScion_setLogicalTop(_ boxRaw: UnsafeMutableRawPointer, _ top: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setLogicalTop(top: LayoutUnit.fromRawValue(value: top))
}

@_cdecl("RenderBoxScion_setLogicalHeight")
func RenderBoxScion_setLogicalHeight(_ boxRaw: UnsafeMutableRawPointer, _ height: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setLogicalHeight(size: LayoutUnit.fromRawValue(value: height))
}

@_cdecl("RenderBoxScion_setLogicalLocation")
func RenderBoxScion_setLogicalLocation(
  _ boxRaw: UnsafeMutableRawPointer, _ location: LayoutPointRaw
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setLogicalLocation(location: convertLayoutPointRaw(location))
}

@_cdecl("RenderBoxScion_logicalLeft")
func RenderBoxScion_logicalLeft(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.logicalLeft().rawValue()
}

@_cdecl("RenderBoxScion_logicalWidth")
func RenderBoxScion_logicalWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.logicalWidth().rawValue()
}

@_cdecl("RenderBoxScion_setOverridingLogicalHeight")
func RenderBoxScion_setOverridingLogicalHeight(_ boxRaw: UnsafeMutableRawPointer, _ height: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setOverridingLogicalHeight(height: LayoutUnit.fromRawValue(value: height))
}

@_cdecl("RenderBoxScion_setOverridingLogicalWidth")
func RenderBoxScion_setOverridingLogicalWidth(_ boxRaw: UnsafeMutableRawPointer, _ width: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setOverridingLogicalWidth(width: LayoutUnit.fromRawValue(value: width))
}

@_cdecl("RenderBoxScion_logicalHeight")
func RenderBoxScion_logicalHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.logicalHeight().rawValue()
}

@_cdecl("RenderBoxScion_location")
func RenderBoxScion_location(_ boxRaw: UnsafeRawPointer) -> LayoutPointRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let point = box.location()
  return LayoutPointRaw(x: point.x.rawValue(), y: point.y.rawValue())
}

@_cdecl("RenderBoxScion_absoluteContentQuad")
func RenderBoxScion_absoluteContentQuad(_ boxRaw: UnsafeRawPointer) -> FloatQuadRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertFloatQuad(box.absoluteContentQuad())
}

@_cdecl("RenderBoxScion_contentBoxLocation")
func RenderBoxScion_contentBoxLocation(_ boxRaw: UnsafeRawPointer) -> LayoutPointRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let point = box.contentBoxLocation()
  return LayoutPointRaw(x: point.x.rawValue(), y: point.y.rawValue())
}

@_cdecl("RenderBoxScion_locationOffset")
func RenderBoxScion_locationOffset(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let size = box.locationOffset()
  return LayoutSizeRaw(width: size.width().rawValue(), height: size.height().rawValue())
}

@_cdecl("RenderBoxScion_size")
func RenderBoxScion_size(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let layoutSize = box.size()
  return LayoutSizeRaw(width: layoutSize.width().rawValue(), height: layoutSize.height().rawValue())
}

@_cdecl("RenderBoxScion_frameRect")
func RenderBoxScion_frameRect(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.frameRect())
}

@_cdecl("RenderBoxScion_borderBoundingBox")
func RenderBoxScion_borderBoundingBox(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.borderBoundingBox())
}

@_cdecl("RenderBoxScion_scrollLeft")
func RenderBoxScion_scrollLeft(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.scrollLeft()
}

@_cdecl("RenderBoxScion_scrollTop")
func RenderBoxScion_scrollTop(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.scrollTop()
}

@_cdecl("RenderBoxScion_borderBoxRect")
func RenderBoxScion_borderBoxRect(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.borderBoxRect())
}

@_cdecl("RenderBoxScion_computedCSSContentBoxRect")
func RenderBoxScion_computedCSSContentBoxRect(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.computedCSSContentBoxRect())
}

@_cdecl("RenderBoxScion_firstChildBox")
func RenderBoxScion_firstChildBox(_ boxRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return wkRenderObject(box.firstChildBox())
}

@_cdecl("RenderBoxScion_nextSiblingBox")
func RenderBoxScion_nextSiblingBox(_ boxRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return wkRenderObject(box.nextSiblingBox())
}

@_cdecl("RenderBoxScion_nextInFlowSiblingBox")
func RenderBoxScion_nextInFlowSiblingBox(_ boxRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return wkRenderObject(box.nextInFlowSiblingBox())
}

@_cdecl("RenderBoxScion_layoutOverflowRect")
func RenderBoxScion_layoutOverflowRect(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.layoutOverflowRect())
}

@_cdecl("RenderBoxScion_visualOverflowRect")
func RenderBoxScion_visualOverflowRect(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.visualOverflowRect())
}

@_cdecl("RenderBoxScion_applyTransform")
func RenderBoxScion_applyTransform(
  _ boxRaw: UnsafeRawPointer, _ t: UnsafeMutableRawPointer, _ styleRaw: UnsafeRawPointer,
  _ boundingBoxRaw: FloatRectRaw, _ optionsRaw: UInt8
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  var transform = TransformationMatrix(t, false)
  let style = convert_render_style(p: styleRaw)
  let boundingBox = toFloatRect(boundingBoxRaw)
  let options = RenderStyleWrapper.TransformOperationOption(rawValue: optionsRaw)
  box.applyTransform(
    transform: &transform, style: style, boundingBox: boundingBox, options: options)
}

@_cdecl("RenderBoxScion_paddingBoxRect")
func RenderBoxScion_paddingBoxRect(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.paddingBoxRect())
}

@_cdecl("RenderBoxScion_paddingBoxRectIncludingScrollbar")
func RenderBoxScion_paddingBoxRectIncludingScrollbar(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.paddingBoxRectIncludingScrollbar())
}

@_cdecl("RenderBoxScion_contentBoxRect")
func RenderBoxScion_contentBoxRect(_ boxRaw: UnsafeRawPointer) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutRect(box.contentBoxRect())
}

@_cdecl("RenderBoxScion_offsetWidth")
func RenderBoxScion_offsetWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.offsetWidth().rawValue()
}

@_cdecl("RenderBoxScion_offsetHeight")
func RenderBoxScion_offsetHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.offsetHeight().rawValue()
}

@_cdecl("RenderBoxScion_clientWidth")
func RenderBoxScion_clientWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.clientWidth().rawValue()
}

@_cdecl("RenderBoxScion_clientHeight")
func RenderBoxScion_clientHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.clientHeight().rawValue()
}

@_cdecl("RenderBoxScion_clientLogicalWidth")
func RenderBoxScion_clientLogicalWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.clientLogicalWidth().rawValue()
}

@_cdecl("RenderBoxScion_clientLogicalHeight")
func RenderBoxScion_clientLogicalHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.clientLogicalHeight().rawValue()
}

@_cdecl("RenderBoxScion_setMarginLeft")
func RenderBoxScion_setMarginLeft(_ boxRaw: UnsafeMutableRawPointer, _ marginRaw: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let margin = LayoutUnit.fromRawValue(value: marginRaw)
  box.setMarginLeft(margin: margin)
}

@_cdecl("RenderBoxScion_setMarginRight")
func RenderBoxScion_setMarginRight(_ boxRaw: UnsafeMutableRawPointer, _ marginRaw: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let margin = LayoutUnit.fromRawValue(value: marginRaw)
  box.setMarginRight(margin: margin)
}

@_cdecl("RenderBoxScion_marginBefore")
func RenderBoxScion_marginBefore(_ boxRaw: UnsafeRawPointer, overrideStyleRaw: UnsafeRawPointer?)
  -> Int32
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let margin = box.marginBefore(
    otherStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil)
  return margin.rawValue()
}

@_cdecl("RenderBoxScion_isGridItem")
func RenderBoxScion_isGridItem(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isGridItem()
}

@_cdecl("RenderBoxScion_isFlexItem")
func RenderBoxScion_isFlexItem(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isFlexItem()
}

@_cdecl("RenderBoxScion_marginEnd")
func RenderBoxScion_marginEnd(_ boxRaw: UnsafeRawPointer, _ overrideStyleRaw: UnsafeRawPointer?)
  -> Int32
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.marginEnd(
    otherStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil
  ).rawValue()
}

@_cdecl("RenderBoxScion_marginLogicalLeft")
func RenderBoxScion_marginLogicalLeft(
  _ boxRaw: UnsafeRawPointer, _ overrideStyleRaw: UnsafeRawPointer?
) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.marginLogicalLeft(
    overrideStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil
  ).rawValue()
}

@_cdecl("RenderBoxScion_setMarginStart")
func RenderBoxScion_setMarginStart(
  _ boxRaw: UnsafeMutableRawPointer, _ value: Int32, _ overrideStyleRaw: UnsafeRawPointer?
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setMarginStart(
    value: LayoutUnit.fromRawValue(value: value),
    overrideStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil)
}

@_cdecl("RenderBoxScion_setMarginEnd")
func RenderBoxScion_setMarginEnd(
  _ boxRaw: UnsafeMutableRawPointer, _ value: Int32, _ overrideStyleRaw: UnsafeRawPointer?
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setMarginEnd(
    value: LayoutUnit.fromRawValue(value: value),
    overrideStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil)
}

@_cdecl("RenderBlockScion_lineHeight")
func RenderBlockScion_lineHeight(
  _ blockRaw: UnsafeRawPointer, _ firstLine: Bool, _ direction: UInt8, _ linePositionMode: UInt8
) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.lineHeight(
    firstLine: firstLine, direction: LineDirectionMode(rawValue: direction)!,
    linePositionMode: LinePositionMode(rawValue: linePositionMode)!
  ).rawValue()
}

@_cdecl("RenderBoxScion_marginStart")
func RenderBoxScion_marginStart(_ boxRaw: UnsafeRawPointer, overrideStyleRaw: UnsafeRawPointer?)
  -> Int32
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let margin = box.marginStart(
    otherStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil)
  return margin.rawValue()
}

@_cdecl("RenderBoxScion_setMarginBefore")
func RenderBoxScion_setMarginBefore(
  _ boxRaw: UnsafeMutableRawPointer, _ valueRaw: Int32, _ overrideStyleRaw: UnsafeRawPointer?
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setMarginBefore(
    value: LayoutUnit.fromRawValue(value: valueRaw),
    overrideStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil)
}

@_cdecl("RenderBoxScion_setMarginAfter")
func RenderBoxScion_setMarginAfter(
  _ boxRaw: UnsafeMutableRawPointer, _ valueRaw: Int32, _ overrideStyleRaw: UnsafeRawPointer?
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setMarginAfter(
    value: LayoutUnit.fromRawValue(value: valueRaw),
    overrideStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil)
}

func convertFloatPoint(_ p: FloatPointRaw) -> FloatPoint {
  return FloatPoint(x: p.x, y: p.y)
}

func convertFloatQuad(_ q: FloatQuadRaw) -> FloatQuad {
  return FloatQuad(
    convertFloatPoint(q.p1), convertFloatPoint(q.p2), convertFloatPoint(q.p3),
    convertFloatPoint(q.p4))
}

@_cdecl("RenderBoxScion_hitTestClipPath")
func RenderBoxScion_hitTestClipPath(
  _ boxRaw: UnsafeRawPointer, _ hitTestLocationRaw: HitTestLocationRaw,
  _ accumulatedOffsetRaw: LayoutPointRaw
) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let hitTestLocation = convertHitTestLocation(hitTestLocationRaw)
  let accumulatedOffset = convertLayoutPointRaw(accumulatedOffsetRaw)
  return box.hitTestClipPath(hitTestLocation, accumulatedOffset)
}

@_cdecl("RenderBoxScion_minPreferredLogicalWidth")
func RenderBoxScion_minPreferredLogicalWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.minPreferredLogicalWidth().rawValue()
}

@_cdecl("RenderBoxScion_maxPreferredLogicalWidth")
func RenderBoxScion_maxPreferredLogicalWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.maxPreferredLogicalWidth().rawValue()
}

@_cdecl("RenderBoxScion_computeAndSetBlockDirectionMargins")
func RenderBoxScion_computeAndSetBlockDirectionMargins(
  _ boxRaw: UnsafeMutableRawPointer, _ containingBlockRaw: UnsafeMutableRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.computeAndSetBlockDirectionMargins(
    containingBlock: createRenderObjectWrapperOrNative(containingBlockRaw) as! RenderBlockWrapper)
}

@_cdecl("RenderBoxScion_borderBoxRectInFragment")
func RenderBoxScion_borderBoxRectInFragment(
  _ boxRaw: UnsafeRawPointer, _ fragmentRaw: UnsafeMutableRawPointer?,
  _ cacheRenderBoxFragmentInfo: Bool
) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let fragment =
    fragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(fragmentRaw!) as! RenderFragmentContainerWrapper) : nil
  return convertLayoutRect(
    box.borderBoxRectInFragment(
      fragment: fragment,
      flags: cacheRenderBoxFragmentInfo
        ? .CacheRenderBoxFragmentInfo : .DoNotCacheRenderBoxFragmentInfo))
}

@_cdecl("RenderBoxScion_localRectsForRepaint")
func RenderBoxScion_localRectsForRepaint(_ boxRaw: UnsafeRawPointer, _ repaintOutlineBounds: Bool)
  -> RepaintRectsRaw
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertRepaintRects(box.localRectsForRepaint(repaintOutlineBounds ? .Yes : .No))
}

@_cdecl("RenderObjectScion_computeRects")
func RenderObjectScion_computeRects(
  _ objectRaw: UnsafeRawPointer, _ rectsRaw: RepaintRectsRaw, _ containerRaw: UnsafeRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> RepaintRectsRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var container: RenderLayerModelObjectWrapper? = nil
  if let containerRaw {
    container = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(containerRaw)
      .takeUnretainedValue()
  }
  return convertRepaintRects(
    object.computeRects(
      convertRepaintRects(rectsRaw), container, convertVisibleRectContext(contextRaw)))
}

@_cdecl("RenderObjectScion_computeRectForRepaint")
func RenderObjectScion_computeRectForRepaint(
  _ objectRaw: UnsafeRawPointer, _ rectRaw: LayoutRectRaw, _ containerRaw: UnsafeRawPointer?
) -> LayoutRectRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  var container: RenderLayerModelObjectWrapper? = nil
  if let containerRaw {
    container = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(containerRaw)
      .takeUnretainedValue()
  }
  return convertLayoutRect(
    object.computeRectForRepaint(
      rect: convertLayoutRect(rectRaw), repaintContainer: container))
}

@_cdecl("RenderObjectScion_computeVisibleRectsInContainer")
func RenderObjectScion_computeVisibleRectsInContainer(
  _ objectRaw: UnsafeRawPointer, _ rectsRaw: RepaintRectsRaw, _ containerRaw: UnsafeRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> OptionalRepaintRectsRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return computeVisibleRectsInContainerImpl(object, rectsRaw, containerRaw, contextRaw)
}

@_cdecl("RenderTableCellScion_computeVisibleRectsInContainer")
func RenderTableCellScion_computeVisibleRectsInContainer(
  _ objectRaw: UnsafeRawPointer, _ rectsRaw: RepaintRectsRaw, _ containerRaw: UnsafeRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> OptionalRepaintRectsRaw {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return computeVisibleRectsInContainerImpl(object, rectsRaw, containerRaw, contextRaw)
}

@_cdecl("RenderInlineScion_computeVisibleRectsInContainer")
func RenderInlineScion_computeVisibleRectsInContainer(
  _ objectRaw: UnsafeRawPointer, _ rectsRaw: RepaintRectsRaw, _ containerRaw: UnsafeRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> OptionalRepaintRectsRaw {
  let object = Unmanaged<RenderInlineWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return computeVisibleRectsInContainerImpl(object, rectsRaw, containerRaw, contextRaw)
}

@_cdecl("RenderBoxScion_computeVisibleRectsInContainer")
func RenderBoxScion_computeVisibleRectsInContainer(
  _ boxRaw: UnsafeRawPointer, _ rectsRaw: RepaintRectsRaw, _ containerRaw: UnsafeRawPointer?,
  _ contextRaw: VisibleRectContextRaw
) -> OptionalRepaintRectsRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return computeVisibleRectsInContainerImpl(box, rectsRaw, containerRaw, contextRaw)
}

@_cdecl("RenderBoxScion_applyCachedClipAndScrollPosition")
func RenderBoxScion_applyCachedClipAndScrollPosition(
  _ boxRaw: UnsafeRawPointer, _ rectsRaw: UnsafeMutablePointer<RepaintRectsRaw>,
  _ containerRaw: UnsafeMutableRawPointer?, _ contextRaw: VisibleRectContextRaw
) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let container =
    containerRaw != nil
    ? createRenderObjectWrapperOrNative(containerRaw!) as? RenderLayerModelObjectWrapper : nil
  var rects = convertRepaintRects(rectsRaw.pointee)
  let intersects = box.applyCachedClipAndScrollPosition(
    &rects, container, convertVisibleRectContext(contextRaw))
  rectsRaw.pointee = convertRepaintRects(rects)
  return intersects
}

private func convertVisibleRectContext(_ context: RenderObjectWrapper.VisibleRectContext)
  -> VisibleRectContextRaw
{
  return VisibleRectContextRaw(
    hasPositionFixedDescendant: context.hasPositionFixedDescendant,
    dirtyRectIsFlipped: context.dirtyRectIsFlipped,
    descendantNeedsEnclosingIntRect: context.descendantNeedsEnclosingIntRect,
    options: context.options.rawValue)
}

func clippedOverflowRectInterop(
  _ renderer: RenderObjectWrapper, _ repaintContainer: RenderLayerModelObjectWrapper?,
  _ context: RenderObjectWrapper.VisibleRectContext
) -> LayoutRectWrapper {
  return convertLayoutRect(
    wk_interop.RenderObject_clippedOverflowRect(
      renderer.id(), wkRenderObject(repaintContainer), convertVisibleRectContext(context)))
}

func computeVisibleRectsInContainerInterop(
  _ renderer: RenderObjectWrapper, _ rects: RenderObjectWrapper.RepaintRects,
  _ container: RenderLayerModelObjectWrapper?, _ context: RenderObjectWrapper.VisibleRectContext
) -> RenderObjectWrapper.RepaintRects? {
  let contextRaw = convertVisibleRectContext(context)
  let raw = wk_interop.RenderObject_computeVisibleRectsInContainer(
    renderer.id(), convertRepaintRects(rects), wkRenderObject(container), contextRaw)
  return raw.is_valid ? convertRepaintRects(raw.rects) : nil
}

@_cdecl("RenderBoxScion_sizesLogicalWidthToFitContent")
func RenderBoxScion_sizesLogicalWidthToFitContent(_ boxRaw: UnsafeRawPointer, _ widthType: UInt8)
  -> Bool
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.sizesLogicalWidthToFitContent(
    widthType: RenderBoxWrapper.SizeType(rawValue: widthType)!)
}

private func convertOptionalLayoutUnitRaw(_ raw: OptionalLayoutUnitRaw) -> LayoutUnit? {
  return raw.is_valid ? LayoutUnit.fromRawValue(value: raw.value) : nil
}

@_cdecl("RenderBoxScion_constrainLogicalHeightByMinMax")
func RenderBoxScion_constrainLogicalHeightByMinMax(
  _ boxRaw: UnsafeRawPointer, _ logicalHeight: Int32,
  _ intrinsicContentHeight: OptionalLayoutUnitRaw
) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.constrainLogicalHeightByMinMax(
    logicalHeight: LayoutUnit.fromRawValue(value: logicalHeight),
    intrinsicContentHeight: convertOptionalLayoutUnitRaw(intrinsicContentHeight)
  ).rawValue()
}

@_cdecl("RenderBoxScion_hasRelativeLogicalWidth")
func RenderBoxScion_hasRelativeLogicalWidth(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasRelativeLogicalWidth()
}

@_cdecl("RenderBoxScion_setScrollLeft")
func RenderBoxScion_setScrollLeft(
  _ boxRaw: UnsafeMutableRawPointer, _ newLeft: Int32, _ options: UnsafeRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setScrollLeft(newLeft, options)
}

@_cdecl("RenderBoxScion_setScrollTop")
func RenderBoxScion_setScrollTop(
  _ boxRaw: UnsafeMutableRawPointer, _ newTop: Int32, _ options: UnsafeRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setScrollTop(newTop, options)
}

@_cdecl("RenderBoxScion_setScrollPosition")
func RenderBoxScion_setScrollPosition(
  _ boxRaw: UnsafeMutableRawPointer, _ x: Int32, _ y: Int32, _ options: UnsafeRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setScrollPosition(ScrollPosition(x: x, y: y), options)
}

@_cdecl("RenderBoxScion_isScrollableOrRubberbandableBox")
func RenderBoxScion_isScrollableOrRubberbandableBox(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isScrollableOrRubberbandableBox()
}

@_cdecl("RenderBoxScion_hasHorizontalOverflow")
func RenderBoxScion_hasHorizontalOverflow(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasHorizontalOverflow()
}

@_cdecl("RenderBoxScion_hasVerticalOverflow")
func RenderBoxScion_hasVerticalOverflow(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasVerticalOverflow()
}

private func writeContainingBlockOverride(
  _ value: RenderBoxWrapper.ContainingBlockOverrideValue?, _ values: UnsafeMutablePointer<Int32>
) {
  values[0] = value != nil ? 1 : 0
  guard let value = value, let logicalSize = value else { return }
  values[1] = 1
  values[2] = logicalSize.rawValue()
}

@_cdecl("RenderBoxScion_overridingContainingBlockContentLogicalWidth")
func RenderBoxScion_overridingContainingBlockContentLogicalWidth(
  _ boxRaw: UnsafeRawPointer, _ values: UnsafeMutablePointer<Int32>
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  writeContainingBlockOverride(box.overridingContainingBlockContentLogicalWidth(), values)
}

@_cdecl("RenderBoxScion_overridingContainingBlockContentLogicalHeight")
func RenderBoxScion_overridingContainingBlockContentLogicalHeight(
  _ boxRaw: UnsafeRawPointer, _ values: UnsafeMutablePointer<Int32>
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  writeContainingBlockOverride(box.overridingContainingBlockContentLogicalHeight(), values)
}

@_cdecl("RenderBoxScion_setOverridingContainingBlockContentLogicalWidth")
func RenderBoxScion_setOverridingContainingBlockContentLogicalWidth(
  _ boxRaw: UnsafeMutableRawPointer, _ logicalWidth: OptionalLayoutUnitRaw
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setOverridingContainingBlockContentLogicalWidth(
    logicalWidth: convertOptionalLayoutUnitRaw(logicalWidth))
}

@_cdecl("RenderBoxScion_setOverridingContainingBlockContentLogicalHeight")
func RenderBoxScion_setOverridingContainingBlockContentLogicalHeight(
  _ boxRaw: UnsafeMutableRawPointer, _ logicalHeight: OptionalLayoutUnitRaw
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setOverridingContainingBlockContentLogicalHeight(
    logicalHeight: convertOptionalLayoutUnitRaw(logicalHeight))
}

@_cdecl("RenderBoxScion_clearOverridingContainingBlockContentSize")
func RenderBoxScion_clearOverridingContainingBlockContentSize(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearOverridingContainingBlockContentSize()
}

@_cdecl("RenderBoxScion_clearOverridingContainingBlockContentLogicalHeight")
func RenderBoxScion_clearOverridingContainingBlockContentLogicalHeight(
  _ boxRaw: UnsafeMutableRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearOverridingContainingBlockContentLogicalHeight()
}

@_cdecl("RenderHTMLCanvasScion_canvasElement")
func RenderHTMLCanvasScion_canvasElement(_ canvasRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let canvas = Unmanaged<RenderHTMLCanvasWrapper>.fromOpaque(canvasRaw).takeUnretainedValue()
  return canvas.canvasElement().p
}

@_cdecl("RenderElementScion_effectiveOverflowBlockDirection")
func RenderElementScion_effectiveOverflowBlockDirection(_ elementRaw: UnsafeRawPointer) -> UInt8 {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.effectiveOverflowBlockDirection().rawValue
}

@_cdecl("RenderElementScion_effectiveOverflowInlineDirection")
func RenderElementScion_effectiveOverflowInlineDirection(_ elementRaw: UnsafeRawPointer) -> UInt8 {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.effectiveOverflowInlineDirection().rawValue
}

@_cdecl("RenderBlockScion_textIndentOffset")
func RenderBlockScion_textIndentOffset(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.textIndentOffset().rawValue()
}

@_cdecl("RenderBoxScion_foregroundIsKnownToBeOpaqueInRect")
func RenderBoxScion_foregroundIsKnownToBeOpaqueInRect(
  _ boxRaw: UnsafeRawPointer, _ localRect: LayoutRectRaw, _ maxDepthToTest: UInt32
) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.foregroundIsKnownToBeOpaqueInRect(convertLayoutRect(localRect), maxDepthToTest)
}

@_cdecl("RenderObjectScion_debugDescription")
func RenderObjectScion_debugDescription(_ objectRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.debugDescription().p
}

@_cdecl("RenderBoxScion_stretchesToViewport")
func RenderBoxScion_stretchesToViewport(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.stretchesToViewport()
}

@_cdecl("RenderBoxScion_availableLogicalWidth")
func RenderBoxScion_availableLogicalWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.availableLogicalWidth().rawValue()
}

@_cdecl("RenderBoxScion_canBeScrolledAndHasScrollableArea")
func RenderBoxScion_canBeScrolledAndHasScrollableArea(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.canBeScrolledAndHasScrollableArea()
}

@_cdecl("RenderBoxScion_canAutoscroll")
func RenderBoxScion_canAutoscroll(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.canAutoscroll()
}

@_cdecl("RenderBoxScion_verticalScrollbarWidth")
func RenderBoxScion_verticalScrollbarWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.verticalScrollbarWidth()
}

@_cdecl("RenderBoxScion_horizontalScrollbarHeight")
func RenderBoxScion_horizontalScrollbarHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.horizontalScrollbarHeight()
}

@_cdecl("RenderBoxScion_hasAutoScrollbar")
func RenderBoxScion_hasAutoScrollbar(_ boxRaw: UnsafeRawPointer, _ orientation: UInt8)
  -> Bool
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasAutoScrollbar(ScrollbarOrientation(rawValue: orientation)!)
}

@_cdecl("RenderBoxScion_hasAlwaysPresentScrollbar")
func RenderBoxScion_hasAlwaysPresentScrollbar(_ boxRaw: UnsafeRawPointer, _ orientation: UInt8)
  -> Bool
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasAlwaysPresentScrollbar(ScrollbarOrientation(rawValue: orientation)!)
}

@_cdecl("RenderBoxScion_scrollsOverflow")
func RenderBoxScion_scrollsOverflow(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.scrollsOverflow()
}

@_cdecl("RenderBoxScion_scrollsOverflowX")
func RenderBoxScion_scrollsOverflowX(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.scrollsOverflowX()
}

@_cdecl("RenderBoxScion_scrollsOverflowY")
func RenderBoxScion_scrollsOverflowY(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.scrollsOverflowY()
}

@_cdecl("RenderBoxScion_scrollPaddingForViewportRect")
func RenderBoxScion_scrollPaddingForViewportRect(
  _ boxRaw: UnsafeMutableRawPointer, _ viewportRectRaw: LayoutRectRaw
) -> LayoutBoxExtentRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let padding = box.scrollPaddingForViewportRect(convertLayoutRect(viewportRectRaw))
  return LayoutBoxExtentRaw(
    top: padding.top.rawValue(),
    right: padding.right.rawValue(),
    bottom: padding.bottom.rawValue(),
    left: padding.left.rawValue()
  )
}

@_cdecl("RenderBoxScion_isUnsplittableForPagination")
func RenderBoxScion_isUnsplittableForPagination(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isUnsplittableForPagination()
}

@_cdecl("RenderBoxScion_overflowClipRect")
func RenderBoxScion_overflowClipRect(
  _ boxRaw: UnsafeRawPointer, _ locationRaw: LayoutPointRaw,
  _ fragmentRaw: UnsafeMutableRawPointer?, _ includeOverlayScrollbarSize: Bool, _ phaseRaw: UInt16
) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let location = convertLayoutPointRaw(locationRaw)
  let fragment =
    fragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(fragmentRaw!) as! RenderFragmentContainerWrapper) : nil
  let relevancy: OverlayScrollbarSizeRelevancy =
    includeOverlayScrollbarSize ? .IncludeOverlayScrollbarSize : .IgnoreOverlayScrollbarSize
  let phase = PaintPhase(rawValue: phaseRaw)
  return convertLayoutRect(
    box.overflowClipRect(location: location, fragment: fragment, relevancy: relevancy, phase: phase)
  )
}

@_cdecl("RenderTableScion_overflowClipRect")
func RenderTableScion_overflowClipRect(
  _ boxRaw: UnsafeRawPointer, _ locationRaw: LayoutPointRaw,
  _ fragmentRaw: UnsafeMutableRawPointer?, _ includeOverlayScrollbarSize: Bool, _ phaseRaw: UInt16
) -> LayoutRectRaw {
  let box = Unmanaged<RenderTableWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let location = convertLayoutPointRaw(locationRaw)
  let fragment =
    fragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(fragmentRaw!) as! RenderFragmentContainerWrapper) : nil
  let relevancy: OverlayScrollbarSizeRelevancy =
    includeOverlayScrollbarSize ? .IncludeOverlayScrollbarSize : .IgnoreOverlayScrollbarSize
  let phase = PaintPhase(rawValue: phaseRaw)
  return convertLayoutRect(
    box.overflowClipRect(location: location, fragment: fragment, relevancy: relevancy, phase: phase)
  )
}

@_cdecl("RenderBoxScion_overflowClipRectForChildLayers")
func RenderBoxScion_overflowClipRectForChildLayers(
  _ boxRaw: UnsafeRawPointer, _ locationRaw: LayoutPointRaw,
  _ fragmentRaw: UnsafeMutableRawPointer?, _ includeOverlayScrollbarSize: Bool
) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let location = convertLayoutPointRaw(locationRaw)
  let fragment =
    fragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(fragmentRaw!) as! RenderFragmentContainerWrapper) : nil
  let relevancy: OverlayScrollbarSizeRelevancy =
    includeOverlayScrollbarSize ? .IncludeOverlayScrollbarSize : .IgnoreOverlayScrollbarSize
  return convertLayoutRect(
    box.overflowClipRectForChildLayers(location: location, fragment: fragment, relevancy: relevancy)
  )
}

@_cdecl("RenderTableScion_overflowClipRectForChildLayers")
func RenderTableScion_overflowClipRectForChildLayers(
  _ boxRaw: UnsafeRawPointer, _ locationRaw: LayoutPointRaw,
  _ fragmentRaw: UnsafeMutableRawPointer?, _ includeOverlayScrollbarSize: Bool
) -> LayoutRectRaw {
  let box = Unmanaged<RenderTableWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let location = convertLayoutPointRaw(locationRaw)
  let fragment =
    fragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(fragmentRaw!) as! RenderFragmentContainerWrapper) : nil
  let relevancy: OverlayScrollbarSizeRelevancy =
    includeOverlayScrollbarSize ? .IncludeOverlayScrollbarSize : .IgnoreOverlayScrollbarSize
  return convertLayoutRect(
    box.overflowClipRectForChildLayers(location: location, fragment: fragment, relevancy: relevancy)
  )
}

@_cdecl("RenderBoxScion_avoidsFloats")
func RenderBoxScion_avoidsFloats(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.avoidsFloats()
}

@_cdecl("RenderBoxScion_clearOverridingContentSize")
func RenderBoxScion_clearOverridingContentSize(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearOverridingContentSize()
}

@_cdecl("RenderBoxScion_clearOverridingLogicalHeight")
func RenderBoxScion_clearOverridingLogicalHeight(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearOverridingLogicalHeight()
}

@_cdecl("RenderBoxScion_clearOverridingLogicalWidth")
func RenderBoxScion_clearOverridingLogicalWidth(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearOverridingLogicalWidth()
}

@_cdecl("RenderBoxScion_contentSize")
func RenderBoxScion_contentSize(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let contentSize = box.contentSize()
  return LayoutSizeRaw(
    width: contentSize.width().rawValue(), height: contentSize.height().rawValue())
}

@_cdecl("RenderBoxScion_setLogicalLeft")
func RenderBoxScion_setLogicalLeft(_ boxRaw: UnsafeMutableRawPointer, _ leftRaw: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setLogicalLeft(left: LayoutUnit.fromRawValue(value: leftRaw))
}

@_cdecl("RenderBoxScion_marginAfter")
func RenderBoxScion_marginAfter(_ boxRaw: UnsafeRawPointer, overrideStyleRaw: UnsafeRawPointer?)
  -> Int32
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let margin = box.marginAfter(
    otherStyle: overrideStyleRaw != nil ? convert_render_style(p: overrideStyleRaw!) : nil)
  return margin.rawValue()
}

@_cdecl("RenderBoxScion_cachedSizeForOverflowClip")
func RenderBoxScion_cachedSizeForOverflowClip(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let size = box.cachedSizeForOverflowClip()
  return LayoutSizeRaw(width: size.width().rawValue(), height: size.height().rawValue())
}

@_cdecl("RenderBlockFlowScion_layoutBlock")
func RenderBlockFlowScion_layoutBlock(
  _ blockFlowRaw: UnsafeMutableRawPointer, _ relayoutChildren: Bool, _ pageLogicalHeightRaw: Int32
) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  blockFlow.layoutBlock(
    relayoutChildren: relayoutChildren,
    pageLogicalHeight: LayoutUnit.fromRawValue(value: pageLogicalHeightRaw))
}

@_cdecl("RenderBlockScion_scrollbarsChanged")
func RenderBlockScion_scrollbarsChanged(
  _ blockRaw: UnsafeMutableRawPointer, _ horizontalScrollbarChanged: Bool,
  _ verticalScrollbarChanged: Bool
) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.scrollbarsChanged(horizontalScrollbarChanged, verticalScrollbarChanged)
}

@_cdecl("RenderObjectScion_isDescendantOf")
func RenderObjectScion_isDescendantOf(
  _ objectRaw: UnsafeRawPointer, _ ancestorRaw: UnsafeRawPointer?
)
  -> Bool
{
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  guard let ancestorRaw else {
    return false
  }
  return object.isDescendantOf(
    ancestor: createRenderObjectWrapperOrNative(UnsafeMutableRawPointer(mutating: ancestorRaw)))
}

@_cdecl("RenderBoxScion_overridingLogicalWidth")
func RenderBoxScion_overridingLogicalWidth(_ boxRaw: UnsafeRawPointer) -> OptionalLayoutUnitRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  guard let width = box.overridingLogicalWidth() else {
    return OptionalLayoutUnitRaw(value: 0, is_valid: false)
  }
  return OptionalLayoutUnitRaw(value: width.rawValue(), is_valid: true)
}

@_cdecl("RenderBoxScion_setLocation")
func RenderBoxScion_setLocation(_ boxRaw: UnsafeMutableRawPointer, _ x: Int32, _ y: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setLocation(
    p: LayoutPointWrapper(
      x: LayoutUnit.fromRawValue(value: x), y: LayoutUnit.fromRawValue(value: y))
  )
}

@_cdecl("RenderBoxScion_marginTop")
func RenderBoxScion_marginTop(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.marginTop().rawValue()
}

@_cdecl("RenderBoxScion_marginBottom")
func RenderBoxScion_marginBottom(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.marginBottom().rawValue()
}

@_cdecl("RenderBoxScion_marginLeft")
func RenderBoxScion_marginLeft(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.marginLeft().rawValue()
}

@_cdecl("RenderBoxScion_marginRight")
func RenderBoxScion_marginRight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.marginRight().rawValue()
}

@_cdecl("RenderBoxScion_updateLogicalHeight")
func RenderBoxScion_updateLogicalHeight(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.updateLogicalHeight()
}

@_cdecl("RenderBoxScion_setOverridingLogicalWidthLength")
func RenderBoxScion_setOverridingLogicalWidthLength(
  _ boxRaw: UnsafeMutableRawPointer, _ lengthRaw: UnsafeRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setOverridingLogicalWidthLength(height: Length(p: lengthRaw))
}

@_cdecl("RenderBoxScion_computeLogicalWidthInFragmentUsing")
func RenderBoxScion_computeLogicalWidthInFragmentUsing(
  _ boxRaw: UnsafeRawPointer, _ widthType: UInt8, _ logicalWidthRaw: UnsafeRawPointer,
  _ availableLogicalWidth: Int32, _ containingBlockRaw: UnsafeMutableRawPointer,
  _ fragmentRaw: UnsafeMutableRawPointer?
) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let fragment =
    fragmentRaw != nil
    ? (createRenderObjectWrapperOrNative(fragmentRaw!) as! RenderFragmentContainerWrapper) : nil
  return box.computeLogicalWidthInFragmentUsing(
    widthType: RenderBoxWrapper.SizeType(rawValue: widthType)!,
    logicalWidth: Length(p: logicalWidthRaw),
    availableLogicalWidth: LayoutUnit.fromRawValue(value: availableLogicalWidth),
    cb: createRenderObjectWrapperOrNative(containingBlockRaw) as! RenderBlockWrapper,
    fragment: fragment
  ).rawValue()
}

@_cdecl("RenderBoxScion_isScrollContainerX")
func RenderBoxScion_isScrollContainerX(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isScrollContainerX()
}

@_cdecl("RenderBoxScion_isScrollContainerY")
func RenderBoxScion_isScrollContainerY(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isScrollContainerY()
}

@_cdecl("RenderBoxScion_logicalSize")
func RenderBoxScion_logicalSize(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let size = box.logicalSize()
  return LayoutSizeRaw(width: size.width().rawValue(), height: size.height().rawValue())
}

@_cdecl("RenderBoxScion_contentLogicalSize")
func RenderBoxScion_contentLogicalSize(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let size = box.contentLogicalSize()
  return LayoutSizeRaw(width: size.width().rawValue(), height: size.height().rawValue())
}

@_cdecl("RenderBoxScion_contentLogicalWidth")
func RenderBoxScion_contentLogicalWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.contentLogicalWidth().rawValue()
}

@_cdecl("RenderBoxScion_contentLogicalHeight")
func RenderBoxScion_contentLogicalHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.contentLogicalHeight().rawValue()
}

@_cdecl("RenderBoxScion_paddingBoxWidth")
func RenderBoxScion_paddingBoxWidth(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.paddingBoxWidth().rawValue()
}

@_cdecl("RenderBoxScion_paddingBoxHeight")
func RenderBoxScion_paddingBoxHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.paddingBoxHeight().rawValue()
}

@_cdecl("RenderBoxScion_scrollbarLogicalHeight")
func RenderBoxScion_scrollbarLogicalHeight(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.scrollbarLogicalHeight()
}

@_cdecl("RenderBlockScion_hasPercentHeightDescendants")
func RenderBlockScion_hasPercentHeightDescendants(_ blockRaw: UnsafeRawPointer) -> Bool {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.hasPercentHeightDescendants()
}

@_cdecl("RenderTextScion_layoutBox")
func RenderTextScion_layoutBox(_ textRaw: UnsafeRawPointer) -> UnsafeRawPointer? {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  return text.layoutBox()?.p
}

@_cdecl("RenderTextScion_length")
func RenderTextScion_length(_ textRaw: UnsafeRawPointer) -> UInt32 {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  return text.length()
}

@_cdecl("RenderTextScion_characterAt")
func RenderTextScion_characterAt(_ textRaw: UnsafeRawPointer, _ i: UInt32) -> UInt16 {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  return text.characterAt(i)
}

@_cdecl("RenderTextScion_countRenderedCharacterOffsetsUntil")
func RenderTextScion_countRenderedCharacterOffsetsUntil(
  _ textRaw: UnsafeRawPointer, _ offset: UInt32
)
  -> UInt32
{
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  return text.countRenderedCharacterOffsetsUntil(offset)
}

private func inlineFromRaw(_ inlineRaw: UnsafeRawPointer) -> RenderInlineWrapper {
  return Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
}

private func otherStyleFromRaw(_ styleRaw: UnsafeRawPointer?) -> RenderStyleWrapper? {
  return styleRaw != nil ? convert_render_style(p: styleRaw!) : nil
}

@_cdecl("RenderInlineScion_marginLeft")
func RenderInlineScion_marginLeft(_ inlineRaw: UnsafeRawPointer) -> Int32 {
  return inlineFromRaw(inlineRaw).marginLeft().rawValue()
}

@_cdecl("RenderInlineScion_marginBottom")
func RenderInlineScion_marginBottom(_ inlineRaw: UnsafeRawPointer) -> Int32 {
  return inlineFromRaw(inlineRaw).marginBottom().rawValue()
}

@_cdecl("RenderInlineScion_marginStart")
func RenderInlineScion_marginStart(_ inlineRaw: UnsafeRawPointer, _ styleRaw: UnsafeRawPointer?)
  -> Int32
{
  return inlineFromRaw(inlineRaw).marginStart(otherStyle: otherStyleFromRaw(styleRaw)).rawValue()
}

@_cdecl("RenderInlineScion_marginEnd")
func RenderInlineScion_marginEnd(_ inlineRaw: UnsafeRawPointer, _ styleRaw: UnsafeRawPointer?)
  -> Int32
{
  return inlineFromRaw(inlineRaw).marginEnd(otherStyle: otherStyleFromRaw(styleRaw)).rawValue()
}

@_cdecl("RenderInlineScion_marginBefore")
func RenderInlineScion_marginBefore(_ inlineRaw: UnsafeRawPointer, _ styleRaw: UnsafeRawPointer?)
  -> Int32
{
  return inlineFromRaw(inlineRaw).marginBefore(otherStyle: otherStyleFromRaw(styleRaw)).rawValue()
}

@_cdecl("RenderInlineScion_marginAfter")
func RenderInlineScion_marginAfter(_ inlineRaw: UnsafeRawPointer, _ styleRaw: UnsafeRawPointer?)
  -> Int32
{
  return inlineFromRaw(inlineRaw).marginAfter(otherStyle: otherStyleFromRaw(styleRaw)).rawValue()
}

@_cdecl("RenderBoxScion_setMarginTop")
func RenderBoxScion_setMarginTop(_ boxRaw: UnsafeMutableRawPointer, _ margin: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setMarginTop(margin: LayoutUnit.fromRawValue(value: margin))
}

@_cdecl("RenderBoxScion_setMarginBottom")
func RenderBoxScion_setMarginBottom(_ boxRaw: UnsafeMutableRawPointer, _ margin: Int32) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setMarginBottom(margin: LayoutUnit.fromRawValue(value: margin))
}

private func toOptionalLayoutUnitRaw(_ value: LayoutUnit?) -> OptionalLayoutUnitRaw {
  guard let value else { return OptionalLayoutUnitRaw(value: 0, is_valid: false) }
  return OptionalLayoutUnitRaw(value: value.rawValue(), is_valid: true)
}

@_cdecl("RenderBoxScion_firstLineBaseline")
func RenderBoxScion_firstLineBaseline(_ boxRaw: UnsafeRawPointer) -> OptionalLayoutUnitRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return toOptionalLayoutUnitRaw(box.firstLineBaseline())
}

@_cdecl("RenderBoxScion_lastLineBaseline")
func RenderBoxScion_lastLineBaseline(_ boxRaw: UnsafeRawPointer) -> OptionalLayoutUnitRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return toOptionalLayoutUnitRaw(box.lastLineBaseline())
}

@_cdecl("RenderBoxScion_markForPaginationRelayoutIfNeeded")
func RenderBoxScion_markForPaginationRelayoutIfNeeded(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.markForPaginationRelayoutIfNeeded()
}

@_cdecl("RenderBoxScion_intrinsicSize")
func RenderBoxScion_intrinsicSize(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let size = box.intrinsicSize()
  return LayoutSizeRaw(width: size.width().rawValue(), height: size.height().rawValue())
}

@_cdecl("RenderBoxScion_setOverridingLogicalHeightLength")
func RenderBoxScion_setOverridingLogicalHeightLength(
  _ boxRaw: UnsafeMutableRawPointer, _ lengthRaw: UnsafeRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setOverridingLogicalHeightLength(height: Length(p: lengthRaw))
}

@_cdecl("RenderBoxScion_clearOverridingLogicalHeightLength")
func RenderBoxScion_clearOverridingLogicalHeightLength(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearOverridingLogicalHeightLength()
}

@_cdecl("RenderBoxScion_referenceBoxRect")
func RenderBoxScion_referenceBoxRect(_ boxRaw: UnsafeRawPointer, _ boxType: UInt8) -> FloatRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return toFloatRectRaw(box.referenceBoxRect(boxType: CSSBoxType(rawValue: boxType)!))
}

@_cdecl("RenderBoxScion_clearTrimmedMarginsMarkings")
func RenderBoxScion_clearTrimmedMarginsMarkings(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearTrimmedMarginsMarkings()
}

private func fragmentFromRaw(_ fragmentRaw: UnsafeMutableRawPointer?)
  -> RenderFragmentContainerWrapper?
{
  guard let fragmentRaw else { return nil }
  return createRenderObjectWrapperOrNative(fragmentRaw) as! RenderFragmentContainerWrapper?
}

@_cdecl("RenderBoxScion_containingBlockLogicalWidthForContentInFragment")
func RenderBoxScion_containingBlockLogicalWidthForContentInFragment(
  _ boxRaw: UnsafeRawPointer, _ fragmentRaw: UnsafeMutableRawPointer?
) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.containingBlockLogicalWidthForContentInFragment(fragment: fragmentFromRaw(fragmentRaw))
    .rawValue()
}

@_cdecl("RenderBoxScion_computePercentageLogicalHeight")
func RenderBoxScion_computePercentageLogicalHeight(
  _ boxRaw: UnsafeRawPointer, _ heightRaw: UnsafeRawPointer, _ updateDescendants: Bool
) -> OptionalLayoutUnitRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return toOptionalLayoutUnitRaw(
    box.computePercentageLogicalHeight(
      height: Length(p: heightRaw), updateDescendants: updateDescendants ? .Yes : .No))
}

@_cdecl("RenderBoxScion_computeContentLogicalHeight")
func RenderBoxScion_computeContentLogicalHeight(
  _ boxRaw: UnsafeRawPointer, _ heightType: UInt8, _ heightRaw: UnsafeRawPointer,
  _ intrinsicContentHeight: OptionalLayoutUnitRaw
) -> OptionalLayoutUnitRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return toOptionalLayoutUnitRaw(
    box.computeContentLogicalHeight(
      heightType: RenderBoxWrapper.SizeType(rawValue: heightType)!,
      height: Length(p: heightRaw),
      intrinsicContentHeight: convertOptionalLayoutUnitRaw(intrinsicContentHeight)))
}

@_cdecl("RenderBoxScion_constrainLogicalWidthInFragmentByMinMax")
func RenderBoxScion_constrainLogicalWidthInFragmentByMinMax(
  _ boxRaw: UnsafeRawPointer, _ logicalWidth: Int32, _ availableWidth: Int32,
  _ containingBlockRaw: UnsafeMutableRawPointer, _ fragmentRaw: UnsafeMutableRawPointer?,
  _ allowIntrinsic: Bool
) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.constrainLogicalWidthInFragmentByMinMax(
    logicalWidth: LayoutUnit.fromRawValue(value: logicalWidth),
    availableWidth: LayoutUnit.fromRawValue(value: availableWidth),
    cb: createRenderObjectWrapperOrNative(containingBlockRaw) as! RenderBlockWrapper,
    fragment: fragmentFromRaw(fragmentRaw), allowIntrinsic: allowIntrinsic ? .Yes : .No
  ).rawValue()
}

@_cdecl("RenderBoxScion_computeInlineDirectionMargins")
func RenderBoxScion_computeInlineDirectionMargins(
  _ boxRaw: UnsafeRawPointer, _ containingBlockRaw: UnsafeMutableRawPointer,
  _ containerWidth: Int32, _ availableSpaceAdjustedWithFloats: OptionalLayoutUnitRaw,
  _ childWidth: Int32, _ marginStartRaw: UnsafeMutablePointer<Int32>,
  _ marginEndRaw: UnsafeMutablePointer<Int32>
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  var marginStart = LayoutUnit.fromRawValue(value: marginStartRaw.pointee)
  var marginEnd = LayoutUnit.fromRawValue(value: marginEndRaw.pointee)
  box.computeInlineDirectionMargins(
    containingBlock: createRenderObjectWrapperOrNative(containingBlockRaw) as! RenderBlockWrapper,
    containerWidth: LayoutUnit.fromRawValue(value: containerWidth),
    availableSpaceAdjustedWithFloats: convertOptionalLayoutUnitRaw(
      availableSpaceAdjustedWithFloats),
    childWidth: LayoutUnit.fromRawValue(value: childWidth), marginStart: &marginStart,
    marginEnd: &marginEnd)
  marginStartRaw.pointee = marginStart.rawValue()
  marginEndRaw.pointee = marginEnd.rawValue()
}

@_cdecl("RenderBoxScion_computeBlockDirectionMargins")
func RenderBoxScion_computeBlockDirectionMargins(
  _ boxRaw: UnsafeRawPointer, _ containingBlockRaw: UnsafeMutableRawPointer,
  _ marginBeforeRaw: UnsafeMutablePointer<Int32>, _ marginAfterRaw: UnsafeMutablePointer<Int32>
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  var marginBefore = LayoutUnit.fromRawValue(value: marginBeforeRaw.pointee)
  var marginAfter = LayoutUnit.fromRawValue(value: marginAfterRaw.pointee)
  box.computeBlockDirectionMargins(
    containingBlock: createRenderObjectWrapperOrNative(containingBlockRaw) as! RenderBlockWrapper,
    marginBefore: &marginBefore, marginAfter: &marginAfter)
  marginBeforeRaw.pointee = marginBefore.rawValue()
  marginAfterRaw.pointee = marginAfter.rawValue()
}

@_cdecl("RenderBoxScion_repaintDuringLayoutIfMoved")
func RenderBoxScion_repaintDuringLayoutIfMoved(
  _ boxRaw: UnsafeMutableRawPointer, _ oldRect: LayoutRectRaw
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.repaintDuringLayoutIfMoved(oldRect: convertLayoutRect(oldRect))
}

@_cdecl("RenderBoxScion_repaintOverhangingFloats")
func RenderBoxScion_repaintOverhangingFloats(
  _ boxRaw: UnsafeMutableRawPointer, _ paintAllDescendants: Bool
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.repaintOverhangingFloats(paintAllDescendants: paintAllDescendants)
}

@_cdecl("RenderBoxScion_clearOverridingLogicalWidthLength")
func RenderBoxScion_clearOverridingLogicalWidthLength(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.clearOverridingLogicalWidthLength()
}

@_cdecl("RenderBoxScion_overridingLogicalHeight")
func RenderBoxScion_overridingLogicalHeight(_ boxRaw: UnsafeRawPointer) -> OptionalLayoutUnitRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  guard let height = box.overridingLogicalHeight() else {
    return OptionalLayoutUnitRaw(value: 0, is_valid: false)
  }
  return OptionalLayoutUnitRaw(value: height.rawValue(), is_valid: true)
}

@_cdecl("RenderBoxScion_offsetLeft")
func RenderBoxScion_offsetLeft(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.offsetLeft().rawValue()
}

@_cdecl("RenderBoxScion_offsetTop")
func RenderBoxScion_offsetTop(_ boxRaw: UnsafeRawPointer) -> Int32 {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.offsetTop().rawValue()
}

@_cdecl("RenderBoxScion_flipForWritingModeForChild")
func RenderBoxScion_flipForWritingModeForChild(
  _ boxRaw: UnsafeRawPointer, _ childRaw: UnsafeMutableRawPointer, _ point: LayoutPointRaw
) -> LayoutPointRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let child = createRenderObjectWrapperOrNative(childRaw) as! RenderBoxWrapper
  return convertLayoutPoint(
    box.flipForWritingModeForChild(child: child, point: convertLayoutPointRaw(point)))
}

@_cdecl("RenderBoxScion_flipForWritingMode")
func RenderBoxScion_flipForWritingMode(_ boxRaw: UnsafeRawPointer, _ rectRaw: LayoutRectRaw)
  -> LayoutRectRaw
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  var rect = convertLayoutRect(rectRaw)
  box.flipForWritingMode(rect: &rect)
  return convertLayoutRect(rect)
}

@_cdecl("RenderBoxScion_flipForWritingModePoint")
func RenderBoxScion_flipForWritingModePoint(_ boxRaw: UnsafeRawPointer, _ point: LayoutPointRaw)
  -> LayoutPointRaw
{
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return convertLayoutPoint(box.flipForWritingMode(position: convertLayoutPointRaw(point)))
}

@_cdecl("RenderBoxScion_topLeftLocation")
func RenderBoxScion_topLeftLocation(_ boxRaw: UnsafeRawPointer) -> LayoutPointRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let point = box.topLeftLocation()
  return LayoutPointRaw(x: point.x.rawValue(), y: point.y.rawValue())
}

@_cdecl("RenderBoxScion_topLeftLocationOffset")
func RenderBoxScion_topLeftLocationOffset(_ boxRaw: UnsafeRawPointer) -> LayoutSizeRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let topLeft = box.topLeftLocationOffset()
  return LayoutSizeRaw(width: topLeft.width().rawValue(), height: topLeft.height().rawValue())
}

@_cdecl("RenderBoxScion_visualOverflowRectForPropagation")
func RenderBoxScion_visualOverflowRectForPropagation(
  _ boxRaw: UnsafeRawPointer, _ parentStyleRaw: UnsafeRawPointer
) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let rect = box.visualOverflowRectForPropagation(
    parentStyle: convert_render_style(p: parentStyleRaw))
  return convertLayoutRect(rect)
}

@_cdecl("RenderBoxScion_layoutOverflowRectForPropagation")
func RenderBoxScion_layoutOverflowRectForPropagation(
  _ boxRaw: UnsafeRawPointer, _ parentStyleRaw: UnsafeRawPointer
) -> LayoutRectRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let rect = box.layoutOverflowRectForPropagation(
    parentStyle: convert_render_style(p: parentStyleRaw))
  return convertLayoutRect(rect)
}

@_cdecl("RenderBoxScion_hasRenderOverflow")
func RenderBoxScion_hasRenderOverflow(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasRenderOverflow()
}

@_cdecl("RenderBoxScion_hasVisualOverflow")
func RenderBoxScion_hasVisualOverflow(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasVisualOverflow()
}

@_cdecl("RenderBoxScion_needsPreferredWidthsRecalculation")
func RenderBoxScion_needsPreferredWidthsRecalculation(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.needsPreferredWidthsRecalculation()
}

@_cdecl("RenderBoxScion_scrollPosition")
func RenderBoxScion_scrollPosition(_ boxRaw: UnsafeRawPointer) -> IntPointRaw {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let position = box.scrollPosition()
  return IntPointRaw(x: position.x, y: position.y)
}

@_cdecl("RenderBoxScion_hasRelativeLogicalHeight")
func RenderBoxScion_hasRelativeLogicalHeight(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.hasRelativeLogicalHeight()
}

@_cdecl("RenderBoxScion_styleWillChange")
func RenderBoxScion_styleWillChange(
  _ boxRaw: UnsafeRawPointer, _ diffRaw: UInt8, _ newStyleRaw: UnsafeRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let diff = StyleDifference(rawValue: diffRaw)!
  let newStyle = convert_render_style(p: newStyleRaw)
  box.styleWillChange(diff: diff, newStyle: newStyle)
}

@_cdecl("RenderBoxScion_willBeDestroyed")
func RenderBoxScion_willBeDestroyed(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.willBeDestroyed()
}

@_cdecl("RenderBoxScion_shouldTrimChildMargin")
func RenderBoxScion_shouldTrimChildMargin(
  _ boxRaw: UnsafeRawPointer, _ typeRaw: UInt8, _ childRaw: UnsafeMutableRawPointer
) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let type = MarginTrimType(rawValue: typeRaw)
  let child = createRenderObjectWrapper(childRaw) as! RenderBoxWrapper
  return box.shouldTrimChildMarginForBox(type: type, child: child)
}

@_cdecl("RenderObjectScion_mapLocalToContainer")
func RenderObjectScion_mapLocalToContainer(
  _ objectRaw: UnsafeRawPointer, _ ancestorContainerRaw: UnsafeMutableRawPointer?,
  _ transformStateRaw: UnsafeMutableRawPointer, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  mapLocalToContainerImpl(object, ancestorContainerRaw, transformStateRaw, modeRaw, wasFixed)
}

@_cdecl("RenderBoxScion_mapLocalToContainer")
func RenderBoxScion_mapLocalToContainer(
  _ boxRaw: UnsafeRawPointer, _ ancestorContainerRaw: UnsafeMutableRawPointer?,
  _ transformStateRaw: UnsafeMutableRawPointer, _ modeRaw: UInt8,
  _ wasFixed: UnsafeMutablePointer<Bool>?
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  mapLocalToContainerImpl(box, ancestorContainerRaw, transformStateRaw, modeRaw, wasFixed)
}

@_cdecl("RenderBoxScion_mapAbsoluteToLocalPoint")
func RenderBoxScion_mapAbsoluteToLocalPoint(
  _ boxRaw: UnsafeRawPointer, _ modeRaw: UInt8, _ transformStateRaw: UnsafeMutableRawPointer
) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  mapAbsoluteToLocalPointImpl(box, modeRaw, transformStateRaw)
}

@_cdecl("RenderBoxScion_pushMappingToContainer")
func RenderBoxScion_pushMappingToContainer(
  _ boxRaw: UnsafeRawPointer, _ ancestorToStopAtRaw: UnsafeRawPointer?,
  _ geometryMapRaw: UnsafeMutableRawPointer
) -> UnsafeRawPointer? {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return pushMappingToContainerImpl(box, ancestorToStopAtRaw, geometryMapRaw)
}

@_cdecl("RenderInlineScion_pushMappingToContainer")
func RenderInlineScion_pushMappingToContainer(
  _ inlineRaw: UnsafeRawPointer, _ ancestorToStopAtRaw: UnsafeRawPointer?,
  _ geometryMapRaw: UnsafeMutableRawPointer
) -> UnsafeRawPointer? {
  let renderInline = Unmanaged<RenderInlineWrapper>.fromOpaque(inlineRaw).takeUnretainedValue()
  return pushMappingToContainerImpl(renderInline, ancestorToStopAtRaw, geometryMapRaw)
}

@_cdecl("RenderBlockFlowScion_willBeDestroyed")
func RenderBlockFlowScion_willBeDestroyed(_ blockFlowRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  box.willBeDestroyed()
}

@_cdecl("RenderBlockFlowScion_collapsedMarginAfter")
func RenderBlockFlowScion_collapsedMarginAfter(_ blockFlowRaw: UnsafeRawPointer) -> Int32 {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.collapsedMarginAfter().rawValue()
}

@_cdecl("RenderBlockFlowScion_dirtyLineFromChangedChild")
func RenderBlockFlowScion_dirtyLineFromChangedChild(_ blockFlowRaw: UnsafeMutableRawPointer) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  blockFlow.dirtyLineFromChangedChild()
}

@_cdecl("RenderBlockFlowScion_marginBeforeEstimateForChild")
func RenderBlockFlowScion_marginBeforeEstimateForChild(
  _ blockFlowRaw: UnsafeRawPointer, _ childRaw: UnsafeMutableRawPointer,
  _ positiveMarginBeforeRaw: Int32, _ negativeMarginBeforeRaw: Int32
) -> PositiveAndNegativeMarginRaw {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  var positiveMarginBefore = LayoutUnit.fromRawValue(value: positiveMarginBeforeRaw)
  var negativeMarginBefore = LayoutUnit.fromRawValue(value: negativeMarginBeforeRaw)
  let child = createRenderObjectWrapperOrNative(childRaw) as! RenderBoxWrapper
  blockFlow.marginBeforeEstimateForChild(
    child: child, positiveMarginBefore: &positiveMarginBefore,
    negativeMarginBefore: &negativeMarginBefore)
  return PositiveAndNegativeMarginRaw(
    positive: positiveMarginBefore.rawValue(), negative: negativeMarginBefore.rawValue())
}

@_cdecl("RenderBlockFlowScion_multiColumnFlow")
func RenderBlockFlowScion_multiColumnFlow(_ blockFlowRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer?
{
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return wkRenderObject(blockFlow.multiColumnFlowForBlockFlow())
}

@_cdecl("RenderBlockFlowScion_requiresColumns")
func RenderBlockFlowScion_requiresColumns(
  _ blockFlowRaw: UnsafeRawPointer, _ desiredColumnCount: Int32
) -> Bool {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.requiresColumns(desiredColumnCount: desiredColumnCount)
}

@_cdecl("RenderBlockFlowScion_willCreateColumns")
func RenderBlockFlowScion_willCreateColumns(
  _ blockFlowRaw: UnsafeRawPointer, _ hasDesiredColumnCount: Bool, _ desiredColumnCount: UInt32
) -> Bool {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.willCreateColumns(
    desiredColumnCount: hasDesiredColumnCount ? desiredColumnCount : nil)
}

@_cdecl("RenderBlockFlowScion_containsFloats")
func RenderBlockFlowScion_containsFloats(_ blockFlowRaw: UnsafeRawPointer) -> Bool {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.containsFloats()
}

@_cdecl("RenderBlockFlowScion_containsFloat")
func RenderBlockFlowScion_containsFloat(
  _ blockFlowRaw: UnsafeRawPointer, _ rendererRaw: UnsafeMutableRawPointer
) -> Bool {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.containsFloat(
    renderer: createRenderObjectWrapperOrNative(rendererRaw) as! RenderBoxWrapper)
}

@_cdecl("RenderBlockFlowScion_deleteLines")
func RenderBlockFlowScion_deleteLines(_ blockFlowRaw: UnsafeMutableRawPointer) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  blockFlow.deleteLines()
}

@_cdecl("RenderBlockFlowScion_lowestFloatLogicalBottom")
func RenderBlockFlowScion_lowestFloatLogicalBottom(
  _ blockFlowRaw: UnsafeRawPointer, _ floatTypeRaw: UInt8
) -> Int32 {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  let floatType = FloatingObjectWrapper.Type_(rawValue: floatTypeRaw)
  return blockFlow.lowestFloatLogicalBottom(floatType: floatType).rawValue()
}

@_cdecl("RenderBlockFlowScion_setChildrenInline")
func RenderBlockFlowScion_setChildrenInline(_ blockFlowRaw: UnsafeMutableRawPointer, _ value: Bool)
{
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  blockFlow.setChildrenInline(b: value)
}

@_cdecl("RenderBlockFlowScion_addFloatsToNewParent")
func RenderBlockFlowScion_addFloatsToNewParent(
  _ blockFlowRaw: UnsafeRawPointer, _ toBlockFlowRaw: UnsafeMutableRawPointer
) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  let toBlockFlow = createRenderObjectWrapperOrNative(toBlockFlowRaw) as! RenderBlockFlowWrapper
  blockFlow.addFloatsToNewParent(toBlockFlow: toBlockFlow)
}

@_cdecl("RenderBlockFlowScion_removeFloatingObjects")
func RenderBlockFlowScion_removeFloatingObjects(_ blockFlowRaw: UnsafeMutableRawPointer) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  blockFlow.removeFloatingObjects()
}

@_cdecl("RenderBlockFlowScion_inlineLayout")
func RenderBlockFlowScion_inlineLayout(_ blockFlowRaw: UnsafeMutableRawPointer)
  -> UnsafeMutableRawPointer?
{
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  assert(blockFlow.inlineLayout() == nil)
  return nil
}

@_cdecl("RenderTextScion_positionForPointWithoutFragment")
func RenderTextScion_positionForPointWithoutFragment(
  _ textRaw: UnsafeMutableRawPointer, _ pointRaw: LayoutPointRaw, _ sourceRaw: Bool
) -> PositionRaw {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  return text.positionForPoint(convertLayoutPointRaw(pointRaw), sourceRaw ? .User : .Script).raw()
}

@_cdecl("RenderTextScion_positionForPoint")
func RenderTextScion_positionForPoint(
  _ textRaw: UnsafeMutableRawPointer, _ pointRaw: LayoutPointRaw, _ sourceRaw: Bool,
  _ fragmentRaw: UnsafeMutableRawPointer?
) -> VisiblePositionRaw {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  var fragment: RenderFragmentContainerWrapper? = nil
  if let fragmentRaw {
    fragment = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(fragmentRaw)
      .takeUnretainedValue()
  }
  return text.positionForPoint(
    convertLayoutPointRaw(pointRaw), sourceRaw ? .User : .Script, fragment
  )
  .raw()
}

@_cdecl("RenderBlockFlowScion_positionForPointWithoutFragment")
func RenderBlockFlowScion_positionForPointWithoutFragment(
  _ blockFlowRaw: UnsafeMutableRawPointer, _ pointRaw: LayoutPointRaw, _ sourceRaw: Bool
) -> PositionRaw {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.positionForPoint(convertLayoutPointRaw(pointRaw), sourceRaw ? .User : .Script)
    .raw()
}

@_cdecl("RenderBlockFlowScion_positionForPoint")
func RenderBlockFlowScion_positionForPoint(
  _ blockFlowRaw: UnsafeMutableRawPointer, _ pointRaw: LayoutPointRaw, _ sourceRaw: Bool,
  _ fragmentRaw: UnsafeMutableRawPointer?
) -> VisiblePositionRaw {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  var fragment: RenderFragmentContainerWrapper? = nil
  if let fragmentRaw {
    fragment = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(fragmentRaw)
      .takeUnretainedValue()
  }
  return blockFlow.positionForPoint(
    convertLayoutPointRaw(pointRaw), sourceRaw ? .User : .Script, fragment
  ).raw()
}

// Internals::lineIndexAfterPageBreak for a Swift block flow: the index of the first line after a
// page break, or -1 when the flow has no inline children or no such line.
@_cdecl("RenderBlockFlowScion_lineIndexAfterPageBreak")
func RenderBlockFlowScion_lineIndexAfterPageBreak(_ blockFlowRaw: UnsafeMutableRawPointer) -> Int64
{
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  if !blockFlow.childrenInline() {
    return -1
  }

  var lineIndex: Int64 = 0
  let lineBox = InlineIterator.firstLineBoxFor(flow: blockFlow)
  while lineBox.bool() {
    if lineBox.get().isFirstAfterPageBreak() {
      return lineIndex
    }
    lineBox.traverseNext()
    lineIndex += 1
  }
  return -1
}

@_cdecl("RenderBlockFlowScion_hasInlineLayout")
func RenderBlockFlowScion_hasInlineLayout(_ blockFlowRaw: UnsafeRawPointer) -> Bool {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.hasInlineLayout()
}

@_cdecl("RenderBlockFlowScion_invalidateLineLayoutPath")
func RenderBlockFlowScion_invalidateLineLayoutPath(
  _ blockFlowRaw: UnsafeMutableRawPointer, _ invalidationReasonRaw: UInt8
) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  let invalidationReason: RenderBlockFlowWrapper.InvalidationReason
  switch invalidationReasonRaw {
  case 0:
    invalidationReason = .StyleChange
  case 1:
    invalidationReason = .InsertionOrRemoval
  case 2:
    invalidationReason = .ContentChange
  default:
    fatalError("Not reached")
  }
  blockFlow.invalidateLineLayoutPath(invalidationReason: invalidationReason)
}

@_cdecl("RenderBlockFlowScion_lineLayoutStyleWillChange")
func RenderBlockFlowScion_lineLayoutStyleWillChange(
  _ blockFlowRaw: UnsafeMutableRawPointer, _ rendererRaw: UnsafeMutableRawPointer,
  _ newStyleRaw: UnsafeRawPointer, _ diffRaw: UInt8
) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  guard let inlineLayout = blockFlow.inlineLayout() else { return }
  inlineLayout.styleWillChange(
    renderer: createRenderObjectWrapperOrNative(rendererRaw) as! RenderElementWrapper,
    newStyle: convert_render_style(p: newStyleRaw), diff: StyleDifference(rawValue: diffRaw)!)
}

@_cdecl("RenderBlockFlowScion_shouldInvalidateLineLayoutPath")
func RenderBlockFlowScion_shouldInvalidateLineLayoutPath(
  _ containerRaw: UnsafeMutableRawPointer, _ rendererRaw: UnsafeMutableRawPointer, _ isRemoval: Bool
) -> Bool {
  let container = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(containerRaw).takeUnretainedValue()
  guard let inlineLayout = container.inlineLayout() else { return false }
  return shouldInvalidateLineLayoutPath(
    inlineLayout: inlineLayout, renderer: createRenderObjectWrapperOrNative(rendererRaw),
    isRemoval: isRemoval ? .Yes : .No, container: container)
}

@_cdecl("RenderBlockFlowScion_inlineLayoutHasDetachedContent")
func RenderBlockFlowScion_inlineLayoutHasDetachedContent(_ blockFlowRaw: UnsafeRawPointer) -> Bool {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.inlineLayoutHasDetachedContent()
}

@_cdecl("RenderBlockFlowScion_maxPositiveMarginBefore")
func RenderBlockFlowScion_maxPositiveMarginBefore(_ blockFlowRaw: UnsafeRawPointer) -> Int32 {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.maxPositiveMarginBefore().rawValue()
}

@_cdecl("RenderBlockFlowScion_maxNegativeMarginBefore")
func RenderBlockFlowScion_maxNegativeMarginBefore(_ blockFlowRaw: UnsafeRawPointer) -> Int32 {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.maxNegativeMarginBefore().rawValue()
}

@_cdecl("RenderBlockFlowScion_maxPositiveMarginAfter")
func RenderBlockFlowScion_maxPositiveMarginAfter(_ blockFlowRaw: UnsafeRawPointer) -> Int32 {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.maxPositiveMarginAfter().rawValue()
}

@_cdecl("RenderBlockFlowScion_maxNegativeMarginAfter")
func RenderBlockFlowScion_maxNegativeMarginAfter(_ blockFlowRaw: UnsafeRawPointer) -> Int32 {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  return blockFlow.maxNegativeMarginAfter().rawValue()
}

@_cdecl("RenderBlockFlowScion_styleWillChange")
func RenderBlockFlowScion_styleWillChange(
  _ blockFlowRaw: UnsafeRawPointer, _ diffRaw: UInt8, _ newStyleRaw: UnsafeRawPointer
) {
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  let diff = StyleDifference(rawValue: diffRaw)!
  let newStyle = convert_render_style(p: newStyleRaw)
  blockFlow.styleWillChange(diff: diff, newStyle: newStyle)
}

@_cdecl("RenderBlockFlowScion_firstLineBaseline")
func RenderBlockFlowScion_firstLineBaseline(_ blockFlowRaw: UnsafeRawPointer)
  -> OptionalLayoutUnitRaw
{
  let blockFlow = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(blockFlowRaw).takeUnretainedValue()
  guard let baseline = blockFlow.firstLineBaseline() else {
    return OptionalLayoutUnitRaw(value: 0, is_valid: false)
  }
  return OptionalLayoutUnitRaw(value: baseline.rawValue(), is_valid: true)
}

@_cdecl("RenderBlockScion_markPositionedObjectsForLayout")
func RenderBlockScion_markPositionedObjectsForLayout(_ blockRaw: UnsafeMutableRawPointer) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.markPositionedObjectsForLayout()
}

@_cdecl("RenderBlockScion_insertPositionedObject")
func RenderBlockScion_insertPositionedObject(
  _ blockRaw: UnsafeMutableRawPointer, _ positionedRaw: UnsafeMutableRawPointer
) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  let positioned = createRenderObjectWrapperOrNative(positionedRaw) as! RenderBoxWrapper
  block.insertPositionedObject(positioned: positioned)
}

@_cdecl("RenderBlockScion_removePositionedObjects")
func RenderBlockScion_removePositionedObjects(
  _ blockRaw: UnsafeMutableRawPointer, _ newContainingBlockCandidateRaw: UnsafeMutableRawPointer?,
  _ sameContainingBlock: Bool
) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  let newContainingBlockCandidate =
    newContainingBlockCandidateRaw != nil
    ? (createRenderObjectWrapperOrNative(newContainingBlockCandidateRaw!) as! RenderBlockWrapper)
    : nil
  let containingBlockState: ContainingBlockState =
    sameContainingBlock ? .SameContainingBlock : .NewContainingBlock
  block.removePositionedObjects(
    newContainingBlockCandidate: newContainingBlockCandidate,
    containingBlockState: containingBlockState)
}

@_cdecl("RenderBlockScion_addPercentHeightDescendant")
func RenderBlockScion_addPercentHeightDescendant(
  _ blockRaw: UnsafeMutableRawPointer, _ descendantRaw: UnsafeMutableRawPointer
) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  let descendant = createRenderObjectWrapperOrNative(descendantRaw) as! RenderBoxWrapper
  block.addPercentHeightDescendant(descendant: descendant)
}

@_cdecl("RenderBlockScion_setHasMarginBeforeQuirk")
func RenderBlockScion_setHasMarginBeforeQuirk(_ blockRaw: UnsafeMutableRawPointer, _ b: Bool) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.setHasMarginBeforeQuirk(b: b)
}

@_cdecl("RenderBlockScion_setHasMarginAfterQuirk")
func RenderBlockScion_setHasMarginAfterQuirk(_ blockRaw: UnsafeMutableRawPointer, _ b: Bool) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.setHasMarginAfterQuirk(b: b)
}

@_cdecl("RenderBlockScion_hasMarginBeforeQuirk")
func RenderBlockScion_hasMarginBeforeQuirk(_ blockRaw: UnsafeRawPointer) -> Bool {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.hasMarginBeforeQuirk()
}

@_cdecl("RenderBlockScion_hasMarginAfterQuirk")
func RenderBlockScion_hasMarginAfterQuirk(_ blockRaw: UnsafeRawPointer) -> Bool {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.hasMarginAfterQuirk()
}

@_cdecl("RenderBlockScion_markForPaginationRelayoutIfNeeded")
func RenderBlockScion_markForPaginationRelayoutIfNeeded(_ blockRaw: UnsafeMutableRawPointer) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.markForPaginationRelayoutIfNeeded()
}

@_cdecl("RenderBlockScion_intrinsicBorderForFieldset")
func RenderBlockScion_intrinsicBorderForFieldset(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.intrinsicBorderForFieldset().rawValue()
}

@_cdecl("RenderBlockScion_borderTop")
func RenderBlockScion_borderTop(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.borderTop().rawValue()
}

@_cdecl("RenderBlockScion_borderBottom")
func RenderBlockScion_borderBottom(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.borderBottom().rawValue()
}

@_cdecl("RenderBlockScion_borderLeft")
func RenderBlockScion_borderLeft(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.borderLeft().rawValue()
}

@_cdecl("RenderBlockScion_borderRight")
func RenderBlockScion_borderRight(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.borderRight().rawValue()
}

@_cdecl("RenderBlockScion_borderBefore")
func RenderBlockScion_borderBefore(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.borderBefore().rawValue()
}

@_cdecl("RenderBlockScion_setMarginBeforeForChild")
func RenderBlockScion_setMarginBeforeForChild(
  _ blockRaw: UnsafeRawPointer, _ childRaw: UnsafeMutableRawPointer, _ valueRaw: Int32
) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.setMarginBeforeForChild(
    child: createRenderObjectWrapper(childRaw) as! RenderBoxWrapper,
    value: LayoutUnit.fromRawValue(value: valueRaw))
}

@_cdecl("RenderBlockScion_setMarginAfterForChild")
func RenderBlockScion_setMarginAfterForChild(
  _ blockRaw: UnsafeRawPointer, _ childRaw: UnsafeMutableRawPointer, _ valueRaw: Int32
) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.setMarginAfterForChild(
    child: createRenderObjectWrapper(childRaw) as! RenderBoxWrapper,
    value: LayoutUnit.fromRawValue(value: valueRaw))
}

func wkRenderObject(_ obj: RenderObjectWrapper?) -> UnsafeMutableRawPointer? {
  if obj == nil { return nil }
  return obj!.isNativeImpl() ? obj!.getWk() : obj!.id()
}

@_cdecl("RenderBlockScion_getFirstLetter")
func RenderBlockScion_getFirstLetter(
  _ blockRaw: UnsafeRawPointer, _ skipObjectRaw: UnsafeMutableRawPointer?
) -> FirstLetterRenderObjectsRaw {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  let skipObject = skipObjectRaw != nil ? createRenderObjectWrapperOrNative(skipObjectRaw!) : nil
  let firstLetterRenderObjects = block.getFirstLetter(skipObject: skipObject)
  let firstLetter = firstLetterRenderObjects.firstLetter
  let firstLetterContainer = firstLetterRenderObjects.firstLetterContainer
  return FirstLetterRenderObjectsRaw(
    firstLetter: wkRenderObject(firstLetter),
    firstLetterContainer: wkRenderObject(firstLetterContainer))
}

@_cdecl("RenderBlockScion_canHaveChildren")
func RenderBlockScion_canHaveChildren(_ blockRaw: UnsafeRawPointer) -> Bool {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.canHaveChildren()
}

@_cdecl("RenderBlockScion_hasPositionedObjects")
func RenderBlockScion_hasPositionedObjects(_ blockRaw: UnsafeRawPointer) -> Bool {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.hasPositionedObjects()
}

@_cdecl("RenderBlockScion_logicalLeftOffsetForContent")
func RenderBlockScion_logicalLeftOffsetForContent(_ blockRaw: UnsafeRawPointer) -> Int32 {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.logicalLeftOffsetForContent().rawValue()
}

@_cdecl("RenderBlockScion_availableLogicalHeightForPercentageComputation")
func RenderBlockScion_availableLogicalHeightForPercentageComputation(_ blockRaw: UnsafeRawPointer)
  -> OptionalLayoutUnitRaw
{
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  guard let height = block.availableLogicalHeightForPercentageComputation() else {
    return OptionalLayoutUnitRaw(value: 0, is_valid: false)
  }
  return OptionalLayoutUnitRaw(value: height.rawValue(), is_valid: true)
}

@_cdecl("RenderBlockScion_shouldResetChildLogicalHeightBeforeLayout")
func RenderBlockScion_shouldResetChildLogicalHeightBeforeLayout(_ blockRaw: UnsafeRawPointer)
  -> Bool
{
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.shouldResetChildLogicalHeightBeforeLayout()
}

@_cdecl("RenderBlockScion_layout")
func RenderBlockScion_layout(_ blockRaw: UnsafeMutableRawPointer) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.layout()
}

@_cdecl("RenderBlockScion_paint")
func RenderBlockScion_paint(
  _ blockRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ paintOffset: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  block.paint(paintInfo: &paintInfo, paintOffset: convertLayoutPointRaw(paintOffset))
}

@_cdecl("RenderTableSectionScion_paint")
func RenderTableSectionScion_paint(
  _ sectionRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ paintOffset: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let section = Unmanaged<RenderTableSectionWrapper>.fromOpaque(sectionRaw).takeUnretainedValue()
  section.paint(paintInfo: &paintInfo, paintOffset: convertLayoutPointRaw(paintOffset))
}

@_cdecl("RenderBlockScion_debugDescription")
func RenderBlockScion_debugDescription(_ blockRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.debugDescription().p
}

@_cdecl("RenderBlockScion_isInlineBlockOrInlineTable")
func RenderBlockScion_isInlineBlockOrInlineTable(_ blockRaw: UnsafeRawPointer) -> Bool {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.isInlineBlockOrInlineTable()
}

@_cdecl("RenderBlockScion_isSelfCollapsingBlock")
func RenderBlockScion_isSelfCollapsingBlock(_ blockRaw: UnsafeRawPointer) -> Bool {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.isSelfCollapsingBlock()
}

@_cdecl("RenderBlockScion_outlineStyleForRepaint")
func RenderBlockScion_outlineStyleForRepaint(_ blockRaw: UnsafeRawPointer) -> UnsafeRawPointer {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  return block.outlineStyleForRepaint().p!
}

// TODO(asuhan): remove the methods below when native GlyphDisplayListCache is available
@_cdecl("InlineDisplayBoxScion_isInGlyphDisplayListCache")
func InlineDisplayBoxScion_isInGlyphDisplayListCache(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<InlineDisplay.Box>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isInGlyphDisplayListCache
}

@_cdecl("InlineDisplayBoxScion_setIsInGlyphDisplayListCache")
func InlineDisplayBoxScion_setIsInGlyphDisplayListCache(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<InlineDisplay.Box>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setIsInGlyphDisplayListCache()
}

@_cdecl("InlineDisplayBoxScion_removeFromGlyphDisplayListCache")
func InlineDisplayBoxScion_removeFromGlyphDisplayListCache(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<InlineDisplay.Box>.fromOpaque(boxRaw).takeUnretainedValue()
  box.removeFromGlyphDisplayListCache()
}

@_cdecl("LegacyInlineTextBoxScion_isInGlyphDisplayListCache")
func LegacyInlineTextBoxScion_isInGlyphDisplayListCache(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<LegacyInlineTextBox>.fromOpaque(boxRaw).takeUnretainedValue()
  return box.isInGlyphDisplayListCache
}

@_cdecl("LegacyInlineTextBoxScion_setIsInGlyphDisplayListCache")
func LegacyInlineTextBoxScion_setIsInGlyphDisplayListCache(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<LegacyInlineTextBox>.fromOpaque(boxRaw).takeUnretainedValue()
  box.setIsInGlyphDisplayListCache()
}

@_cdecl("LegacyInlineTextBoxScion_removeFromGlyphDisplayListCache")
func LegacyInlineTextBoxScion_removeFromGlyphDisplayListCache(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<LegacyInlineTextBox>.fromOpaque(boxRaw).takeUnretainedValue()
  box.removeFromGlyphDisplayListCache()
}

@_cdecl("RenderTreeAsText_writeTextRuns")
func RenderTreeAsText_writeTextRuns(_ textRaw: UnsafeRawPointer, _ tsRaw: UnsafeMutableRawPointer) {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  let ts = TextStream(tsRaw)
  writeTextRuns(text, ts)
}

@_cdecl("FloatingObjectScion_renderer")
func FloatingObjectScion_renderer(_ floatingRaw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let floating = Unmanaged<FloatingObjectWrapper>.fromOpaque(floatingRaw).takeUnretainedValue()
  return floating.renderer!.id()
}

@_cdecl("ComputeFloatOffsetForFloatLayoutAdapter_lowValue")
func ComputeFloatOffsetForFloatLayoutAdapter_lowValue(_ raw: UnsafeRawPointer) -> Int32 {
  let adapter = Unmanaged<ComputeFloatOffsetAdapter>.fromOpaque(raw)
    .takeUnretainedValue()
  return adapter.lowValue().rawValue()
}

@_cdecl("ComputeFloatOffsetForFloatLayoutAdapter_highValue")
func ComputeFloatOffsetForFloatLayoutAdapter_highValue(_ raw: UnsafeRawPointer) -> Int32 {
  let adapter = Unmanaged<ComputeFloatOffsetAdapter>.fromOpaque(raw)
    .takeUnretainedValue()
  return adapter.highValue().rawValue()
}

@_cdecl("ComputeFloatOffsetForFloatLayoutAdapter_collectIfNeeded")
func ComputeFloatOffsetForFloatLayoutAdapter_collectIfNeeded(
  _ raw: UnsafeMutableRawPointer, _ low: Int32, _ high: Int32, _ obj: UnsafeMutableRawPointer
) {
  let adapter = Unmanaged<ComputeFloatOffsetAdapter>.fromOpaque(raw)
    .takeUnretainedValue()
  adapter.collectIfNeeded(FloatingObjectInterval(low: low, high: high, obj: obj))
}

@_cdecl("FindNextFloatLogicalBottomAdapter_lowValue")
func FindNextFloatLogicalBottomAdapter_lowValue(_ raw: UnsafeRawPointer) -> Int32 {
  let adapter = Unmanaged<FindNextFloatLogicalBottomAdapter>.fromOpaque(raw)
    .takeUnretainedValue()
  return adapter.lowValue().rawValue()
}

@_cdecl("FindNextFloatLogicalBottomAdapter_highValue")
func FindNextFloatLogicalBottomAdapter_highValue(_ raw: UnsafeRawPointer) -> Int32 {
  let adapter = Unmanaged<FindNextFloatLogicalBottomAdapter>.fromOpaque(raw)
    .takeUnretainedValue()
  return adapter.highValue().rawValue()
}

@_cdecl("FindNextFloatLogicalBottomAdapter_collectIfNeeded")
func FindNextFloatLogicalBottomAdapter_collectIfNeeded(
  _ raw: UnsafeMutableRawPointer, _ low: Int32, _ high: Int32, _ obj: UnsafeMutableRawPointer
) {
  let adapter = Unmanaged<FindNextFloatLogicalBottomAdapter>.fromOpaque(raw)
    .takeUnretainedValue()
  adapter.collectIfNeeded(FloatingObjectInterval(low: low, high: high, obj: obj))
}

@_cdecl("TextBoxIterator_create")
func TextBoxIterator_create() -> UnsafeMutableRawPointer {
  let it = InlineIterator.TextBoxIterator()
  let unmanaged = Unmanaged.passRetained(it)
  return unmanaged.toOpaque()
}

@_cdecl("TextBoxIterator_bool")
func TextBoxIterator_bool(_ raw: UnsafeRawPointer) -> Bool {
  let it = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(raw).takeUnretainedValue()
  return it.bool()
}

@_cdecl("TextBoxIterator_get")
func TextBoxIterator_get(_ raw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let it = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(raw).takeUnretainedValue()
  let box = it.get()
  let unmanaged = Unmanaged.passUnretained(box)
  return unmanaged.toOpaque()
}

@_cdecl("TextBoxIterator_eq")
func TextBoxIterator_eq(_ lhsRaw: UnsafeRawPointer, _ rhsRaw: UnsafeRawPointer) -> Bool {
  let lhs = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(lhsRaw).takeUnretainedValue()
  let rhs = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(rhsRaw).takeUnretainedValue()
  return lhs == rhs
}

@_cdecl("TextBoxIterator_start")
func TextBoxIterator_start(_ raw: UnsafeRawPointer) -> UInt32 {
  let it = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(raw).takeUnretainedValue()
  return it.get().start()
}

@_cdecl("TextBoxIterator_length")
func TextBoxIterator_length(_ raw: UnsafeRawPointer) -> UInt32 {
  let it = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(raw).takeUnretainedValue()
  return it.get().length()
}

@_cdecl("TextBoxIterator_end")
func TextBoxIterator_end(_ raw: UnsafeRawPointer) -> UInt32 {
  let it = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(raw).takeUnretainedValue()
  return it.get().end()
}

@_cdecl("TextBoxIterator_isOnSameLineAs")
func TextBoxIterator_isOnSameLineAs(_ lhsRaw: UnsafeRawPointer, _ rhsRaw: UnsafeRawPointer) -> Bool
{
  let lhs = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(lhsRaw).takeUnretainedValue()
  let rhs = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(rhsRaw).takeUnretainedValue()
  return lhs.get().lineBox() == rhs.get().lineBox()
}

@_cdecl("TextBoxIterator_nextTextBox")
func TextBoxIterator_nextTextBox(_ raw: UnsafeRawPointer) -> UnsafeMutableRawPointer {
  let it = Unmanaged<InlineIterator.TextBoxIterator>.fromOpaque(raw).takeUnretainedValue()
  let box = it.get().nextTextBox()
  let unmanaged = Unmanaged.passRetained(box)
  return unmanaged.toOpaque()
}

@_cdecl("InlineIterator_hasInlineRunForText")
func InlineIterator_hasInlineRunForText(_ textRaw: UnsafeRawPointer) -> Bool {
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  return InlineIterator.firstTextBoxFor(text).bool()
}

@_cdecl("InlineIterator_hasInlineRunForBox")
func InlineIterator_hasInlineRunForBox(_ boxRaw: UnsafeRawPointer) -> Bool {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  return InlineIterator.boxFor(box).bool()
}

@_cdecl("InlineIterator_hasInlineRunForLineBreak")
func InlineIterator_hasInlineRunForLineBreak(_ lineBreakRaw: UnsafeRawPointer) -> Bool {
  let lineBreak = Unmanaged<RenderLineBreakWrapper>.fromOpaque(lineBreakRaw).takeUnretainedValue()
  return InlineIterator.boxFor(lineBreak).bool()
}

@_cdecl("InlineIterator_firstTextBoxInLogicalOrderFor")
func InlineIterator_firstTextBoxInLogicalOrderFor(_ textRaw: UnsafeRawPointer)
  -> UnsafeMutableRawPointer
{
  let text = Unmanaged<RenderTextWrapper>.fromOpaque(textRaw).takeUnretainedValue()
  let (textBox, _) = InlineIterator.firstTextBoxInLogicalOrderFor(text)
  let unmanaged = Unmanaged.passRetained(textBox)
  return unmanaged.toOpaque()
}

@_cdecl("RenderObjectScion_caretMaxOffset")
func RenderObjectScion_caretMaxOffset(_ objectRaw: UnsafeRawPointer) -> Int32 {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.caretMaxOffset()
}

@_cdecl("RenderObjectScion_previousOffset")
func RenderObjectScion_previousOffset(_ objectRaw: UnsafeRawPointer, _ current: Int32) -> Int32 {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.previousOffset(current)
}

@_cdecl("RenderObjectScion_previousOffsetForBackwardDeletion")
func RenderObjectScion_previousOffsetForBackwardDeletion(
  _ objectRaw: UnsafeRawPointer, _ current: Int32
) -> Int32 {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.previousOffsetForBackwardDeletion(current)
}

@_cdecl("RenderObjectScion_usesBoundaryCaching")
func RenderObjectScion_usesBoundaryCaching(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.usesBoundaryCaching()
}

@_cdecl("RenderElementScion_didRemoveCachedImageClient")
func RenderElementScion_didRemoveCachedImageClient(
  _ elementRaw: UnsafeMutableRawPointer, _ cachedImageRaw: UnsafeMutableRawPointer
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  element.didRemoveCachedImageClient(CachedImageWrapper(p: cachedImageRaw))
}

@_cdecl("RenderElementScion_imageOrientation")
func RenderElementScion_imageOrientation(_ elementRaw: UnsafeRawPointer) -> UInt8 {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  return element.imageOrientation().orientation().rawValue
}

@_cdecl("RenderObjectScion_imageChanged")
func RenderObjectScion_imageChanged(
  _ objectRaw: UnsafeMutableRawPointer, _ imageRaw: UnsafeMutableRawPointer?, _ hasRect: Bool,
  _ rect: IntRectRaw
) {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.imageChanged(
    cachedImage: imageRaw.map { CachedImageWrapper(p: $0) }, hasRect ? convertIntRect(rect) : nil)
}

@_cdecl("RenderObjectScion_nextOffset")
func RenderObjectScion_nextOffset(_ objectRaw: UnsafeRawPointer, _ current: Int32) -> Int32 {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.nextOffset(current)
}

@_cdecl("RenderTextScion_trimmedPreferredWidths")
func RenderTextScion_trimmedPreferredWidths(
  _ renderTextRaw: UnsafeMutableRawPointer, _ leadWidth: Float32,
  _ stripFrontSpacesRaw: UnsafeMutablePointer<Bool>
) -> RenderTextWidthsRaw {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  let widths = renderText.trimmedPreferredWidths(
    leadWidth: leadWidth, stripFrontSpaces: &stripFrontSpacesRaw.pointee)
  return RenderTextWidthsRaw(
    min: widths.min, max: widths.max, beginMin: widths.beginMin, endMin: widths.endMin,
    beginMax: widths.beginMax, endMax: widths.endMax, beginWS: widths.beginWS,
    endWS: widths.endWS, endZeroSpace: widths.endZeroSpace,
    hasBreakableChar: widths.hasBreakableChar, hasBreak: widths.hasBreak,
    endsWithBreak: widths.endsWithBreak)
}

@_cdecl("RenderTextScion_containsOnlyCollapsibleWhitespace")
func RenderTextScion_containsOnlyCollapsibleWhitespace(_ renderTextRaw: UnsafeRawPointer) -> Bool {
  let renderText = Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
  return renderText.containsOnlyCollapsibleWhitespace()
}

@_cdecl("RenderTreeBuilderScion_removeFloatingObjects")
func RenderTreeBuilderScion_removeFloatingObjects(_ blockRaw: UnsafeMutableRawPointer) {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  RenderTreeBuilder.removeFloatingObjects(renderer: block)
}

@_cdecl("LegacyRenderSVGRootScion_isEmbeddedThroughSVGImage")
func LegacyRenderSVGRootScion_isEmbeddedThroughSVGImage(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isEmbeddedThroughSVGImage()
}

@_cdecl("LegacyRenderSVGRootScion_setNeedsBoundariesUpdate")
func LegacyRenderSVGRootScion_setNeedsBoundariesUpdate(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setNeedsBoundariesUpdate()
}

@_cdecl("LegacyRenderSVGRootScion_setNeedsTransformUpdate")
func LegacyRenderSVGRootScion_setNeedsTransformUpdate(_ objectRaw: UnsafeMutableRawPointer) {
  let object = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  object.setNeedsTransformUpdate()
}

@_cdecl("RenderImageScion_canHaveChildren")
func RenderImageScion_canHaveChildren(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderImageWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.canHaveChildren()
}

@_cdecl("RenderImageScion_imageDevicePixelRatio")
func RenderImageScion_imageDevicePixelRatio(_ objectRaw: UnsafeRawPointer) -> Float32 {
  let object = Unmanaged<RenderImageWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.imageDevicePixelRatio()
}

@_cdecl("RenderImageScion_isGeneratedContent")
func RenderImageScion_isGeneratedContent(_ objectRaw: UnsafeRawPointer) -> Bool {
  let object = Unmanaged<RenderImageWrapper>.fromOpaque(objectRaw).takeUnretainedValue()
  return object.isGeneratedContent()
}

@_cdecl("RenderElementScion_isVisibleInViewport")
func RenderElementScion_isVisibleInViewport(_ raw: UnsafeRawPointer) -> Bool {
  let renderer = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.isVisibleInViewport()
}

@_cdecl("RenderElementScion_imageFrameAvailable")
func RenderElementScion_imageFrameAvailable(
  _ raw: UnsafeMutableRawPointer, _ imageRaw: UnsafeMutableRawPointer, _ animatingState: UInt8,
  _ hasChangeRect: Bool, _ changeRect: IntRectRaw
) -> UInt8 {
  let renderer = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.imageFrameAvailable(
    CachedImageWrapper(p: imageRaw), ImageAnimatingState(rawValue: animatingState)!,
    hasChangeRect ? convertIntRect(changeRect) : nil
  ).rawValue
}

@_cdecl("RenderElementScion_imageVisibleInViewport")
func RenderElementScion_imageVisibleInViewport(
  _ raw: UnsafeRawPointer, _ documentRaw: UnsafeRawPointer
) -> UInt8 {
  let renderer = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.imageVisibleInViewport(documentRaw).rawValue
}

@_cdecl("RenderElementScion_notifyFinished")
func RenderElementScion_notifyFinished(
  _ raw: UnsafeMutableRawPointer, _ resourceRaw: UnsafeMutableRawPointer
) {
  let renderer = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.notifyFinished(CachedResourceWrapper(p: resourceRaw))
}

@_cdecl("RenderElementScion_scheduleRenderingUpdateForImage")
func RenderElementScion_scheduleRenderingUpdateForImage(_ raw: UnsafeMutableRawPointer) {
  let renderer = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.scheduleRenderingUpdateForImage()
}

@_cdecl("RenderElementScion_allowsAnimation")
func RenderElementScion_allowsAnimation(_ raw: UnsafeRawPointer) -> Bool {
  let renderer = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.allowsAnimation()
}

@_cdecl("RenderBlockFlowScion_inlineBlockBaseline")
func RenderBlockFlowScion_inlineBlockBaseline(_ raw: UnsafeRawPointer, _ isVertical: Bool)
  -> OptionalLayoutUnitRaw
{
  let renderer = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(raw).takeUnretainedValue()
  return toOptionalLayoutUnitRaw(
    renderer.inlineBlockBaseline(isVertical ? .VerticalLine : .HorizontalLine))
}

@_cdecl("RenderViewScion_pageCount")
func RenderViewScion_pageCount(_ raw: UnsafeRawPointer) -> UInt32 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(raw).takeUnretainedValue()
  return view.pageCount()
}

@_cdecl("RenderViewScion_registerForVisibleInViewportCallback")
func RenderViewScion_registerForVisibleInViewportCallback(
  _ raw: UnsafeMutableRawPointer, _ rendererRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(raw).takeUnretainedValue()
  view.registerForVisibleInViewportCallback(
    createRenderObjectWrapperOrNative(rendererRaw) as! RenderElementWrapper)
}

@_cdecl("RenderViewScion_unregisterForVisibleInViewportCallback")
func RenderViewScion_unregisterForVisibleInViewportCallback(
  _ raw: UnsafeMutableRawPointer, _ rendererRaw: UnsafeMutableRawPointer
) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(raw).takeUnretainedValue()
  view.unregisterForVisibleInViewportCallback(
    createRenderObjectWrapperOrNative(rendererRaw) as! RenderElementWrapper)
}

@_cdecl("RenderViewScion_destroyImageQualityController")
func RenderViewScion_destroyImageQualityController(_ raw: UnsafeMutableRawPointer) {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(raw).takeUnretainedValue()
  view.destroyImageQualityController()
}

@_cdecl("RenderListItemScion_markerTextWithoutSuffix")
func RenderListItemScion_markerTextWithoutSuffix(_ raw: UnsafeRawPointer) -> UnsafeRawPointer? {
  let item = Unmanaged<RenderListItemWrapper>.fromOpaque(raw).takeUnretainedValue()
  return wk_interop.StringView_new_copy(item.markerTextWithoutSuffix().p)
}

@_cdecl("RenderListItemScion_markerTextWithSuffix")
func RenderListItemScion_markerTextWithSuffix(_ raw: UnsafeRawPointer) -> UnsafeRawPointer? {
  let item = Unmanaged<RenderListItemWrapper>.fromOpaque(raw).takeUnretainedValue()
  return wk_interop.StringView_new_copy(item.markerTextWithSuffix().p)
}

@_cdecl("RenderWidgetScion_requiresAcceleratedCompositing")
func RenderWidgetScion_requiresAcceleratedCompositing(_ raw: UnsafeRawPointer) -> Bool {
  let renderer = Unmanaged<RenderWidgetWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.requiresAcceleratedCompositing()
}

@_cdecl("RenderImageScion_areaElementFocusChanged")
func RenderImageScion_areaElementFocusChanged(
  _ raw: UnsafeMutableRawPointer, _ elementRaw: UnsafeMutableRawPointer
) {
  let image = Unmanaged<RenderImageWrapper>.fromOpaque(raw).takeUnretainedValue()
  image.areaElementFocusChanged(HTMLAreaElementWrapper(p: elementRaw))
}

@_cdecl("RenderBoxScion_clientLeft")
func RenderBoxScion_clientLeft(_ raw: UnsafeRawPointer) -> Int32 {
  let renderer = Unmanaged<RenderBoxWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.clientLeft().rawValue()
}

@_cdecl("RenderBoxScion_clientTop")
func RenderBoxScion_clientTop(_ raw: UnsafeRawPointer) -> Int32 {
  let renderer = Unmanaged<RenderBoxWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.clientTop().rawValue()
}

@_cdecl("RenderBoxScion_scrollWidth")
func RenderBoxScion_scrollWidth(_ raw: UnsafeRawPointer) -> Int32 {
  let renderer = Unmanaged<RenderBoxWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.scrollWidth()
}

@_cdecl("RenderBoxScion_scrollHeight")
func RenderBoxScion_scrollHeight(_ raw: UnsafeRawPointer) -> Int32 {
  let renderer = Unmanaged<RenderBoxWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.scrollHeight()
}

@_cdecl("RenderBoxScion_clipRect")
func RenderBoxScion_clipRect(
  _ raw: UnsafeRawPointer, _ location: LayoutPointRaw,
  _ fragmentRaw: UnsafeMutableRawPointer?
) -> LayoutRectRaw {
  let renderer = Unmanaged<RenderBoxWrapper>.fromOpaque(raw).takeUnretainedValue()
  let fragment =
    fragmentRaw != nil
    ? createRenderObjectWrapperOrNative(fragmentRaw!) as! RenderFragmentContainerWrapper? : nil
  return convertLayoutRect(
    renderer.clipRect(location: convertLayoutPointRaw(location), fragment: fragment))
}

@_cdecl("RenderBoxScion_maskClipRect")
func RenderBoxScion_maskClipRect(
  _ raw: UnsafeRawPointer, _ paintOffset: LayoutPointRaw
) -> LayoutRectRaw {
  let renderer = Unmanaged<RenderBoxWrapper>.fromOpaque(raw).takeUnretainedValue()
  return convertLayoutRect(
    renderer.maskClipRect(paintOffset: convertLayoutPointRaw(paintOffset)))
}

@_cdecl("RenderBoxScion_availableLogicalHeight")
func RenderBoxScion_availableLogicalHeight(
  _ raw: UnsafeRawPointer, _ includeMarginBorderPadding: Bool
) -> Int32 {
  let renderer = Unmanaged<RenderBoxWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.availableLogicalHeight(
    heightType: includeMarginBorderPadding
      ? .IncludeMarginBorderPadding : .ExcludeMarginBorderPadding
  ).rawValue()
}

@_cdecl("RenderBlockFlowScion_markSiblingsWithFloatsForLayout")
func RenderBlockFlowScion_markSiblingsWithFloatsForLayout(
  _ raw: UnsafeMutableRawPointer, _ floatRaw: UnsafeMutableRawPointer?
) {
  let renderer = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(raw).takeUnretainedValue()
  let floatToRemove =
    floatRaw != nil ? createRenderObjectWrapperOrNative(floatRaw!) as! RenderBoxWrapper? : nil
  renderer.markSiblingsWithFloatsForLayout(floatToRemove: floatToRemove)
}

@_cdecl("RenderImageScion_setImageDevicePixelRatio")
func RenderImageScion_setImageDevicePixelRatio(
  _ raw: UnsafeMutableRawPointer, _ factor: Float32
) {
  let renderer = Unmanaged<RenderImageWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.setImageDevicePixelRatio(factor)
}

@_cdecl("RenderTableRowScion_section")
func RenderTableRowScion_section(
  _ raw: UnsafeRawPointer
) -> UnsafeMutableRawPointer? {
  let renderer = Unmanaged<RenderTableRowWrapper>.fromOpaque(raw).takeUnretainedValue()
  return wkRenderObject(renderer.section())
}

@_cdecl("RenderGridScion_autoRepeatCountForDirection")
func RenderGridScion_autoRepeatCountForDirection(
  _ raw: UnsafeRawPointer, _ isForColumns: Bool
) -> UInt32 {
  let renderer = Unmanaged<RenderGridWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.autoRepeatCountForDirection(direction: isForColumns ? .ForColumns : .ForRows)
}

@_cdecl("RenderElementScion_hasPausedImageAnimations")
func RenderElementScion_hasPausedImageAnimations(
  _ raw: UnsafeRawPointer
) -> Bool {
  let renderer = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.hasPausedImageAnimations()
}

@_cdecl("RenderObjectScion_updateHitTestResult")
func RenderObjectScion_updateHitTestResult(
  _ viewRaw: UnsafeMutableRawPointer, _ resultRaw: UnsafeMutablePointer<HitTestResultRaw>,
  _ pointRaw: LayoutPointRaw
) {
  let view = Unmanaged<RenderObjectWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  var result = convertHitTestResult(resultRaw.pointee)
  view.updateHitTestResult(result: &result, point: convertLayoutPointRaw(pointRaw))
  resultRaw.pointee.innerNode = result.innerNode()?.p
  resultRaw.pointee.innerNonSharedNode = result.innerNonSharedNode()?.p
  resultRaw.pointee.localPoint = convertLayoutPoint(result.localPoint)
}

@_cdecl("RenderBoxScion_createAnonymousBoxWithSameTypeAs")
func RenderBoxScion_createAnonymousBoxWithSameTypeAs(
  _ boxRaw: UnsafeRawPointer, _ rendererRaw: UnsafeMutableRawPointer
) -> UnsafeMutableRawPointer? {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  let renderer = createRenderObjectWrapperOrNative(rendererRaw) as! RenderBoxWrapper
  return wkRenderObject(box.createAnonymousBoxWithSameTypeAs(renderer: renderer))
}

@_cdecl("RenderGridScion_explicitGridStartForDirection")
func RenderGridScion_explicitGridStartForDirection(
  _ raw: UnsafeRawPointer, _ isForColumns: Bool
) -> UInt32 {
  let grid = Unmanaged<RenderGridWrapper>.fromOpaque(raw).takeUnretainedValue()
  return grid.currentGrid().explicitGridStart(direction: isForColumns ? .ForColumns : .ForRows)
}

@_cdecl("RenderElementScion_isFlexItemIncludingDeprecated")
func RenderElementScion_isFlexItemIncludingDeprecated(_ raw: UnsafeRawPointer) -> Bool {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(raw).takeUnretainedValue()
  return element.isFlexItemIncludingDeprecated()
}

@_cdecl("RenderBlockScion_positionForPoint")
func RenderBlockScion_positionForPoint(
  _ blockRaw: UnsafeMutableRawPointer, _ pointRaw: LayoutPointRaw, _ sourceRaw: Bool,
  _ fragmentRaw: UnsafeMutableRawPointer?
) -> VisiblePositionRaw {
  let block = Unmanaged<RenderBlockWrapper>.fromOpaque(blockRaw).takeUnretainedValue()
  var fragment: RenderFragmentContainerWrapper? = nil
  if let fragmentRaw {
    fragment = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(fragmentRaw)
      .takeUnretainedValue()
  }
  return block.positionForPoint(
    convertLayoutPointRaw(pointRaw), sourceRaw ? .User : .Script, fragment
  ).raw()
}

@_cdecl("RenderDeprecatedFlexibleBoxScion_layoutBlock")
func RenderDeprecatedFlexibleBoxScion_layoutBlock(
  _ raw: UnsafeMutableRawPointer, _ relayoutChildren: Bool
) {
  let flexibleBox = Unmanaged<RenderDeprecatedFlexibleBoxWrapper>.fromOpaque(raw)
    .takeUnretainedValue()
  flexibleBox.layoutBlock(relayoutChildren: relayoutChildren)
}

@_cdecl("LegacyRenderSVGRootScion_isEmbeddedThroughFrameContainingSVGDocument")
func LegacyRenderSVGRootScion_isEmbeddedThroughFrameContainingSVGDocument(
  _ raw: UnsafeRawPointer
) -> Bool {
  let object = Unmanaged<LegacyRenderSVGRootWrapper>.fromOpaque(raw).takeUnretainedValue()
  return object.isEmbeddedThroughFrameContainingSVGDocument()
}

@_cdecl("RenderWidgetScion_paint")
func RenderWidgetScion_paint(
  _ widgetRaw: UnsafeMutableRawPointer, _ paintInfoRaw: UnsafeMutableRawPointer,
  _ paintOffset: LayoutPointRaw
) {
  var paintInfo = PaintInfoWrapper(p: paintInfoRaw)
  let widget = Unmanaged<RenderWidgetWrapper>.fromOpaque(widgetRaw).takeUnretainedValue()
  widget.paint(paintInfo: &paintInfo, paintOffset: convertLayoutPointRaw(paintOffset))
}

@_cdecl("RenderBoxScion_removeFloatingAndInvalidateForLayout")
func RenderBoxScion_removeFloatingAndInvalidateForLayout(_ boxRaw: UnsafeMutableRawPointer) {
  let box = Unmanaged<RenderBoxWrapper>.fromOpaque(boxRaw).takeUnretainedValue()
  box.removeFloatingAndInvalidateForLayout()
}

@_cdecl("RenderElementScion_resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants")
func RenderElementScion_resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(
  _ elementRaw: UnsafeMutableRawPointer, _ fragmentedFlowRaw: UnsafeMutableRawPointer?
) {
  let element = Unmanaged<RenderElementWrapper>.fromOpaque(elementRaw).takeUnretainedValue()
  var fragmentedFlow: RenderFragmentedFlowWrapper? = nil
  if let fragmentedFlowRaw {
    fragmentedFlow = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(fragmentedFlowRaw)
      .takeUnretainedValue()
  }
  element.resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(
    fragmentedFlow: fragmentedFlow)
}

@_cdecl("RenderLayerModelObjectScion_startAnimation")
func RenderLayerModelObjectScion_startAnimation(
  _ raw: UnsafeMutableRawPointer, _ timeOffset: Float64, _ animation: UnsafeRawPointer,
  _ keyframes: UnsafeRawPointer
) -> Bool {
  let renderer = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  return renderer.startAnimation(timeOffset, animation, keyframes)
}

@_cdecl("RenderLayerModelObjectScion_animationPaused")
func RenderLayerModelObjectScion_animationPaused(
  _ raw: UnsafeMutableRawPointer, _ timeOffset: Float64, _ name: UnsafeRawPointer
) {
  let renderer = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.animationPaused(timeOffset, StringWrapper(p: name, owner: false))
}

@_cdecl("RenderLayerModelObjectScion_animationFinished")
func RenderLayerModelObjectScion_animationFinished(
  _ raw: UnsafeMutableRawPointer, _ name: UnsafeRawPointer
) {
  let renderer = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.animationFinished(StringWrapper(p: name, owner: false))
}

@_cdecl("RenderLayerModelObjectScion_transformRelatedPropertyDidChange")
func RenderLayerModelObjectScion_transformRelatedPropertyDidChange(_ raw: UnsafeMutableRawPointer) {
  let renderer = Unmanaged<RenderLayerModelObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  renderer.transformRelatedPropertyDidChange()
}

@_cdecl("RenderGridScion_positionCount")
func RenderGridScion_positionCount(_ raw: UnsafeRawPointer, _ isForColumns: Bool) -> UInt64 {
  let grid = Unmanaged<RenderGridWrapper>.fromOpaque(raw).takeUnretainedValue()
  return UInt64(grid.positions(direction: isForColumns ? .ForColumns : .ForRows).count)
}

@_cdecl("RenderGridScion_positions")
func RenderGridScion_positions(
  _ raw: UnsafeRawPointer, _ isForColumns: Bool, _ out: UnsafeMutablePointer<Int32>?
) {
  let grid = Unmanaged<RenderGridWrapper>.fromOpaque(raw).takeUnretainedValue()
  let positions = grid.positions(direction: isForColumns ? .ForColumns : .ForRows)
  for (i, position) in positions.enumerated() {
    out![i] = position.rawValue()
  }
}

@_cdecl("RenderGridScion_trackSizesForComputedStyle")
func RenderGridScion_trackSizesForComputedStyle(
  _ raw: UnsafeRawPointer, _ isForColumns: Bool, _ out: UnsafeMutablePointer<Int32>?
) -> UInt64 {
  let grid = Unmanaged<RenderGridWrapper>.fromOpaque(raw).takeUnretainedValue()
  let tracks = grid.trackSizesForComputedStyle(direction: isForColumns ? .ForColumns : .ForRows)
  for (i, track) in tracks.enumerated() {
    out![i] = track.rawValue()
  }
  return UInt64(tracks.count)
}

@_cdecl("RenderViewScion_chooseInterpolationQuality")
func RenderViewScion_chooseInterpolationQuality(
  _ viewRaw: UnsafeMutableRawPointer, _ context: UnsafeMutableRawPointer,
  _ objectRaw: UnsafeMutableRawPointer, _ image: UnsafeMutableRawPointer,
  _ layer: UnsafeRawPointer, _ width: Int32, _ height: Int32
) -> UInt8 {
  let view = Unmanaged<RenderViewWrapper>.fromOpaque(viewRaw).takeUnretainedValue()
  let object = createRenderObjectWrapperOrNative(objectRaw) as! RenderBoxModelObjectWrapper
  return view.imageQualityController().chooseInterpolationQuality(
    GraphicsContextWrapper(context), object, createImageWrapper(image)!, layer,
    LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: width), height: LayoutUnit.fromRawValue(value: height))
  ).rawValue
}

@_cdecl("RenderImageScion_cachedImage")
func RenderImageScion_cachedImage(
  _ raw: UnsafeRawPointer
) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderImageWrapper>.fromOpaque(raw).takeUnretainedValue()
  return object.cachedImage()?.p
}

@_cdecl("RenderObjectScion_isRenderProgress")
func RenderObjectScion_isRenderProgress(
  _ raw: UnsafeRawPointer
) -> Bool {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  return object.type() == .Progress
}

@_cdecl("RenderTableScion_forceSectionsRecalc")
func RenderTableScion_forceSectionsRecalc(
  _ raw: UnsafeMutableRawPointer
) {
  let object = Unmanaged<RenderTableWrapper>.fromOpaque(raw).takeUnretainedValue()
  object.forceSectionsRecalc()
}

@_cdecl("RenderTableSectionScion_setNeedsCellRecalc")
func RenderTableSectionScion_setNeedsCellRecalc(
  _ raw: UnsafeMutableRawPointer
) {
  let object = Unmanaged<RenderTableSectionWrapper>.fromOpaque(raw).takeUnretainedValue()
  object.setNeedsCellRecalc()
}

@_cdecl("RenderBlockFlowScion_markAllDescendantsWithFloatsForLayout")
func RenderBlockFlowScion_markAllDescendantsWithFloatsForLayout(
  _ raw: UnsafeMutableRawPointer, _ floatToRemoveRaw: UnsafeMutableRawPointer?,
  _ inLayout: Bool
) {
  let object = Unmanaged<RenderBlockFlowWrapper>.fromOpaque(raw).takeUnretainedValue()
  let floatToRemove =
    floatToRemoveRaw != nil
    ? createRenderObjectWrapperOrNative(floatToRemoveRaw!) as! RenderBoxWrapper? : nil
  object.markAllDescendantsWithFloatsForLayout(floatToRemove: floatToRemove, inLayout: inLayout)
}

@_cdecl("RenderBoxModelObjectScion_constrainingRectForStickyPosition")
func RenderBoxModelObjectScion_constrainingRectForStickyPosition(
  _ raw: UnsafeRawPointer
) -> FloatRectRaw {
  let object = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  return toFloatRectRaw(object.constrainingRectForStickyPosition())
}

@_cdecl("RenderBoxModelObjectScion_verticalBorderAndPaddingExtent")
func RenderBoxModelObjectScion_verticalBorderAndPaddingExtent(
  _ raw: UnsafeRawPointer
) -> Int32 {
  let object = Unmanaged<RenderBoxModelObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  return object.verticalBorderAndPaddingExtent().rawValue()
}

@_cdecl("RenderObjectScion_positionForPointInFragment")
func RenderObjectScion_positionForPointInFragment(
  _ raw: UnsafeMutableRawPointer, _ pointRaw: LayoutPointRaw, _ sourceRaw: Bool,
  _ fragmentRaw: UnsafeMutableRawPointer?
) -> VisiblePositionRaw {
  let object = Unmanaged<RenderObjectWrapper>.fromOpaque(raw).takeUnretainedValue()
  var fragment: RenderFragmentContainerWrapper? = nil
  if let fragmentRaw {
    fragment = Unmanaged<RenderFragmentContainerWrapper>.fromOpaque(fragmentRaw)
      .takeUnretainedValue()
  }
  return object.positionForPoint(
    convertLayoutPointRaw(pointRaw), sourceRaw ? .User : .Script, fragment
  ).raw()
}

@_cdecl("RenderGridScion_layoutBlock")
func RenderGridScion_layoutBlock(
  _ raw: UnsafeMutableRawPointer, _ relayoutChildren: Bool
) {
  let object = Unmanaged<RenderGridWrapper>.fromOpaque(raw).takeUnretainedValue()
  object.layoutBlock(relayoutChildren: relayoutChildren)
}

@_cdecl("RenderTextFragmentScion_blockForAccompanyingFirstLetter")
func RenderTextFragmentScion_blockForAccompanyingFirstLetter(
  _ raw: UnsafeMutableRawPointer
) -> UnsafeMutableRawPointer? {
  let object = Unmanaged<RenderTextFragmentWrapper>.fromOpaque(raw).takeUnretainedValue()
  return wkRenderObject(object.blockForAccompanyingFirstLetter())
}

@_cdecl("RenderListItemScion_isInReversedOrderedList")
func RenderListItemScion_isInReversedOrderedList(
  _ raw: UnsafeRawPointer
) -> Bool {
  let object = Unmanaged<RenderListItemWrapper>.fromOpaque(raw).takeUnretainedValue()
  return object.isInReversedOrderedList()
}

@_cdecl("RenderTableCellScion_scrollbarsChanged")
func RenderTableCellScion_scrollbarsChanged(
  _ raw: UnsafeMutableRawPointer, _ horizontalScrollbarChanged: Bool,
  _ verticalScrollbarChanged: Bool
) {
  let object = Unmanaged<RenderTableCellWrapper>.fromOpaque(raw).takeUnretainedValue()
  object.scrollbarsChanged(horizontalScrollbarChanged, verticalScrollbarChanged)
}

@_cdecl("RenderTableColScion_updateFromElement")
func RenderTableColScion_updateFromElement(
  _ raw: UnsafeMutableRawPointer
) {
  let object = Unmanaged<RenderTableColWrapper>.fromOpaque(raw).takeUnretainedValue()
  object.updateFromElement()
}

@_cdecl("RenderFragmentedFlowScion_addFragmentsOverflowFromChild")
func RenderFragmentedFlowScion_addFragmentsOverflowFromChild(
  _ raw: UnsafeMutableRawPointer, _ boxRaw: UnsafeMutableRawPointer,
  _ childRaw: UnsafeMutableRawPointer, _ width: Int32, _ height: Int32
) {
  let object = Unmanaged<RenderFragmentedFlowWrapper>.fromOpaque(raw).takeUnretainedValue()
  object.addFragmentsOverflowFromChild(
    box: createRenderObjectWrapperOrNative(boxRaw) as! RenderBoxWrapper,
    child: createRenderObjectWrapperOrNative(childRaw) as! RenderBoxWrapper,
    delta: LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: width), height: LayoutUnit.fromRawValue(value: height)))
}

@_cdecl("RenderTableColScion_offsetLeft")
func RenderTableColScion_offsetLeft(_ raw: UnsafeRawPointer) -> Int32 {
  let column = Unmanaged<RenderTableColWrapper>.fromOpaque(raw).takeUnretainedValue()
  return column.offsetLeft().rawValue()
}

@_cdecl("RenderTableColScion_offsetTop")
func RenderTableColScion_offsetTop(_ raw: UnsafeRawPointer) -> Int32 {
  let column = Unmanaged<RenderTableColWrapper>.fromOpaque(raw).takeUnretainedValue()
  return column.offsetTop().rawValue()
}

@_cdecl("RenderTableColScion_offsetWidth")
func RenderTableColScion_offsetWidth(_ raw: UnsafeRawPointer) -> Int32 {
  let column = Unmanaged<RenderTableColWrapper>.fromOpaque(raw).takeUnretainedValue()
  return column.offsetWidth().rawValue()
}

@_cdecl("RenderTableColScion_offsetHeight")
func RenderTableColScion_offsetHeight(_ raw: UnsafeRawPointer) -> Int32 {
  let column = Unmanaged<RenderTableColWrapper>.fromOpaque(raw).takeUnretainedValue()
  return column.offsetHeight().rawValue()
}

@_cdecl("RenderWidgetScion_remoteFrame")
func RenderWidgetScion_remoteFrame(_ raw: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
  let widget = Unmanaged<RenderWidgetWrapper>.fromOpaque(raw).takeUnretainedValue()
  return widget.remoteFrame()?.p
}

@_cdecl("RenderListItemScion_updateValue")
func RenderListItemScion_updateValue(_ raw: UnsafeMutableRawPointer) {
  let item = Unmanaged<RenderListItemWrapper>.fromOpaque(raw).takeUnretainedValue()
  item.updateValue()
}

@_cdecl("RenderMultiColumnFlowScion_physicalTranslationFromFlowToFragment")
func RenderMultiColumnFlowScion_physicalTranslationFromFlowToFragment(
  _ raw: UnsafeRawPointer, _ physicalPointRaw: UnsafeMutablePointer<LayoutPointRaw>
) -> UnsafeMutableRawPointer? {
  let flow = Unmanaged<RenderMultiColumnFlowWrapper>.fromOpaque(raw).takeUnretainedValue()
  var physicalPoint = convertLayoutPointRaw(physicalPointRaw.pointee)
  let fragment = flow.physicalTranslationFromFlowToFragment(physicalPoint: &physicalPoint)
  physicalPointRaw.pointee = convertLayoutPoint(physicalPoint)
  return wkRenderObject(fragment)
}
