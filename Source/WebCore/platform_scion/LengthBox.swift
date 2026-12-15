/*
    Copyright (C) 1999 Lars Knoll (knoll@kde.org)
    Copyright (C) 2006, 2008, 2015, 2016 Apple Inc. All rights reserved.
    Copyright (c) 2012, Google Inc. All rights reserved.

    This library is free software; you can redistribute it and/or
    modify it under the terms of the GNU Library General Public
    License as published by the Free Software Foundation; either
    version 2 of the License, or (at your option) any later version.

    This library is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
    Library General Public License for more details.

    You should have received a copy of the GNU Library General Public License
    along with this library; see the file COPYING.LIB.  If not, write to
    the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
    Boston, MA 02110-1301, USA.
*/

import wk_interop

class LengthBox: Equatable {
  init(top: Int32, right: Int32, bottom: Int32, left: Int32) {
    base = RectEdges(
      top: Length(value: top, type: .Fixed),
      right: Length(value: right, type: .Fixed),
      bottom: Length(value: bottom, type: .Fixed),
      left: Length(value: left, type: .Fixed))
  }

  init(top: Length, right: Length, bottom: Length, left: Length) {
    base = RectEdges(top: top, right: right, bottom: bottom, left: left)
  }

  convenience init(raw: LengthBoxRaw) {
    self.init(
      top: Length(raw: raw.top), right: Length(raw: raw.right), bottom: Length(raw: raw.bottom),
      left: Length(raw: raw.left))
  }

  func top() -> Length { return base.top }
  func right() -> Length { return base.right }
  func bottom() -> Length { return base.bottom }
  func left() -> Length { return base.left }

  // RectEdges.at(side:) is generic, and generic RectEdges methods segfault (null type metadata),
  // as LayoutBoxExtent's concrete overloads note.
  private func at(_ side: BoxSide) -> Length {
    switch side {
    case .Top:
      return top()
    case .Right:
      return right()
    case .Bottom:
      return bottom()
    case .Left:
      return left()
    }
  }

  // RectEdges' logical sides, which C++ LengthBox inherits.
  func before(_ writingMode: WritingMode) -> Length {
    return at(mapLogicalSideToPhysicalSide(writingMode, .BlockStart))
  }

  func after(_ writingMode: WritingMode) -> Length {
    return at(mapLogicalSideToPhysicalSide(writingMode, .BlockEnd))
  }

  func start(_ writingMode: WritingMode, _ direction: TextDirection = .LTR) -> Length {
    return at(
      mapLogicalSideToPhysicalSide(
        makeTextFlow(writingMode: writingMode, direction: direction), .InlineStart))
  }

  func end(_ writingMode: WritingMode, _ direction: TextDirection = .LTR) -> Length {
    return at(
      mapLogicalSideToPhysicalSide(
        makeTextFlow(writingMode: writingMode, direction: direction), .InlineEnd))
  }

  static func == (lhs: LengthBox, rhs: LengthBox) -> Bool {
    return lhs.top() == rhs.top() && lhs.right() == rhs.right() && lhs.bottom() == rhs.bottom()
      && lhs.left() == rhs.left()
  }

  func isZero() -> Bool {
    return top().isZero() && right().isZero() && bottom().isZero() && left().isZero()
  }

  private let base: RectEdges<Length>
}

typealias IntBoxExtent = RectEdges<Int32>

typealias IntOutsets = IntBoxExtent
typealias LayoutOptionalOutsets = RectEdges<LayoutUnit?>

func toLayoutBoxExtent(extent: IntBoxExtent) -> LayoutBoxExtent {
  return LayoutBoxExtent(
    top: LayoutUnit(value: extent.top), right: LayoutUnit(value: extent.right),
    bottom: LayoutUnit(value: extent.bottom), left: LayoutUnit(value: extent.left))
}
