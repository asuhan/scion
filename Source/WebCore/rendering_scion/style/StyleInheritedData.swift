/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 * Copyright (C) 2003-2017 Apple Inc. All rights reserved.
 * Copyright (C) 2006 Graham Dennis (graham.dennis@gmail.com)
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

class StyleInheritedData {
  func copy() -> StyleInheritedData {
    let c = StyleInheritedData()
    c.fontCascade = fontCascade  // TODO(asuhan): should this be deep copied?
    c.horizontalBorderSpacing = horizontalBorderSpacing
    c.verticalBorderSpacing = verticalBorderSpacing
    c.lineHeight = lineHeight
    c.color = color
    c.visitedLinkColor = visitedLinkColor
    return c
  }

  var fontCascade: FontCascadeWrapper = FontCascadeWrapper()

  // Fields RenderStyle copies from C++, in the C++ order.
  var horizontalBorderSpacing: Float32 = 0.0
  var verticalBorderSpacing: Float32 = 0.0
  var lineHeight = Length(type: .Normal)
  var color = ColorWrapper.black
  var visitedLinkColor = ColorWrapper.black
}
