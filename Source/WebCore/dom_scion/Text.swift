/*
 * Copyright (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 * Copyright (C) 2003-2018 Apple Inc. All rights reserved.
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

class TextWrapper: CharacterDataWrapper {
  func createTextRenderer(style: RenderStyleWrapper) -> RenderTextWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  override func renderer() -> RenderTextWrapper? {
    guard let raw = wk_interop.Text_renderer(p) else { return nil }
    if let renderTextRaw = wk_interop.RenderObject_scion(raw) {
      return Unmanaged<RenderTextWrapper>.fromOpaque(renderTextRaw).takeUnretainedValue()
    }
    return RenderTextWrapper(p: raw)
  }
}
