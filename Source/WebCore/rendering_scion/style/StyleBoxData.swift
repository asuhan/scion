/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 * Copyright (C) 2003, 2005, 2006, 2007, 2008 Apple Inc. All rights reserved.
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

struct StyleBoxData {
  // The fields RenderStyle copies from C++, in the C++ order.
  var width = Length()
  var height = Length()
  var minWidth = Length(type: .Auto)
  var maxWidth = Length(type: .Undefined)
  var minHeight = Length(type: .Auto)
  var maxHeight = Length(type: .Undefined)
  var verticalAlignLength = Length()
  var specifiedZIndex: Int32 = 0
  var usedZIndex: Int32 = 0
  var hasAutoSpecifiedZIndex = true
  var hasAutoUsedZIndex = true
  var boxSizing: BoxSizing = .ContentBox
  var boxDecorationBreak: BoxDecorationBreak = .Slice
  var verticalAlign: VerticalAlign = .Baseline
}
