/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 * Copyright (C) 2003, 2005, 2006, 2007, 2008 Apple Inc. All rights reserved.
 * Copyright (C) 2006 Graham Dennis (graham.dennis@gmail.com)
 * Copyright (C) 2019 Apple Inc. All rights reserved.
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

struct BorderDataRadii: Equatable {
  var topLeft = LengthSize(width: Length(type: .Fixed), height: Length(type: .Fixed))
  var topRight = LengthSize(width: Length(type: .Fixed), height: Length(type: .Fixed))
  var bottomLeft = LengthSize(width: Length(type: .Fixed), height: Length(type: .Fixed))
  var bottomRight = LengthSize(width: Length(type: .Fixed), height: Length(type: .Fixed))
}

extension BorderDataRadii {
  init(raw: BorderDataRadiiRaw) {
    self.init(
      topLeft: LengthSize(raw: raw.topLeft), topRight: LengthSize(raw: raw.topRight),
      bottomLeft: LengthSize(raw: raw.bottomLeft), bottomRight: LengthSize(raw: raw.bottomRight))
  }

  // The calculation values are not reffed: these radii must outlive the result.
  func raw() -> BorderDataRadiiRaw {
    return BorderDataRadiiRaw(
      topLeft: topLeft.raw(), topRight: topRight.raw(), bottomLeft: bottomLeft.raw(),
      bottomRight: bottomRight.raw())
  }
}

struct BorderData: Equatable {
  typealias Radii = BorderDataRadii

  func hasBorderRadius() -> Bool {
    return !radii.topLeft.isEmpty()
      || !radii.topRight.isEmpty()
      || !radii.bottomLeft.isEmpty()
      || !radii.bottomRight.isEmpty()
  }

  func topLeftRadius() -> LengthSize { return radii.topLeft }

  func topRightRadius() -> LengthSize { return radii.topRight }

  func bottomLeftRadius() -> LengthSize { return radii.bottomLeft }

  func bottomRightRadius() -> LengthSize { return radii.bottomRight }

  // The image is still read from C++.
  var left = BorderValue()
  var right = BorderValue()
  var top = BorderValue()
  var bottom = BorderValue()
  var radii = Radii()
}
