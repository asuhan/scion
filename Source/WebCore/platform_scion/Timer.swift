/*
 * Copyright (C) 2006-2023 Apple Inc.  All rights reserved.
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

class TimerBase {
  func stop() {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }
}

final class Timer: TimerBase {}

final class DeferrableOneShotTimer {
  init(_ function: @escaping () -> Void, _ delay: Float64) {
    m_function = function
    p = wk_interop.DeferrableOneShotTimer_new(
      { timer in
        Unmanaged<DeferrableOneShotTimer>.fromOpaque(timer!).takeUnretainedValue().m_function()
      }, Unmanaged.passUnretained(self).toOpaque(), delay)
  }

  deinit { wk_interop.DeferrableOneShotTimer_destroy(p) }

  func restart() { wk_interop.DeferrableOneShotTimer_restart(p) }

  func stop() { wk_interop.DeferrableOneShotTimer_stop(p) }

  func isActive() -> Bool { return wk_interop.DeferrableOneShotTimer_isActive(p) }

  private let m_function: () -> Void
  private var p: UnsafeMutableRawPointer! = nil
}
