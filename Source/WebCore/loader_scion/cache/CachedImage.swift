/*
    Copyright (C) 1998 Lars Knoll (knoll@mpi-hd.mpg.de)
    Copyright (C) 2001 Dirk Mueller (mueller@kde.org)
    Copyright (C) 2002 Waldo Bastian (bastian@kde.org)
    Copyright (C) 2006 Samuel Weinig (sam.weinig@gmail.com)
    Copyright (C) 2004, 2005, 2006, 2007 Apple Inc. All rights reserved.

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

final class CachedImageWrapper: CachedResourceWrapper {
  func image() -> ImageWrapper? {
    return createImageWrapper(wk_interop.CachedImage_image(p))
  }

  func imageForRenderer(renderer: RenderObjectWrapper?) -> ImageWrapper? {
    return createImageWrapper(wk_interop.CachedImage_imageForRenderer(p, wkRenderObject(renderer)))
  }

  func hasImage() -> Bool {
    return wk_interop.CachedImage_hasImage(p)
  }

  func currentFrameKnownToBeOpaque(_ renderer: RenderElementWrapper?) -> Bool {
    return wk_interop.CachedImage_currentFrameKnownToBeOpaque(p, wkRenderObject(renderer))
  }

  func brokenImage(_ deviceScaleFactor: Float32) -> (ImageWrapper?, Float32) {  // Returns an image and the image's resolution scale factor.
    var scaleFactor: Float32 = 1
    let image = wk_interop.CachedImage_brokenImage(p, deviceScaleFactor, &scaleFactor)
    return (createImageWrapper(image), scaleFactor)
  }

  func willPaintBrokenImage() -> Bool {
    return wk_interop.CachedImage_willPaintBrokenImage(p)
  }

  func canRender(_ renderer: RenderElementWrapper, _ multiplier: Float32) -> Bool {
    return wk_interop.CachedImage_canRender(p, wkRenderObject(renderer), multiplier)
  }

  func isClientWaitingForAsyncDecoding(client: CachedImageClientWrapper) -> Bool {
    return wk_interop.CachedImage_isClientWaitingForAsyncDecoding(
      p, wkRenderObject((client as! RenderObjectWrapper)))
  }

  func addClientWaitingForAsyncDecoding(client: CachedImageClientWrapper) {
    wk_interop.CachedImage_addClientWaitingForAsyncDecoding(
      p, wkRenderObject((client as! RenderObjectWrapper)))
  }

  func removeAllClientsWaitingForAsyncDecoding() {
    wk_interop.CachedImage_removeAllClientsWaitingForAsyncDecoding(p)
  }
}
