/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 * Copyright (C) 2003-2024 Apple Inc. All rights reserved.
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

struct StyleRareNonInheritedData {
  // The fields RenderStyle copies from C++ so far, in the C++ order.
  var maxLines: UInt64 = 0
  var overflowContinue: OverflowContinue = .Auto
  var shapeImageThreshold: Float32 = 0.0
  var perspective: Float32 = -1.0
  var marginTrim: MarginTrimType = []
  var contain: Containment = []
  var scrollSnapStop: ScrollSnapStop = .Normal
  var scrollbarWidth: ScrollbarWidth = .Auto
  var zoom: Float32 = 1.0
  var blockStepInsert: BlockStepInsert = .Margin
  var overscrollBehaviorX: OverscrollBehavior = .Auto
  var overscrollBehaviorY: OverscrollBehavior = .Auto
  var pageSizeType: PageSizeType = .Auto
  var transformStyle3D: TransformStyle3D = .Flat
  var backfaceVisibility: BackfaceVisibility = .Visible
  var useSmoothScrolling = false
  var textDecorationStyle: TextDecorationStyle = .Solid
  var textGroupAlign: TextGroupAlign = .None
  var contentVisibility: ContentVisibility = .Visible
  var effectiveBlendMode: BlendMode = .Normal
  var isolation: Isolation = .Auto
  var breakBefore: BreakBetween = .Auto
  var breakAfter: BreakBetween = .Auto
  var breakInside: BreakInside = .Auto
  var inputSecurity: InputSecurity = .Auto
  var containIntrinsicWidthType: ContainIntrinsicSizeType = .None
  var containIntrinsicHeightType: ContainIntrinsicSizeType = .None
  var containerType: ContainerType = .Normal
  var textBoxTrim: TextBoxTrim = .None
  var overflowAnchor: OverflowAnchor = .Auto
  var hasClip = false
  var fieldSizing: FieldSizing = .Fixed
}
