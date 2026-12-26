/*
 * Copyright (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 * Copyright (C) 2004-2022 Apple Inc. All rights reserved.
 * Copyright (C) 2010-2015 Google Inc. All rights reserved.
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
 */

import wk_interop

class HTMLImageElementWrapper: HTMLElementWrapper {
  func allowsAnimation() -> Bool { return wk_interop.HTMLImageElement_allowsAnimation(p) }

  func decodingMode() -> DecodingMode {
    return DecodingMode(rawValue: wk_interop.HTMLImageElement_decodingMode(p))!
  }

  func compositeOperator() -> CompositeOperator {
    return CompositeOperator(rawValue: wk_interop.HTMLImageElement_compositeOperator(p))!
  }

  func isDeferred() -> Bool { return wk_interop.HTMLImageElement_isDeferred(p) }

  func allowsOrientationOverride() -> Bool {
    return wk_interop.HTMLImageElement_allowsOrientationOverride(p)
  }

  // Points into the element, like the C++ reference.
  func currentURL() -> UnsafeRawPointer { return wk_interop.HTMLImageElement_currentURL(p) }

  func altText() -> StringWrapper {
    return StringWrapper(p: wk_interop.HTMLImageElement_altText(p), owner: true)
  }
}
