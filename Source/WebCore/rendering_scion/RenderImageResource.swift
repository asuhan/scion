/*
 * Copyright (C) 1999 Lars Knoll <knoll@kde.org>
 * Copyright (C) 1999 Antti Koivisto <koivisto@kde.org>
 * Copyright (C) 2000 Dirk Mueller <mueller@kde.org>
 * Copyright (C) 2006 Allan Sandfeld Jensen <kde@carewolf.com>
 * Copyright (C) 2006 Samuel Weinig <sam.weinig@gmail.com>
 * Copyright (C) 2003-2021 Apple Inc. All rights reserved.
 * Copyright (C) 2010 Google Inc. All rights reserved.
 * Copyright (C) 2010 Patrick Gansterer <paroga@paroga.com>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 *
 */

import wk_interop

class RenderImageResource {
  init() {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // Wraps the C++ image resource of a C++ RenderImage or its twin.
  init(p: UnsafeMutableRawPointer) { self.p = p }

  let p: UnsafeMutableRawPointer

  func initialize(_ renderer: RenderElementWrapper) {
    wk_interop.RenderImageResource_initialize(p, wkRenderObject(renderer))
  }

  func shutdown() { wk_interop.RenderImageResource_shutdown(p) }

  func setContainerContext(_ imageContainerSize: IntSize, _ imageURL: UnsafeRawPointer?) {
    wk_interop.RenderImageResource_setContainerContext(
      p, imageContainerSize.width, imageContainerSize.height, imageURL)
  }

  func imagePtr() -> UnsafeRawPointer? { return wk_interop.RenderImageResource_imagePtr(p) }

  func cachedImage() -> CachedImageWrapper? {
    guard let raw = wk_interop.RenderImageResource_cachedImage(p) else { return nil }
    return CachedImageWrapper(p: raw)
  }

  func image(_ size: IntSize = IntSize()) -> ImageWrapper? {
    return createImageWrapper(
      wk_interop.RenderImageResource_image(p, size.width, size.height))
  }

  func errorOccurred() -> Bool {
    return wk_interop.RenderImageResource_errorOccurred(p)
  }

  func imageHasRelativeWidth() -> Bool {
    return wk_interop.RenderImageResource_imageHasRelativeWidth(p)
  }

  func imageHasRelativeHeight() -> Bool {
    return wk_interop.RenderImageResource_imageHasRelativeHeight(p)
  }

  func imageSize(_ multiplier: Float32) -> LayoutSizeWrapper {
    var width: Int32 = 0
    var height: Int32 = 0
    wk_interop.RenderImageResource_imageSize(p, multiplier, &width, &height)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: width), height: LayoutUnit.fromRawValue(value: height))
  }

  func intrinsicSize(_ multiplier: Float32) -> LayoutSizeWrapper {
    var width: Int32 = 0
    var height: Int32 = 0
    wk_interop.RenderImageResource_intrinsicSize(p, multiplier, &width, &height)
    return LayoutSizeWrapper(
      width: LayoutUnit.fromRawValue(value: width), height: LayoutUnit.fromRawValue(value: height))
  }
}
