/*
 * Copyright (C) 2003, 2006, 2007, 2008, 2009, 2010, 2011, 2015 Apple Inc. All rights reserved.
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

// Borrows the C++ cache, which its document owns.
final class AXObjectCacheWrapper {
  init(_ p: UnsafeMutableRawPointer) { self.p = p }

  static func accessibilityEnabled() -> Bool {
    return wk_interop.AXObjectCache_accessibilityEnabled()
  }

  func remove(_ renderer: RenderObjectWrapper?) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func childrenChanged(renderer: RenderObjectWrapper, changedChild: RenderObjectWrapper? = nil) {
    wk_interop.AXObjectCache_childrenChanged(
      p, wkRenderObject(renderer), changedChild != nil ? wkRenderObject(changedChild!) : nil)
  }

  func onWidgetVisibilityChanged(_ widget: RenderWidgetWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // Called when a RenderObject is created for an Element. Depending on the
  // presence of a RenderObject, we may have instatiated an AXRenderObject or
  // an AXNodeObject. This occurs when an Element with no renderer is
  // re-parented into a subtree that does have a renderer.
  func onRendererCreated(element: ElementWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func deferRecomputeIsIgnored(_ element: ElementWrapper?) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  let p: UnsafeMutableRawPointer
}
