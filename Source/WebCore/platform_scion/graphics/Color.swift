/*
 * Copyright (C) 2003-2024 Apple Inc. All rights reserved.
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

// The component order and color spaces of C++ Color's out of line colors.
enum ColorSpace: UInt8 {
  case A98RGB
  case DisplayP3
  case ExtendedA98RGB
  case ExtendedDisplayP3
  case ExtendedLinearSRGB
  case ExtendedProPhotoRGB
  case ExtendedRec2020
  case ExtendedSRGB
  case HSL
  case HWB
  case LCH
  case Lab
  case LinearSRGB
  case OKLCH
  case OKLab
  case ProPhotoRGB
  case Rec2020
  case SRGB
  case XYZ_D50
  case XYZ_D65
}

struct ColorWrapper: Equatable {
  struct Flags: OptionSet {
    let rawValue: UInt8

    static let Semantic = Flags(rawValue: 1 << 0)
    static let UseColorFunctionSerialization = Flags(rawValue: 1 << 1)
  }

  init() {
    srgba = SRGBA(red: 0, green: 0, blue: 0, alpha: 0)
    outOfLine = nil
    flags = []
    valid = false
  }

  init(_ color: SRGBA<UInt8>, _ flags: Flags = []) {
    srgba = color
    outOfLine = nil
    self.flags = flags
    valid = true
  }

  init(raw: ColorRaw) {
    srgba = SRGBA(red: raw.red, green: raw.green, blue: raw.blue, alpha: raw.alpha)
    outOfLine =
      raw.is_out_of_line
      ? OutOfLineComponents(
        c1: raw.c1, c2: raw.c2, c3: raw.c3, alpha: raw.c4,
        colorSpace: ColorSpace(rawValue: raw.color_space)!) : nil
    var flags: Flags = []
    if raw.is_semantic { flags.insert(.Semantic) }
    if raw.uses_color_function_serialization { flags.insert(.UseColorFunctionSerialization) }
    self.flags = flags
    valid = raw.is_valid
  }

  func raw() -> ColorRaw {
    return ColorRaw(
      red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha,
      c1: outOfLine?.c1 ?? 0, c2: outOfLine?.c2 ?? 0, c3: outOfLine?.c3 ?? 0,
      c4: outOfLine?.alpha ?? 0, color_space: outOfLine?.colorSpace.rawValue ?? 0,
      is_out_of_line: outOfLine != nil, is_valid: valid, is_semantic: isSemantic(),
      uses_color_function_serialization: usesColorFunctionSerialization())
  }

  func isValid() -> Bool { return valid }

  func isSemantic() -> Bool { return flags.contains(.Semantic) }

  func usesColorFunctionSerialization() -> Bool {
    return flags.contains(.UseColorFunctionSerialization)
  }

  func isOpaque() -> Bool {
    return outOfLine != nil ? outOfLine!.resolvedAlpha() == 1 : srgba.alpha == 255
  }

  func isVisible() -> Bool {
    return outOfLine != nil ? outOfLine!.resolvedAlpha() > 0 : srgba.alpha > 0
  }

  func alphaAsFloat() -> Float32 {
    return outOfLine?.resolvedAlpha() ?? convertByteAlphaToFloat(srgba.alpha)
  }

  // toColorTypeLossy<SRGBA<uint8_t>>() upstream.
  func toSRGBALossy() -> SRGBA<UInt8> {
    return outOfLine == nil ? srgba : ColorWrapper(raw: wk_interop.Color_toSRGBALossy(raw())).srgba
  }

  func luminance() -> Float64 { return wk_interop.Color_luminance(raw()) }

  func lightened() -> ColorWrapper { return ColorWrapper(raw: wk_interop.Color_lightened(raw())) }

  func darkened() -> ColorWrapper { return ColorWrapper(raw: wk_interop.Color_darkened(raw())) }

  func invertedColorWithAlpha(alpha: Float32) -> ColorWrapper {
    return ColorWrapper(raw: wk_interop.Color_invertedColorWithAlpha(raw(), alpha))
  }

  func colorWithAlphaMultipliedBy(amount: Float32) -> ColorWrapper {
    return ColorWrapper(raw: wk_interop.Color_colorWithAlphaMultipliedBy(raw(), amount))
  }

  func colorWithAlpha(_ alpha: Float32) -> ColorWrapper {
    return ColorWrapper(raw: wk_interop.Color_colorWithAlpha(raw(), alpha))
  }

  // SRGBA<uint8_t>::colorWithAlphaByte() upstream: only for inline colors.
  func colorWithAlphaByte(_ overrideAlpha: UInt8) -> ColorWrapper {
    assert(outOfLine == nil)
    return ColorWrapper(
      SRGBA(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: overrideAlpha))
  }

  func opaqueColor() -> ColorWrapper { return colorWithAlpha(1) }

  static var transparentBlack = ColorWrapper(SRGBA(red: 0, green: 0, blue: 0, alpha: 0))

  static var black = ColorWrapper(SRGBA(red: 0, green: 0, blue: 0))

  static var white = ColorWrapper(SRGBA(red: 255, green: 255, blue: 255))

  static var lightGray = ColorWrapper(SRGBA(red: 192, green: 192, blue: 192))

  // Out of line and inline colors are always unequal, as in C++.
  fileprivate struct OutOfLineComponents: Equatable {
    func resolvedAlpha() -> Float32 { return alpha.isNaN ? 0 : alpha }

    let c1: Float32
    let c2: Float32
    let c3: Float32
    let alpha: Float32
    let colorSpace: ColorSpace
  }

  // An inline color; transparent black when the color is out of line or invalid.
  fileprivate let srgba: SRGBA<UInt8>
  fileprivate let outOfLine: OutOfLineComponents?
  fileprivate let flags: Flags
  private let valid: Bool
}

func equalIgnoringSemanticColor(a: ColorWrapper, b: ColorWrapper) -> Bool {
  return a.srgba == b.srgba && a.outOfLine == b.outOfLine && a.isValid() == b.isValid()
    && a.usesColorFunctionSerialization() == b.usesColorFunctionSerialization()
}
