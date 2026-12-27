/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 * Copyright (C) 2013 Apple Inc. All rights reserved.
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

class RenderLineBreakWrapper: RenderBoxModelObjectWrapper {
  override func renderName() -> String {
    assert(isNativeImpl())
    return isWBR() ? "RenderWordBreak" : "RenderBR"
  }

  init(_ element: HTMLElementWrapper, _ style: RenderStyleWrapper) {
    super.init(
      .LineBreak, element, style, RenderObjectWrapper.TypeFlag(),
      element is HTMLWBRElementWrapper
        ? RenderObjectWrapper.TypeSpecificFlags(RenderObjectWrapper.LineBreakFlag.IsWBR)
        : RenderObjectWrapper.TypeSpecificFlags())
    assert(isRenderLineBreak())
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  func linesBoundingBox() -> IntRect {
    assert(isNativeImpl())
    let run = InlineIterator.boxFor(self)
    if !run.bool() {
      return IntRect()
    }

    return enclosingIntRect(rect: run.get().visualRectIgnoringBlockDirection())
  }

  override final func absoluteQuads(_ quads: inout [FloatQuad], _ wasFixed: inout Bool?) {
    assert(isNativeImpl())
    let box = InlineIterator.boxFor(self)
    if !box.bool() {
      return
    }

    let rect = box.get().visualRectIgnoringBlockDirection()
    quads.append(
      localToAbsoluteQuad(
        FloatQuad(inRect: FloatRectWrapper(location: rect.location(), size: rect.size())),
        .UseTransforms, &wasFixed))
  }

  func isBR() -> Bool {
    assert(isNativeImpl())
    return !hasWBRLineBreakFlag()
  }

  func isWBR() -> Bool {
    assert(isNativeImpl())
    return hasWBRLineBreakFlag()
  }

  override final func canHaveChildren() -> Bool {
    assert(isNativeImpl())
    return false
  }

  override final func paint(paintInfo: inout PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    assert(isNativeImpl())
  }

  override final func positionForPoint(
    _ point: LayoutPointWrapper, _ source: HitTestSource,
    _ fragment: RenderFragmentContainerWrapper?
  ) -> VisiblePosition {
    assert(isNativeImpl())
    return createVisiblePosition(0, .Downstream)
  }

  override final func caretMinOffset() -> Int32 {
    assert(isNativeImpl())
    return 0
  }

  override final func caretMaxOffset() -> Int32 {
    assert(isNativeImpl())
    return 1
  }

  override final func canBeSelectionLeaf() -> Bool {
    assert(isNativeImpl())
    return true
  }

  override func lineHeight(
    firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode = .PositionOnContainingLine
  )
    -> LayoutUnit
  {
    assert(isNativeImpl())
    if firstLine {
      let firstLineStyle = elementFirstLineStyle()
      if CPtrToInt(firstLineStyle.p) != CPtrToInt(style().p) {
        return LayoutUnit.fromFloatCeil(value: firstLineStyle.computedLineHeight())
      }
    }

    if cachedLineHeight == nil {
      cachedLineHeight = LayoutUnit.fromFloatCeil(value: style().computedLineHeight())
    }
    return cachedLineHeight!
  }

  override final func baselinePosition(
    baselineType: FontBaseline, firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode = .PositionOnContainingLine
  ) -> LayoutUnit {
    assert(!isNativeImpl())
    return LayoutUnit.fromRawValue(
      value: wk_interop.RenderBoxModelObject_baselinePosition(
        id(), baselineType.rawValue, firstLine, direction.rawValue, linePositionMode.rawValue))
  }

  override func marginTop() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override func marginRight() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override func marginBottom() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override func marginLeft() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override final func marginBefore(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override final func marginAfter(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override final func marginStart(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override final func marginEnd(otherStyle: RenderStyleWrapper? = nil) -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: 0)
  }

  override final func offsetWidth() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: linesBoundingBox().width())
  }

  override final func offsetHeight() -> LayoutUnit {
    assert(isNativeImpl())
    return LayoutUnit(value: linesBoundingBox().height())
  }

  override final func borderBoundingBox() -> LayoutRectWrapper {
    assert(isNativeImpl())
    return LayoutRectWrapper(
      location: LayoutPointWrapper(), size: LayoutSizeWrapper(size: linesBoundingBox().size))
  }

  override func frameRectForStickyPositioning() -> LayoutRectWrapper { fatalError("Not reached") }

  override func localRectsForRepaint(_ repaintOutlineBounds: RepaintOutlineBounds) -> RepaintRects {
    assert(isNativeImpl())
    return RepaintRects()
  }

  override func updateFromStyle() {
    assert(isNativeImpl())
    cachedLineHeight = nil
    assert(isInline())
  }

  override func requiresLayer() -> Bool {
    assert(isNativeImpl())
    return false
  }

  // TODO(asuhan): remove
  func setWk(_ wk: UnsafeMutableRawPointer) { self.wk = wk }

  override func getWk() -> UnsafeMutableRawPointer { return wk! }

  private var cachedLineHeight: LayoutUnit? = nil

  private var wk: UnsafeMutableRawPointer? = nil
}
