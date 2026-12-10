/*
    Copyright (C) 1999 Lars Knoll (knoll@kde.org)
    Copyright (C) 2006-2024 Apple Inc. All rights reserved.
    Copyright (C) 2011 Rik Cabanier (cabanier@adobe.com)
    Copyright (C) 2011 Adobe Systems Incorporated. All rights reserved.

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

enum LengthType: UInt8 {
  case Auto
  case Normal
  case Relative
  case Percent
  case Fixed
  case Intrinsic
  case MinIntrinsic
  case MinContent
  case MaxContent
  case FillAvailable
  case FitContent
  case Calculated
  case Content
  case Undefined
}

struct Length {
  init(calculationValue: CalculationValue) {
    self.m_calculationValue = calculationValue
    self.m_type = .Calculated
  }

  init(raw: LengthRaw) {
    self.m_intValue = raw.int_value
    self.m_floatValue = raw.float_value
    if let calculationValue = raw.calculation_value {
      self.m_calculationValue = CalculationValue(p: calculationValue)
    }
    self.m_type = LengthType(rawValue: raw.type)!
    self.m_hasQuirk = raw.has_quirk
    self.m_isFloat = raw.is_float
    self.m_isEmptyValue = raw.is_empty_value
  }

  // A copy of the C++ Length at |p|.
  init(p: UnsafeRawPointer) {
    self.init(raw: wk_interop.Length_raw(p))
  }

  // A copy of the heap C++ Length at |p|, which it then destroys.
  init(adopting p: UnsafeRawPointer) {
    self.init(p: p)
    wk_interop.Length_destroy(p)
  }

  // Lends C++ a heap copy of this Length for the call: the C++ setters take a const Length&.
  func withCxxLength<Result>(_ body: (UnsafeRawPointer) -> Result) -> Result {
    let p = wk_interop.Length_new_from_raw(raw())!
    defer { wk_interop.Length_destroy(p) }
    return body(p)
  }

  func raw() -> LengthRaw {
    return LengthRaw(
      int_value: m_intValue, float_value: m_floatValue, calculation_value: m_calculationValue?.p,
      type: m_type.rawValue, has_quirk: m_hasQuirk, is_float: m_isFloat,
      is_empty_value: m_isEmptyValue)
  }

  func calculationValue() -> CalculationValue {
    assert(m_type == .Calculated)
    return m_calculationValue!
  }

  // C++ keeps these in a union, and a handle into its CalculationValueMap rather than the value.
  private var m_intValue: Int32 = 0
  private var m_floatValue: Float32 = 0
  private var m_calculationValue: CalculationValue?
  private var m_type: LengthType
  private var m_hasQuirk: Bool = false
  private var m_isFloat: Bool = false
  private var m_isEmptyValue: Bool = false
}

class LengthWrapper: Equatable {
  init(type: LengthType = .Auto) {
    self.p = wk_interop.Length_empty_new(type.rawValue)
    self.owner = true
  }

  init(value: Int32, type: LengthType, hasQuirk: Bool = false) {
    self.p = wk_interop.Length_new_int32(value, type.rawValue, hasQuirk)
    self.owner = true
  }

  init(value: LayoutUnit, type: LengthType, hasQuirk: Bool = false) {
    self.p = wk_interop.Length_new(value.rawValue(), type.rawValue, hasQuirk)
    self.owner = true
  }

  init(value: Float32, type: LengthType, hasQuirk: Bool = false) {
    self.p = wk_interop.Length_new_float32(value, type.rawValue, hasQuirk)
    self.owner = true
  }

  init(value: Float64, type: LengthType, hasQuirk: Bool = false) {
    self.p = wk_interop.Length_new_float64(value, type.rawValue, hasQuirk)
    self.owner = true
  }

  init(p: UnsafeRawPointer, owner: Bool = false) {
    self.p = p
    self.owner = owner
  }

  // Upstream stores Length by value; use this wherever a wrapper has to outlive the C++ Length it
  // was handed, e.g. when putting one in a map.
  // The native Length's ways to C++, while callers move over to it.
  func withCxxLength<Result>(_ body: (UnsafeRawPointer) -> Result) -> Result {
    return body(p)
  }

  func raw() -> LengthRaw {
    return wk_interop.Length_raw(p)
  }

  init(copyOf other: LengthWrapper) {
    self.p = wk_interop.Length_copy(other.p)
    self.owner = true
  }

  deinit { if self.owner { wk_interop.Length_destroy(p) } }

  func setValue(type: LengthType, value: Int32) {
    wk_interop.Length_setValue_i32(p, type.rawValue, value)
  }

  func setValue(type: LengthType, value: Float32) {
    wk_interop.Length_setValue_f32(p, type.rawValue, value)
  }

  func setValue(type: LengthType, value: LayoutUnit) {
    wk_interop.Length_setValue(p, type.rawValue, value.rawValue())
  }

  @discardableResult
  static func *= (this: LengthWrapper, value: Float32) -> LengthWrapper {
    wk_interop.Length_imul(this.p, value)
    return this
  }

  func value() -> Float32 {
    return wk_interop.Length_value(p)
  }

  func intValue() -> Int32 { return wk_interop.Length_intValue(p) }

  func percent() -> Float32 {
    return wk_interop.Length_percent(p)
  }

  func type() -> LengthType {
    return LengthType(rawValue: wk_interop.Length_type(p))!
  }

  func isAuto() -> Bool {
    return type() == .Auto
  }

  func isCalculated() -> Bool {
    return type() == .Calculated
  }

  func isFixed() -> Bool {
    return wk_interop.Length_isFixed(p)
  }

  func isMaxContent() -> Bool {
    return type() == .MaxContent
  }

  func isMinContent() -> Bool {
    return type() == .MinContent
  }

  func isNormal() -> Bool { return type() == .Normal }

  func isPercent() -> Bool {
    return type() == .Percent
  }

  func isRelative() -> Bool {
    return type() == .Relative
  }

  func isUndefined() -> Bool {
    return type() == .Undefined
  }

  func isFillAvailable() -> Bool {
    return type() == .FillAvailable
  }

  func isFitContent() -> Bool {
    return type() == .FitContent
  }

  func isMinIntrinsic() -> Bool {
    return type() == .MinIntrinsic
  }

  func isContent() -> Bool {
    return type() == .Content
  }

  func hasQuirk() -> Bool { return wk_interop.Length_hasQuirk(p) }

  // FIXME calc: https://bugs.webkit.org/show_bug.cgi?id=80357. A calculated Length
  // always contains a percentage, and without a maxValue passed to these functions
  // it's impossible to determine the sign or zero-ness. The following three functions
  // act as if all calculated values are positive.
  func isZero() -> Bool { return wk_interop.Length_isZero(p) }

  func isPositive() -> Bool { return wk_interop.Length_isPositive(p) }

  func isNegative() -> Bool { return wk_interop.Length_isNegative(p) }

  func isPercentOrCalculated() -> Bool {
    return isPercent() || isCalculated()
  }

  func isIntrinsic() -> Bool { return wk_interop.Length_isIntrinsic(p) }

  func isIntrinsicOrAuto() -> Bool { return wk_interop.Length_isIntrinsicOrAuto(p) }

  func isSpecified() -> Bool {
    return isFixed() || isPercentOrCalculated()
  }

  func isSpecifiedOrIntrinsic() -> Bool {
    return isSpecified() || isIntrinsic()
  }

  func nonNanCalculatedValue(maxValue: Float32) -> Float32 {
    return wk_interop.Length_nonNanCalculatedValue(p, maxValue)
  }

  func isLegacyIntrinsic() -> Bool { return wk_interop.Length_isLegacyIntrinsic(p) }

  static func == (a: LengthWrapper, b: LengthWrapper) -> Bool {
    return wk_interop.Length_eq(a.p, b.p)
  }

  var p: UnsafeRawPointer
  private let owner: Bool
}

extension Length {
  func isEmptyValue() -> Bool {
    return m_isEmptyValue
  }

  static func createEmptyValue() -> Length {
    var result = Length(type: .Undefined)
    result.m_isEmptyValue = true
    return result
  }

  init(type: LengthType = .Auto) {
    self.m_type = type
    assert(type != .Calculated)
  }

  init(value: Int32, type: LengthType, hasQuirk: Bool = false) {
    self.m_intValue = value
    self.m_type = type
    self.m_hasQuirk = hasQuirk
    assert(type != .Calculated)
  }

  init(value: LayoutUnit, type: LengthType, hasQuirk: Bool = false) {
    self.m_floatValue = value.toFloat()
    self.m_type = type
    self.m_hasQuirk = hasQuirk
    self.m_isFloat = true
    assert(type != .Calculated)
  }

  init(value: Float32, type: LengthType, hasQuirk: Bool = false) {
    self.m_floatValue = value
    self.m_type = type
    self.m_hasQuirk = hasQuirk
    self.m_isFloat = true
    assert(type != .Calculated)
  }

  init(value: Float64, type: LengthType, hasQuirk: Bool = false) {
    self.m_floatValue = Float32(value)
    self.m_type = type
    self.m_hasQuirk = hasQuirk
    self.m_isFloat = true
    assert(type != .Calculated)
  }

  func value() -> Float32 {
    assert(!isUndefined())
    assert(!isEmptyValue())
    assert(!isCalculated())
    return m_isFloat ? m_floatValue : Float32(m_intValue)
  }

  func intValue() -> Int32 {
    assert(!isUndefined())
    assert(!isCalculated())
    // FIXME: Makes no sense to return 0 here but not in the value() function above.
    if isCalculated() {
      return 0
    }
    return m_isFloat ? Int32(m_floatValue) : m_intValue
  }

  func percent() -> Float32 {
    assert(isPercent())
    return value()
  }

  func type() -> LengthType {
    return m_type
  }

  func hasQuirk() -> Bool {
    return m_hasQuirk
  }

  func isFloat() -> Bool {
    return m_isFloat
  }

  mutating func setHasQuirk(hasQuirk: Bool) {
    m_hasQuirk = hasQuirk
  }

  mutating func setValue(type: LengthType, value: Int32) {
    assert(!isCalculated())
    assert(type != .Calculated)
    m_type = type
    m_intValue = value
    m_isFloat = false
  }

  mutating func setValue(type: LengthType, value: Float32) {
    assert(!isCalculated())
    assert(type != .Calculated)
    m_type = type
    m_floatValue = value
    m_isFloat = true
  }

  mutating func setValue(type: LengthType, value: LayoutUnit) {
    assert(!isCalculated())
    assert(type != .Calculated)
    m_type = type
    m_floatValue = value.toFloat()
    m_isFloat = true
  }

  func isNormal() -> Bool {
    return type() == .Normal
  }

  func isAuto() -> Bool {
    return type() == .Auto
  }

  func isFixed() -> Bool {
    return type() == .Fixed
  }

  func isMaxContent() -> Bool {
    return type() == .MaxContent
  }

  func isMinContent() -> Bool {
    return type() == .MinContent
  }

  func isNegative() -> Bool {
    assert(!isEmptyValue())
    if isUndefined() || isCalculated() {
      return false
    }
    return m_isFloat ? (m_floatValue < 0) : (m_intValue < 0)
  }

  func isPercent() -> Bool {
    return type() == .Percent
  }

  func isRelative() -> Bool {
    return type() == .Relative
  }

  func isUndefined() -> Bool {
    return type() == .Undefined
  }

  func isPercentOrCalculated() -> Bool {
    return isPercent() || isCalculated()
  }

  func isPositive() -> Bool {
    assert(!isEmptyValue())
    if isUndefined() {
      return false
    }
    if isCalculated() {
      return true
    }
    return m_isFloat ? (m_floatValue > 0) : (m_intValue > 0)
  }

  func isZero() -> Bool {
    assert(!isUndefined())
    assert(!isEmptyValue())
    if isCalculated() || isAuto() {
      return false
    }
    return m_isFloat ? !(m_floatValue != 0) : !(m_intValue != 0)
  }

  func isCalculated() -> Bool {
    return type() == .Calculated
  }

  func isLegacyIntrinsic() -> Bool {
    return type() == .Intrinsic || type() == .MinIntrinsic
  }

  func isIntrinsic() -> Bool {
    // FIXME: This is misleadingly named. One would expect this function does "return type() == LengthType::Intrinsic;".
    return type() == .MinContent || type() == .MaxContent || type() == .FillAvailable
      || type() == .FitContent
  }

  func isIntrinsicOrAuto() -> Bool {
    return isAuto() || isIntrinsic() || isLegacyIntrinsic()
  }

  func isSpecified() -> Bool {
    return isFixed() || isPercentOrCalculated()
  }

  func isSpecifiedOrIntrinsic() -> Bool {
    return isSpecified() || isIntrinsic()
  }

  func isFillAvailable() -> Bool {
    return type() == .FillAvailable
  }

  func isFitContent() -> Bool {
    return type() == .FitContent
  }

  func isMinIntrinsic() -> Bool {
    return type() == .MinIntrinsic
  }

  func isContent() -> Bool {
    return type() == .Content
  }

  func nonNanCalculatedValue(maxValue: Float32) -> Float32 {
    assert(isCalculated())
    let result: Float32 = Float32(
      calculationValue().evaluate(percentResolutionLength: Float64(maxValue)))
    if result.isNaN {
      return 0
    }
    return result
  }

  func isCalculatedEqual(other: Length) -> Bool {
    return calculationValue() == other.calculationValue()
  }

}

extension Length: Equatable {
  static func == (a: Length, b: Length) -> Bool {
    if a.type() != b.type() || a.hasQuirk() != b.hasQuirk() {
      return false
    }
    if a.isEmptyValue() || b.isEmptyValue() {
      return a.isEmptyValue() && b.isEmptyValue()
    }
    if a.isUndefined() {
      return true
    }
    if a.isCalculated() {
      return a.isCalculatedEqual(other: b)
    }
    return a.value() == b.value()
  }

  static func *= (this: inout Length, value: Float32) {
    assert(!this.isCalculated())
    if this.isCalculated() {
      return
    }
    if this.m_isFloat {
      this.m_floatValue *= value
    } else {
      this.m_intValue = Int32(Float32(this.m_intValue) * value)
    }
  }
}
