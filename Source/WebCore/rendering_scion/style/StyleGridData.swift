/*
 * Copyright (C) 2011 Google Inc. All Rights Reserved.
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
 *  THIS SOFTWARE IS PROVIDED BY APPLE INC. AND ITS CONTRIBUTORS ``AS IS'' AND ANY
 *  EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
 *  WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
 *  DISCLAIMED. IN NO EVENT SHALL APPLE INC. OR ITS CONTRIBUTORS BE LIABLE FOR ANY
 *  DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
 *  (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
 *  LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
 *  ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 *  (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
 *  SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 *
 */

import wk_interop

// Wraps the map of the C++ style, which owns it.
struct NamedGridLinesMap: Equatable {
  static func == (_ a: NamedGridLinesMap, _ b: NamedGridLinesMap) -> Bool {
    return wk_interop.NamedGridLinesMap_equals(a.p, b.p)
  }

  init(p: UnsafeRawPointer) { self.p = p }

  subscript(name: StringWrapper) -> [UInt32]? {
    var size: UInt64 = 0
    guard let lines = wk_interop.NamedGridLinesMap_find(p, name.p, &size) else { return nil }
    return Array(UnsafeBufferPointer(start: lines, count: Int(size)))
  }

  private let p: UnsafeRawPointer
}

// Wraps the map of the C++ style, which owns it.
struct OrderedNamedGridLinesMap {
  init(p: UnsafeRawPointer) { self.p = p }

  var count: Int { return Int(wk_interop.OrderedNamedGridLinesMap_size(p)) }

  private let p: UnsafeRawPointer
}

struct MasonryAutoFlow {
  let placementAlgorithm: MasonryAutoFlowPlacementAlgorithm
  let placementOrder: MasonryAutoFlowPlacementOrder
}
