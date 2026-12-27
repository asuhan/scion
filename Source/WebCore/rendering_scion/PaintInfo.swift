/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 *           (C) 2004 Allan Sandfeld Jensen (kde@carewolf.com)
 * Copyright (C) 2003, 2004, 2005, 2006, 2007, 2008, 2009 Apple Inc. All rights reserved.
 * Copyright (C) 2009 Google Inc. All rights reserved.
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

/*
 * Paint the object and its children, clipped by (x|y|w|h).
 * (tx|ty) is the calculated position of the parent
 */

import wk_interop

typealias OverlapTestRequestMap = HashMap<OverlapTestRequestClient, IntRect>

class PaintInfoWrapper {
  init(
    newContext: GraphicsContextWrapper, newRect: LayoutRectWrapper, newPhase: PaintPhase,
    newPaintBehavior: PaintBehavior, newSubtreePaintRoot: RenderObjectWrapper? = nil,
    newOutlineObjects: WeakListHashSet<RenderInlineWrapper>? = nil,
    overlapTestRequests: OverlapTestRequestMap? = nil,
    newPaintContainer: RenderLayerModelObjectWrapper? = nil,
    enclosingSelfPaintingLayer: RenderLayerWrapper? = nil,
    newRequireSecurityOriginAccessForWidgets: Bool = false
  ) {
    self.n = native(
      rect: newRect, phase: newPhase, paintBehavior: newPaintBehavior,
      subtreePaintRoot: newSubtreePaintRoot, outlineObjects: newOutlineObjects,
      overlapTestRequests: overlapTestRequests, paintContainer: newPaintContainer,
      requireSecurityOriginAccessForWidgets: newRequireSecurityOriginAccessForWidgets,
      enclosingSelfPaintingLayer: enclosingSelfPaintingLayer,
      context: newContext)
    self.pOwner = false
  }

  init(from: PaintInfoRaw) {
    if from.outline_objects != nil {
      // TODO(asuhan): implement this
      fatalError("Not implemented")
    }
    self.n = native(
      rect: LayoutRectWrapper(
        x: LayoutUnit.fromRawValue(value: from.rect.x),
        y: LayoutUnit.fromRawValue(value: from.rect.y),
        width: LayoutUnit.fromRawValue(value: from.rect.width),
        height: LayoutUnit.fromRawValue(value: from.rect.height)),
      phase: PaintPhase(rawValue: from.phase),
      paintBehavior: PaintBehavior(rawValue: from.paint_behavior),
      subtreePaintRoot: from.subtree_paint_root != nil
        ? RenderObjectWrapper(p: from.subtree_paint_root!) : nil,
      outlineObjects: nil,
      overlapTestRequests: nil,
      paintContainer: nil,
      requireSecurityOriginAccessForWidgets: from.require_security_origin_access_for_widgets,
      enclosingSelfPaintingLayer: nil,
      context: GraphicsContextWrapper())
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  init(p: UnsafeMutableRawPointer, owner: Bool = false) {
    self.p = p
    self.pOwner = owner
  }

  deinit { if self.pOwner { wk_interop.PaintInfo_destroy(p!) } }

  private init(n: native) {
    self.n = n
    self.pOwner = false
  }

  func context() -> GraphicsContextWrapper {
    if n == nil {
      return GraphicsContextWrapper(wk_interop.PaintInfo_context(p!))
    }
    return n!.context
  }

  func setContext(_ context: GraphicsContextWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func updateSubtreePaintRootForChildren(renderer: RenderObjectWrapper) {
    assert(n == nil)
    assert(renderer.isNativeImpl())
    wk_interop.PaintInfo_updateSubtreePaintRootForChildren(p!, renderer.getWk())
  }

  func shouldPaintWithinRoot(renderer: RenderObjectWrapper) -> Bool {
    if n == nil {
      return wk_interop.PaintInfo_shouldPaintWithinRoot(p!, wkRenderObject(renderer))
    }
    if let subtreePaintRoot = n!.subtreePaintRoot {
      // TODO(asuhan): use ObjectIdentifier for comparison once gone native
      return CPtrToInt(subtreePaintRoot.id()) == CPtrToInt(renderer.id())
    }
    return true
  }

  func forceTextColor() -> Bool { return forceBlackText() || forceWhiteText() }

  func forceBlackText() -> Bool {
    if n == nil { return wk_interop.PaintInfo_forceBlackText(p!) }
    return n!.paintBehavior.contains(.ForceBlackText)
  }

  func forceWhiteText() -> Bool {
    if n == nil { return wk_interop.PaintInfo_forceWhiteText(p!) }
    return n!.paintBehavior.contains(.ForceWhiteText)
  }

  func forcedTextColor() -> ColorWrapper {
    return forceBlackText() ? ColorWrapper.black : ColorWrapper.white
  }

  func skipRootBackground() -> Bool {
    if n == nil { return wk_interop.PaintInfo_skipRootBackground(p!) }
    return n!.paintBehavior.contains(.SkipRootBackground)
  }

  func paintRootBackgroundOnly() -> Bool {
    if n == nil { return wk_interop.PaintInfo_paintRootBackgroundOnly(p!) }
    return n!.paintBehavior.contains(.RootBackgroundOnly)
  }

  func enclosingSelfPaintingLayer() -> RenderLayerWrapper? {
    if n == nil {
      guard let enclosing = wk_interop.PaintInfo_enclosingSelfPaintingLayer(p!) else { return nil }
      return RenderLayerWrapper(p: enclosing)
    }
    return n!.enclosingSelfPaintingLayer
  }

  func applyTransform(_ localToAncestorTransform: AffineTransform) {
    if n == nil {
      let t = [
        localToAncestorTransform.a(), localToAncestorTransform.b(), localToAncestorTransform.c(),
        localToAncestorTransform.d(), localToAncestorTransform.e(), localToAncestorTransform.f(),
      ]
      wk_interop.PaintInfo_applyTransform(p!, t)
      return
    }
    if localToAncestorTransform.isIdentity() {
      return
    }

    n!.context.concatCTM(transform: localToAncestorTransform)

    if n!.rect.isInfinite() {
      return
    }

    let tranformedRect = (localToAncestorTransform.inverse() ?? AffineTransform()).mapRect(
      rect: n!.rect.FloatRect())
    n!.rect.setLocation(location: LayoutPointWrapper(size: tranformedRect.location()))
    n!.rect.setSize(size: LayoutSizeWrapper(size: tranformedRect.size()))
  }

  func eventRegionContext() -> EventRegionContext? {
    if n == nil {
      guard let raw = wk_interop.PaintInfo_eventRegionContext(p!) else { return nil }
      return EventRegionContext(raw)
    }
    return n!.regionContext as? EventRegionContext
  }

  func accessibilityRegionContext() -> AccessibilityRegionContext? {
    if n == nil {
      // TODO(asuhan): implement this
      fatalError("Not implemented")
    }
    return n!.regionContext as? AccessibilityRegionContext
  }

  func deepCopy() -> PaintInfoWrapper {
    if n == nil {
      let copy = PaintInfoWrapper(p: wk_interop.PaintInfo_deepCopy(p!)!, owner: true)
      copy.interopOutlineObjects = interopOutlineObjects
      return copy
    }
    return PaintInfoWrapper(n: n!)
  }

  var rect: LayoutRectWrapper {
    get {
      if let p = p {
        let raw = PaintInfo_rect(p)
        return LayoutRectWrapper(
          x: LayoutUnit.fromRawValue(value: raw.x),
          y: LayoutUnit.fromRawValue(value: raw.y),
          width: LayoutUnit.fromRawValue(value: raw.width),
          height: LayoutUnit.fromRawValue(value: raw.height))
      }
      return n!.rect
    }
    set {
      if n != nil {
        n!.rect = newValue
        return
      }
      PaintInfo_setRect(p!, convertLayoutRect(newValue))
    }
  }

  var phase: PaintPhase {
    get {
      if let p = p {
        return PaintPhase(rawValue: PaintInfo_phase(p))
      }
      return n!.phase
    }
    set {
      if n != nil {
        n!.phase = newValue
        return
      }
      wk_interop.PaintInfo_setPhase(p!, newValue.rawValue)
    }
  }

  var paintBehavior: PaintBehavior {
    get {
      if n == nil { return PaintBehavior(rawValue: wk_interop.PaintInfo_paintBehavior(p!)) }
      return n!.paintBehavior
    }
    set {
      if n != nil {
        n!.paintBehavior = newValue
        return
      }
      wk_interop.PaintInfo_setPaintBehavior(p!, newValue.rawValue)
    }
  }

  // used to list outlines that should be painted by a block with inline children
  var outlineObjects: WeakListHashSet<RenderInlineWrapper>? {
    get {
      if n == nil { return interopOutlineObjects }
      return n!.outlineObjects
    }
    set {
      if n == nil {
        interopOutlineObjects = newValue
        return
      }
      n!.outlineObjects = newValue
    }
  }

  var overlapTestRequests: OverlapTestRequestMap? {
    get {
      if n == nil {
        if !wk_interop.PaintInfo_hasOverlapTestRequests(p!) {
          return nil
        }
        // TODO(asuhan): implement this for a non-null C++ map
        fatalError("Not implemented")
      }
      return n!.overlapTestRequests
    }
    set {
      // TODO(asuhan): implement this
      fatalError("Not implemented")
    }
  }

  // the layer object that originates the current painting
  var paintContainer: RenderLayerModelObjectWrapper? {
    if n == nil {
      guard let raw = wk_interop.PaintInfo_paintContainer(p!) else { return nil }
      return createRenderObjectWrapperOrNative(raw) as! RenderLayerModelObjectWrapper?
    }
    return n!.paintContainer
  }

  // For PaintPhase::EventRegion and PaintPhase::Accessibility.
  var regionContext: RegionContext? {
    get {
      if n == nil {
        guard let raw = wk_interop.PaintInfo_regionContext(p!) else { return nil }
        if wk_interop.RegionContext_isEventRegionContext(raw) {
          return EventRegionContext(raw)
        }
        if wk_interop.RegionContext_isAccessibilityRegionContext(raw) {
          return AccessibilityRegionContext(raw)
        }
        // TODO(asuhan): implement this
        fatalError("Not implemented")
      }
      return n!.regionContext
    }
    set {
      if n == nil {
        // TODO(asuhan): implement this
        fatalError("Not implemented")
      }
      n!.regionContext = newValue
    }
  }

  var requireSecurityOriginAccessForWidgets: Bool {
    get {
      if n == nil { return wk_interop.PaintInfo_requireSecurityOriginAccessForWidgets(p!) }
      return n!.requireSecurityOriginAccessForWidgets
    }
    set {
      if n == nil {
        // TODO(asuhan): implement this
        fatalError("Not implemented")
      }
      n!.requireSecurityOriginAccessForWidgets = newValue
    }
  }

  func interop() -> UnsafeMutableRawPointer { return p! }

  // The native painters both fill and paint these, the C++ paint info does not know them.
  private var interopOutlineObjects: WeakListHashSet<RenderInlineWrapper>? = nil

  private struct native {
    var rect: LayoutRectWrapper
    var phase: PaintPhase
    var paintBehavior: PaintBehavior
    let subtreePaintRoot: RenderObjectWrapper?  // used to draw just one element and its visual children
    var outlineObjects: WeakListHashSet<RenderInlineWrapper>?  // used to list outlines that should be painted by a block with inline children
    let overlapTestRequests: OverlapTestRequestMap?
    let paintContainer: RenderLayerModelObjectWrapper?  // the layer object that originates the current painting
    var requireSecurityOriginAccessForWidgets: Bool
    let enclosingSelfPaintingLayer: RenderLayerWrapper?
    var regionContext: RegionContext? = nil  // For PaintPhase::EventRegion and PaintPhase::Accessibility.
    let context: GraphicsContextWrapper
  }

  private(set) var p: UnsafeMutableRawPointer? = nil
  private let pOwner: Bool
  private var n: native? = nil
}
