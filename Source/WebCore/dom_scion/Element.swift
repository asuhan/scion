/*
 * Copyright (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 *           (C) 2001 Peter Kelly (pmk@post.com)
 *           (C) 2001 Dirk Mueller (mueller@kde.org)
 * Copyright (C) 2003-2024 Apple Inc. All rights reserved.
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

class ElementWrapper: ContainerNodeWrapper {
  func hasNowrapAttr() -> Bool { return wk_interop.Element_hasNowrapAttr(p) }

  func hasAltAttr() -> Bool { return wk_interop.Element_hasAltAttr(p) }

  func innerText() -> StringWrapper {
    return StringWrapper(p: wk_interop.Element_innerText(p), owner: true)
  }

  func idForStyleResolution() -> AtomStringWrapper {
    return AtomStringWrapper(p: wk_interop.Element_idForStyleResolution(p))
  }

  func dispatchWebKitImageReadyEventForTesting() {
    wk_interop.Element_dispatchWebKitImageReadyEventForTesting(p)
  }

  func invalidateStyle() { wk_interop.Element_invalidateStyle(p) }

  func hasViewBoxAttr() -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func hasFontTag() -> Bool { return wk_interop.Element_hasFontTag(p) }

  func hasSvgClipRuleAttrWithoutSynchronization() -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func createElementRenderer(style: RenderStyleWrapper, insertionPosition: RenderTreePosition)
    -> RenderElementWrapper?
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func rendererIsNeeded(style: RenderStyleWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func shadowRootFromElement() -> ShadowRootWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func computedStyleForEditability() -> RenderStyleWrapper? {
    guard let raw = wk_interop.Element_computedStyleForEditability(p) else { return nil }
    return convert_render_style(p: raw)
  }

  func ensurePseudoElement(pseudoId: PseudoId) -> PseudoElementWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func beforePseudoElement() -> PseudoElementWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func afterPseudoElement() -> PseudoElementWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setActive(_ value: Bool = true) { wk_interop.Element_setActive(p, value) }

  override func shadowRoot() -> ShadowRootWrapper? {
    guard let shadowRoot = wk_interop.Element_shadowRoot(p) else { return nil }
    return ShadowRootWrapper(p: shadowRoot)
  }

  func isFormControlElement() -> Bool { return wk_interop.Element_isFormControlElement(p) }

  // Used for disabled form elements; if true, prevents mouse events from being dispatched
  // to event listeners, and prevents DOMActivate events from being sent at all.
  func isDisabledFormControl() -> Bool { return wk_interop.Element_isDisabledFormControl(p) }

  func childShouldCreateRenderer(child: NodeWrapper) -> Bool {
    return wk_interop.Element_childShouldCreateRenderer(p, child.p)
  }

  func keyframeEffectStack(pseudoElementIdentifier: Style.PseudoElementIdentifier?)
    -> KeyframeEffectStackWrapper?
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func isLink() -> Bool { return wk_interop.Element_isLink(p) }

  func isInTopLayer() -> Bool { return wk_interop.Element_isInTopLayer(p) }

  func savedLayerScrollPosition() -> ScrollPosition {
    let raw = wk_interop.Element_savedLayerScrollPosition(p)
    return ScrollPosition(x: raw.x, y: raw.y)
  }

  func setSavedLayerScrollPosition(_ position: ScrollPosition) {
    wk_interop.Element_setSavedLayerScrollPosition(p, IntPointRaw(x: position.x, y: position.y))
  }

  func willAttachRenderers() { wk_interop.Element_willAttachRenderers(p) }

  func didAttachRenderers() { wk_interop.Element_didAttachRenderers(p) }

  func willDetachRenderers() { wk_interop.Element_willDetachRenderers(p) }

  func didDetachRenderers() { wk_interop.Element_didDetachRenderers(p) }

  func renderOrDisplayContentsStyle() -> RenderStyleWrapper? {
    guard let style = wk_interop.Element_renderOrDisplayContentsStyle(p) else { return nil }
    return convert_render_style(p: style)
  }

  func clearBeforePseudoElement() { wk_interop.Element_clearBeforePseudoElement(p) }

  func clearAfterPseudoElement() { wk_interop.Element_clearAfterPseudoElement(p) }

  func clearHoverAndActiveStatusBeforeDetachingRenderer() {
    wk_interop.Element_clearHoverAndActiveStatusBeforeDetachingRenderer(p)
  }

  func styleResolver() -> Style.Resolver {
    return Style.Resolver(wk_interop.Element_styleResolver(p))
  }

  func hasDisplayContents() -> Bool { return wk_interop.Element_hasDisplayContents(p) }

  func storeDisplayContentsOrNoneStyle(style: RenderStyleWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func clearDisplayContentsOrNoneStyle() { wk_interop.Element_clearDisplayContentsOrNoneStyle(p) }

  func lastRememberedLogicalWidth() -> LayoutUnit? {
    let raw = wk_interop.Element_lastRememberedLogicalWidth(p)
    return raw.is_valid ? LayoutUnit.fromRawValue(value: raw.value) : nil
  }

  func lastRememberedLogicalHeight() -> LayoutUnit? {
    let raw = wk_interop.Element_lastRememberedLogicalHeight(p)
    return raw.is_valid ? LayoutUnit.fromRawValue(value: raw.value) : nil
  }

  func clearLastRememberedLogicalWidth() { wk_interop.Element_clearLastRememberedLogicalWidth(p) }

  func clearLastRememberedLogicalHeight() { wk_interop.Element_clearLastRememberedLogicalHeight(p) }

  func isRelevantToUser() -> Bool { return wk_interop.Element_isRelevantToUser(p) }
}

func isInTopLayerOrBackdrop(style: RenderStyleWrapper, element: ElementWrapper?) -> Bool {
  return (element != nil && element!.isInTopLayer()) || style.pseudoElementType() == .Backdrop
}

// wtf/text/StringCommon.h, for attribute values: WTF's string wrappers have no comparisons yet.
func equalLettersIgnoringASCIICase(_ string: AtomStringWrapper, _ lowercaseLetters: ASCIILiteral)
  -> Bool
{
  let letters = Array(lowercaseLetters.string.utf8)
  let length = string.isNull() ? 0 : string.length()
  if length != UInt32(letters.count) {
    return false
  }
  let characters = string.string()
  for index in 0..<letters.count {
    if toASCIILowerUnchecked(character: characters[UInt32(index)]) != UChar(letters[index]) {
      return false
    }
  }
  return true
}
