/*
 * Copyright (C) 2019-2023 Apple Inc. All rights reserved.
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

// Borrows the C++ range, which its highlight keeps alive.
class HighlightRangeWrapper {
  init(_ p: UnsafeMutableRawPointer) {
    self.p = p
    self.startPosition = Position(raw: wk_interop.HighlightRange_startPosition(p))
    self.endPosition = Position(raw: wk_interop.HighlightRange_endPosition(p))
  }

  func range() -> AbstractRangeWrapper {
    let raw = wk_interop.HighlightRange_range(p)!
    return wk_interop.AbstractRange_isStaticRange(raw)
      ? StaticRangeWrapper(raw) : AbstractRangeWrapper(raw)
  }

  // Whether any of the intersecting nodes has a renderer.
  func hasRenderer() -> Bool { return wk_interop.HighlightRange_hasRenderer(p) }

  let startPosition: Position
  let endPosition: Position
  private let p: UnsafeMutableRawPointer
}

// Borrows the C++ highlight, which its registry keeps alive.
class HighlightWrapper {
  init(_ p: UnsafeMutableRawPointer) { self.p = p }

  func priority() -> Int32 { return wk_interop.Highlight_priority(p) }

  func highlightRanges() -> [HighlightRangeWrapper] {
    return (0..<wk_interop.Highlight_rangeCount(p)).map {
      HighlightRangeWrapper(wk_interop.Highlight_rangeAt(p, $0)!)
    }
  }

  private let p: UnsafeMutableRawPointer
}
