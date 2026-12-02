/*
    Copyright (C) 1998 Lars Knoll (knoll@mpi-hd.mpg.de)
    Copyright (C) 2001 Dirk Mueller (mueller@kde.org)
    Copyright (C) 2002 Waldo Bastian (bastian@kde.org)
    Copyright (C) 2006 Samuel Weinig (sam.weinig@gmail.com)
    Copyright (C) 2004-2011, 2014, 2018 Apple Inc. All rights reserved.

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

class CachedResourceWrapper {
  // The cached resource handles of the C++ owners keep it alive.
  init(p: UnsafeMutableRawPointer) { self.p = p }

  let p: UnsafeMutableRawPointer

  func addClient(client: CachedResourceClientWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func removeClient(client: CachedResourceClientWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func isLoaded() -> Bool {
    return wk_interop.CachedResource_isLoaded(p)
  }

  func isLoading() -> Bool {
    return wk_interop.CachedResource_isLoading(p)
  }
}
