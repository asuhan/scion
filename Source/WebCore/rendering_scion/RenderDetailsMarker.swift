/*
 * Copyright (C) 2010, 2011 Nokia Corporation and/or its subsidiary(-ies)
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

final class RenderDetailsMarker: RenderBlockFlowWrapper {
  enum Orientation: Int32 {
    case Up
    case Down
    case Left
    case Right
  }

  override func renderName() -> String {
    assert(isNativeImpl())
    return "RenderDetailsMarker"
  }

  init(element: DetailsMarkerControlWrapper, style: RenderStyleWrapper) {
    super.init(type: .DetailsMarker, element: element, style: style)
    assert(isRenderDetailsMarker())
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  func orientation() -> Orientation {
    assert(isNativeImpl())
    switch style().blockFlowDirection() {
    case .TopToBottom:
      if style().isLeftToRightDirection() {
        return isOpen() ? .Down : .Right
      }
      return isOpen() ? .Down : .Left
    case .RightToLeft:
      if style().isLeftToRightDirection() {
        return isOpen() ? .Left : .Down
      }
      return isOpen() ? .Left : .Up
    case .LeftToRight:
      if style().isLeftToRightDirection() {
        return isOpen() ? .Right : .Down
      }
      return isOpen() ? .Right : .Up
    case .BottomToTop:
      if style().isLeftToRightDirection() {
        return isOpen() ? .Up : .Right
      }
      return isOpen() ? .Up : .Left
    }
  }

  func getCanonicalPath() -> PathWrapper {
    assert(isNativeImpl())
    switch orientation() {
    case .Left:
      return createLeftArrowPath()
    case .Right:
      return createRightArrowPath()
    case .Up:
      return createUpArrowPath()
    case .Down:
      return createDownArrowPath()
    }
  }

  func getPath(origin: LayoutPointWrapper) -> PathWrapper {
    assert(isNativeImpl())
    let result = getCanonicalPath()
    result.transform(AffineTransform().scale(contentWidth().double(), contentHeight().double()))
    result.translate(FloatSize(width: origin.x.toFloat(), height: origin.y.toFloat()))
    return result
  }

  override func paint(paintInfo: inout PaintInfoWrapper, paintOffset: LayoutPointWrapper) {
    assert(isNativeImpl())
    if paintInfo.phase != .Foreground || style().usedVisibility() != .Visible {
      super.paint(paintInfo: &paintInfo, paintOffset: paintOffset)
      return
    }
    var boxOrigin = paintOffset + location()
    var overflowRect = visualOverflowRect()
    overflowRect.moveBy(offset: boxOrigin)
    if !(paintInfo.rect.intersects(
      other: LayoutRectWrapper(rect: snappedIntRect(rect: overflowRect))))
    {
      return
    }
    let color = style().visitedDependentColorWithColorFilter(colorProperty: .CSSPropertyColor)
    paintInfo.context().setFillColor(color: color)
    boxOrigin.move(dx: borderLeft() + paddingLeft(), dy: borderTop() + paddingTop())
    paintInfo.context().fillPath(path: getPath(origin: boxOrigin))
  }

  func isOpen() -> Bool {
    assert(isNativeImpl())
    var renderer: RenderObjectWrapper? = parent()
    while renderer != nil {
      if renderer!.node() == nil {
        renderer = renderer!.parent()
        continue
      }
      if let details = renderer!.node()! as? HTMLDetailsElementWrapper {
        return !(details.openAttributeWithoutSynchronization().isNull())
      }
      if renderer!.node()! is HTMLInputElementWrapper {
        return true
      }
      renderer = renderer!.parent()
    }
    return false
  }

}

private func createPath(path: [FloatPoint]) -> PathWrapper {
  let result = PathWrapper()
  result.moveTo(point: FloatPoint(x: path[Int(0)].x, y: path[Int(0)].y))
  var i: Int32 = 1
  while i < 4 {
    result.addLineTo(point: FloatPoint(x: path[Int(i)].x, y: path[Int(i)].y))
    i += 1
  }
  return result
}

private func createDownArrowPath() -> PathWrapper {
  let points = [
    FloatPoint(x: 0.0, y: 0.07), FloatPoint(x: 0.5, y: 0.93), FloatPoint(x: 1.0, y: 0.07),
    FloatPoint(x: 0.0, y: 0.07),
  ]
  return createPath(path: points)
}

private func createUpArrowPath() -> PathWrapper {
  let points = [
    FloatPoint(x: 0.0, y: 0.93), FloatPoint(x: 0.5, y: 0.07), FloatPoint(x: 1.0, y: 0.93),
    FloatPoint(x: 0.0, y: 0.93),
  ]
  return createPath(path: points)
}

private func createLeftArrowPath() -> PathWrapper {
  let points = [
    FloatPoint(x: 1.0, y: 0.0), FloatPoint(x: 0.14, y: 0.5), FloatPoint(x: 1.0, y: 1.0),
    FloatPoint(x: 1.0, y: 0.0),
  ]
  return createPath(path: points)
}

private func createRightArrowPath() -> PathWrapper {
  let points = [
    FloatPoint(x: 0.0, y: 0.0), FloatPoint(x: 0.86, y: 0.5), FloatPoint(x: 0.0, y: 1.0),
    FloatPoint(x: 0.0, y: 0.0),
  ]
  return createPath(path: points)
}
