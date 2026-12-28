/*
 * Copyright (C) 2010, 2011 Apple Inc. All rights reserved.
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
 * THIS SOFTWARE IS PROVIDED BY APPLE INC. AND ITS CONTRIBUTORS ``AS IS''
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO,
 * THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL APPLE INC. OR ITS CONTRIBUTORS
 * BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF
 * THE POSSIBILITY OF SUCH DAMAGE.
 */

import wk_interop

// Owns a C++ region. Upstream's is a value, so copy before changing one which is shared.
final class Region {
  init() { p = wk_interop.Region_new(0, 0, 0, 0)! }

  init(_ rect: IntRect) {
    p = wk_interop.Region_new(rect.x(), rect.y(), rect.width(), rect.height())!
  }

  deinit { wk_interop.Region_delete(p) }

  var bounds: IntRect {
    var r: [Int32] = [0, 0, 0, 0]
    wk_interop.Region_bounds(p, &r)
    return IntRect(x: r[0], y: r[1], width: r[2], height: r[3])
  }

  func rects() -> [IntRect] {
    let count = Int(wk_interop.Region_rectCount(p))
    if count == 0 {
      return []
    }
    var raw = [Int32](repeating: 0, count: 4 * count)
    wk_interop.Region_rects(p, &raw)
    return (0..<count).map {
      IntRect(x: raw[4 * $0], y: raw[4 * $0 + 1], width: raw[4 * $0 + 2], height: raw[4 * $0 + 3])
    }
  }

  func unite(_ region: Region) { wk_interop.Region_unite(p, region.p) }

  func gridSize() -> UInt32 { return wk_interop.Region_gridSize(p) }

  private let p: UnsafeMutableRawPointer
}
