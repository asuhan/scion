/*
 * Copyright (C) 2010 Apple Inc. All rights reserved.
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

final class RenderIFrameWrapper: RenderFrameBaseWrapper {
  override func renderName() -> String { return "RenderIFrame" }

  init(_ element: HTMLIFrameElementWrapper, _ style: RenderStyleWrapper) {
    super.init(.IFrame, element, style)
    assert(isRenderIFrame())
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  override func shouldComputeSizeAsReplaced() -> Bool {
    assert(isNativeImpl())
    return true
  }

  override func isInlineBlockOrInlineTable() -> Bool {
    assert(isNativeImpl())
    return isInline()
  }

  override func layout() {
    // TODO(asuhan): add stack stats
    assert(needsLayout())

    updateLogicalWidth()
    // No kids to layout as a replaced element.
    updateLogicalHeight()

    clearOverflow()
    addVisualEffectOverflow()
    updateLayerTransform()

    clearNeedsLayout()
  }

  override func requiresLayer() -> Bool {
    assert(isNativeImpl())
    return super.requiresLayer() || style().resize() != .None
  }

  // TODO(asuhan): remove
  func setWk(_ wk: UnsafeMutableRawPointer) { self.wk = wk }

  override func getWk() -> UnsafeMutableRawPointer { return wk! }

  private var wk: UnsafeMutableRawPointer? = nil
}
