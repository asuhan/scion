/*
 * Copyright (C) 2006 Samuel Weinig (sam.weinig@gmail.com)
 * Copyright (C) 2004-2023 Apple Inc.  All rights reserved.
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

class ImageWrapper {
  // Adopts a reference to the C++ image.
  init(p: UnsafeMutableRawPointer) { self.p = p }

  deinit { wk_interop.Image_deref(p) }

  func isBitmapImage() -> Bool {
    return wk_interop.Image_isBitmapImage(p)
  }

  func isPDFDocumentImage() -> Bool {
    return wk_interop.Image_isPDFDocumentImage(p)
  }

  func isNull() -> Bool { return size().isEmpty() }

  func size(orientation: ImageOrientation.Orientation = .FromImage) -> FloatSize {
    let size = wk_interop.Image_size(p, orientation.rawValue)
    return FloatSize(width: size.width, height: size.height)
  }

  func width() -> Float32 { return size().width }
  func height() -> Float32 { return size().height }

  // Animation begins whenever someone draws the image, so startAnimation() is not normally called.
  // It will automatically pause once all observers no longer want to render the image anywhere.
  func startAnimation() {
    wk_interop.Image_startAnimation(p)
  }

  // Typically the CachedImage that owns us.
  func imageObserver() -> ImageObserverWrapper? {
    guard let raw = wk_interop.Image_imageObserver(p) else { return nil }
    return ImageObserverWrapper(p: raw)
  }

  let p: UnsafeMutableRawPointer
}

// Builds the wrapper of the most derived class for an image whose reference is adopted.
func createImageWrapper(_ p: UnsafeMutableRawPointer?) -> ImageWrapper? {
  guard let p else { return nil }
  if wk_interop.Image_isBitmapImage(p) {
    return BitmapImageWrapper(p: p)
  }
  if wk_interop.Image_isSVGImage(p) {
    return SVGImageWrapper(p: p)
  }
  return ImageWrapper(p: p)
}
