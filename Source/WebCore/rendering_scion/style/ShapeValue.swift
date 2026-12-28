/*
 * Copyright (C) 2012 Adobe Systems Incorporated. All rights reserved.
 * Copyright (C) 2014-2017 Apple Inc. All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 * 1. Redistributions of source code must retain the above
 *    copyright notice, this list of conditions and the following
 *    disclaimer.
 * 2. Redistributions in binary form must reproduce the above
 *    copyright notice, this list of conditions and the following
 *    disclaimer in the documentation and/or other materials
 *    provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDER "AS IS" AND ANY
 * EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER BE
 * LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
 * OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO,
 * PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
 * PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR
 * TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF
 * THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
 * SUCH DAMAGE.
 */

import wk_interop

class ShapeValue {
  // Compares addresses, as upstream does with pointers. Wrappers are not unique, so === is not enough.
  static func isSame(_ a: ShapeValue?, _ b: ShapeValue?) -> Bool { return a?.p == b?.p }

  init() {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  init(_ p: UnsafeRawPointer) {
    self.type = .Shape
    self.shape = nil
    self.p = p
  }

  enum `Type` {
    case Shape
    case Box
    case Image
  }

  func effectiveCSSBox() -> CSSBoxType {
    assert(!isNativeImpl())
    return CSSBoxType(rawValue: wk_interop.ShapeValue_effectiveCSSBox(p))!
  }

  // TODO(asuhan): remove this
  func image() -> StyleImage? { return protectedImage() }

  func protectedImage() -> StyleImage? {
    assert(!isNativeImpl())
    let raw = wk_interop.ShapeValue_image(self.p)
    if raw == nil {
      return nil
    }
    return StyleImage(raw!)
  }

  func isImageValid() -> Bool {
    assert(!isNativeImpl())
    return wk_interop.ShapeValue_isImageValid(p)
  }

  private func isNativeImpl() -> Bool { return false }

  let type: `Type`
  let shape: BasicShape?

  private let p: UnsafeRawPointer
}
