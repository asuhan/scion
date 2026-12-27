/*
 * Copyright (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 * Copyright (C) 2004, 2005, 2006, 2007, 2010 Apple Inc. All rights reserved.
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

final class HTMLMapElementWrapper: HTMLElementWrapper {
  func mapMouseEvent(
    _ location: LayoutPointWrapper, _ size: LayoutSizeWrapper, _ result: inout HitTestResultWrapper
  ) -> Bool {
    var innerNode: UnsafeMutableRawPointer? = nil
    let hit = wk_interop.HTMLMapElement_mapMouseEvent(
      p, location.x.rawValue(), location.y.rawValue(), size.width().rawValue(),
      size.height().rawValue(), &innerNode)
    // Upstream also sets the URL element here. It does not cross back to C++, where
    // RenderLayer::hitTest() finds it again from the inner node.
    if innerNode != nil { result.setInnerNode(createNodeWrapper(innerNode!)) }
    return hit
  }
}
