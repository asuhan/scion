/*
 * Copyright (C) 2013 Google Inc. All rights reserved.
 * Copyright (C) 2013, 2014 Igalia S.L.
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

// This class wraps the <track-breadth> which can be either a <percentage>, <length>, min-content, max-content
// or <flex>. This class avoids spreading the knowledge of <flex> throughout the rendering directory by adding
// an new unit to Length.h.
struct GridLength: Equatable {
  init(length: Length) {
    // TODO(asuhan): deep copy might be needed here
    m_lengthOrFlex = .Length(length)
    assert(!length.isUndefined())
  }

  init(flex: Float64) { m_lengthOrFlex = .Flex(flex) }

  func isLength() -> Bool {
    switch m_lengthOrFlex {
    case .Length:
      return true
    default:
      return false
    }
  }

  func isFlex() -> Bool {
    switch m_lengthOrFlex {
    case .Flex:
      return true
    default:
      return false
    }
  }

  func length() -> Length {
    switch m_lengthOrFlex {
    case .Length(let length):
      return length
    default:
      fatalError("Not reached")
    }
  }

  func flex() -> Float64 {
    switch m_lengthOrFlex {
    case .Flex(let flex):
      return flex
    default:
      fatalError("Not reached")
    }
  }

  func isPercentage() -> Bool {
    switch m_lengthOrFlex {
    case .Length(let length):
      return length.isPercentOrCalculated()
    default:
      return false
    }
  }

  func isContentSized() -> Bool {
    switch m_lengthOrFlex {
    case .Length(let length):
      return length.isAuto() || length.isMinContent() || length.isMaxContent()
    default:
      return false
    }
  }

  static func == (lhs: Self, rhs: Self) -> Bool {
    switch lhs.m_lengthOrFlex {
    case .Length(let lhsLength):
      switch rhs.m_lengthOrFlex {
      case .Length(let rhsLength):
        return lhsLength == rhsLength
      default:
        return false
      }
    case .Flex(let lhsFlex):
      switch rhs.m_lengthOrFlex {
      case .Flex(let rhsFlex):
        return lhsFlex == rhsFlex
      default:
        return false
      }
    }
  }

  private enum LengthOrFlex {
    case Length(Length)
    case Flex(Float64)
  }
  private let m_lengthOrFlex: LengthOrFlex
}
