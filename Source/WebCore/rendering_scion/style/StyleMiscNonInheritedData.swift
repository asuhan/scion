/*
 * Copyright (C) 2023 Apple Inc. All rights reserved.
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

struct StyleMiscNonInheritedData {
  // The fields RenderStyle copies from C++ so far, in the C++ order.
  var opacity: Float32 = 1.0

  // RenderStyle copies each of these from C++ on its own, on first read.
  var deprecatedFlexibleBox = StyleDeprecatedFlexibleBoxData()
  var flexibleBox = StyleFlexibleBoxData()
  var multiCol = StyleMultiColData()
  var transform = StyleTransformData()
  var visitedLinkColor = StyleVisitedLinkColorData()

  var aspectRatioWidth: Float64 = 1.0
  var aspectRatioHeight: Float64 = 1.0
  var objectPosition = LengthPoint(
    x: Length(value: Float32(50), type: .Percent), y: Length(value: Float32(50), type: .Percent))
  var order: Int32 = 0
  var hasAttrContent = false
  var hasDisplayAffectedByAnimations = false
  var hasExplicitlySetColorScheme = false
  var hasExplicitlySetDirection = false
  var hasExplicitlySetWritingMode = false
  var tableLayout: TableLayoutType = .Auto
  var aspectRatioType: AspectRatioType = .Auto
  var appearance: StyleAppearance = .None
  var usedAppearance: StyleAppearance = .None
  var textOverflow: TextOverflow = .Clip
  var userDrag: UserDrag = .Auto
  var objectFit: ObjectFit = .Fill
  var resize: Resize = .None
}
