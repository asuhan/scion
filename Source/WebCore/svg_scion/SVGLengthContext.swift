/*
 * Copyright (C) 2004, 2005, 2006 Nikolas Zimmermann <zimmermann@kde.org>
 * Copyright (C) 2004, 2005, 2006, 2007 Rob Buis <buis@kde.org>
 * Copyright (C) 2007-2023 Apple Inc. All rights reserved.
 * Copyright (C) Research In Motion Limited 2011. All rights reserved.
 * Copyright (C) 2014 Adobe Systems Incorporated. All rights reserved.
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

class SVGLengthContext {
  init(context: SVGElementWrapper?) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  static func resolveRectangle<T>(
    _ context: T, _ type: SVGUnitTypes.SVGUnitType, _ viewport: FloatRectWrapper
  ) -> FloatRectWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func valueForLength(_ length: Length, _ lengthMode: SVGLengthMode) -> Float32 {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func viewportSize() -> FloatSize? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }
}
