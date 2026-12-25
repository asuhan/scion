/*
 * Copyright (C) 2013 Google Inc. All rights reserved.
 * Copyright (C) 2016-2023 Apple Inc. All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are
 * met:
 *
 *     * Redistributions of source code must retain the above copyright
 * notice, this list of conditions and the following disclaimer.
 *     * Redistributions in binary form must reproduce the above
 * copyright notice, this list of conditions and the following disclaimer
 * in the documentation and/or other materials provided with the
 * distribution.
 *     * Neither the name of Google Inc. nor the names of its
 * contributors may be used to endorse or promote products derived from
 * this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

import wk_interop

struct StyleColorOptions: OptionSet {
  let rawValue: Int

  static let ForVisitedLink = StyleColorOptions(rawValue: 1 << 0)
  static let UseSystemAppearance = StyleColorOptions(rawValue: 1 << 1)
  static let UseDarkAppearance = StyleColorOptions(rawValue: 1 << 2)
  static let UseElevatedUserInterfaceLevel = StyleColorOptions(rawValue: 1 << 3)
}

struct StyleColorWrapper: Equatable {
  // The default constructor initializes to StyleCurrentColor to preserve old behavior,
  // we might want to change it to invalid color at some point.
  init() { m_color = .Current }

  // Convenience constructors that create StyleAbsoluteColor.
  init(_ color: ColorWrapper) { m_color = .Absolute(color) }

  init(raw: StyleColorRaw) {
    if let indirect = raw.indirect {
      m_color = .Indirect(indirect)
    } else {
      m_color = raw.is_current_color ? .Current : .Absolute(ColorWrapper(raw: raw.color))
    }
  }

  func isCurrentColor() -> Bool {
    if case .Current = m_color { return true }
    return false
  }

  func isAbsoluteColor() -> Bool {
    if case .Absolute = m_color { return true }
    return false
  }

  func absoluteColor() -> ColorWrapper {
    guard case .Absolute(let color) = m_color else { fatalError("Not reached") }
    return color
  }

  func resolveColor(currentColor: ColorWrapper) -> ColorWrapper {
    switch m_color {
    case .Absolute(let color):
      return color
    case .Current:
      return currentColor
    case .Indirect(let p):
      return ColorWrapper(raw: wk_interop.StyleColor_resolveColor(p, currentColor.raw()))
    }
  }

  static func == (a: StyleColorWrapper, b: StyleColorWrapper) -> Bool {
    switch (a.m_color, b.m_color) {
    case (.Absolute(let a), .Absolute(let b)):
      return a == b
    case (.Current, .Current):
      return true
    case (.Indirect(let a), .Indirect(let b)):
      return wk_interop.StyleColor_equals(a, b)
    default:
      return false
    }
  }

  private enum ColorKind {
    case Absolute(ColorWrapper)
    case Current
    // Color mixes, contrast colors and relative colors stay in C++. The C++ style owns them, like
    // the other pointers the style accessors return.
    case Indirect(UnsafeRawPointer)
  }

  private let m_color: ColorKind
}
