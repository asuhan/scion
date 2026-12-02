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

class RenderImageResource {
  init() {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // Wraps the C++ image resource of a C++ RenderImage or its twin.
  init(p: UnsafeMutableRawPointer) { self.p = p }

  let p: UnsafeMutableRawPointer

  func cachedImage() -> CachedImageWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func image(_ size: IntSize = IntSize()) -> ImageWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func errorOccurred() -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func imageHasRelativeWidth() -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func imageHasRelativeHeight() -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func imageSize(_ multiplier: Float32) -> LayoutSizeWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func intrinsicSize(_ multiplier: Float32) -> LayoutSizeWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }
}
