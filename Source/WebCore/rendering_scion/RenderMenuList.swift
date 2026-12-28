/*
 * This file is part of the select element renderer in WebCore.
 *
 * Copyright (C) 2010 Nokia Corporation and/or its subsidiary(-ies).
 * Copyright (C) 2006, 2007, 2008, 2009, 2010, 2011, 2015 Apple Inc. All rights reserved.
 *               2009 Torch Mobile Inc. All rights reserved. (http://www.torchmobile.com/)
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

import Foundation
import wk_interop

// TODO(asuhan): inherit from PopupMenuClient as well
final class RenderMenuListWrapper: RenderFlexibleBoxWrapper {
  override func renderName() -> String { return "RenderMenuList" }

  init(element: HTMLSelectElementWrapper, style: RenderStyleWrapper) {
    super.init(type: .MenuList, element: element, style: style)
    assert(isRenderMenuList())
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  func selectElement() -> HTMLSelectElementWrapper {
    assert(isNativeImpl())
    return nodeForNonAnonymous() as! HTMLSelectElementWrapper
  }

  func innerRenderer() -> RenderBlockWrapper? {
    assert(isNativeImpl())
    return innerBlock
  }

  func setInnerRenderer(innerRenderer: RenderBlockWrapper) {
    assert(isNativeImpl())
    assert(innerBlock == nil)
    innerBlock = innerRenderer
    adjustInnerStyle()
  }

  func setOptionsChanged(_ changed: Bool) {
    assert(isNativeImpl())
    needsOptionsWidthUpdate = changed
  }

  // Not an override: upstream hides RenderElement::didAttachChild(), and only
  // RenderTreeBuilder::FormControls calls this one.
  func didAttachChild(_ child: RenderObjectWrapper, _ beforeChild: RenderObjectWrapper?) {
    assert(isNativeImpl())
    if let cache = document().existingAXObjectCache() {
      cache.childrenChanged(renderer: self, changedChild: child)
    }
  }

  func updateFromElement() {
    assert(isNativeImpl())
    if needsOptionsWidthUpdate {
      updateOptionsWidth()
      needsOptionsWidthUpdate = false
    }

    // TODO(asuhan): show the popup natively; it is never visible until then.
    setTextFromOption(selectElement().selectedIndex())
  }

  private func setTextFromOption(_ optionIndex: Int32) {
    let listItems = selectElement().listItems()
    let size = Int32(listItems.count)

    let i = selectElement().optionToListIndex(optionIndex)
    var text = emptyString()
    if i >= 0 && i < size {
      if let option = listItems[listItems.startIndex + Int(i)] as? HTMLOptionElementWrapper {
        text = option.textIndentedToRespectGroupLabel()
        let style = option.computedStyleForEditability()
        optionStyle = style != nil ? RenderStyleWrapper.clone(style: style!) : nil
      }
    }

    setText(text.trim(deprecatedIsSpaceOrNewline))
    didUpdateActiveOption(optionIndex)
  }

  private func setText(_ s: StringWrapper) {
    let textToUse = s.isEmpty() ? StringWrapper(ASCIILiteral("\n")) : s

    if let buttonText {
      buttonText.setText(newContent: textToUse, force: true)
      buttonText.dirtyLegacyLineBoxes(fullLayout: false)
    } else {
      let newButtonText = wk_interop.RenderText_createAnonymous(document().p, textToUse.p)!
      buttonText = (createRenderObjectWrapperOrNative(newButtonText) as! RenderTextWrapper)
      // FIXME: This mutation should go through the normal RenderTreeBuilder path.
      wk_interop.RenderTreeBuilder_attach(getWk(), newButtonText)
    }

    adjustInnerStyle()
  }

  func text() -> StringWrapper {
    assert(isNativeImpl())
    return buttonText?.text() ?? StringWrapper()
  }

  private func didUpdateActiveOption(_ optionIndex: Int32) {
    if !AXObjectCacheWrapper.accessibilityEnabled() {
      return
    }

    guard let axCache = document().existingAXObjectCache() else { return }

    if lastActiveIndex == optionIndex {
      return
    }
    lastActiveIndex = optionIndex

    let listIndex = selectElement().optionToListIndex(optionIndex)
    if listIndex < 0 || listIndex >= Int32(selectElement().listItems().count) {
      return
    }

    wk_interop.AXObjectCache_menuListDidUpdateActiveOption(axCache.p, getWk(), optionIndex)
  }

  override func createsAnonymousWrapper() -> Bool { return true }

  override func canHaveGeneratedChildren() -> Bool {
    // NB(asuhan): this returns a literal, we can skip the native check
    return false
  }

  override func firstLineBaseline() -> LayoutUnit? { return blockFirstLineBaseline() }

  override func controlClipRect(additionalOffset: LayoutPointWrapper) -> LayoutRectWrapper {
    // Clip to the intersection of the content box and the content box for the inner box
    // This will leave room for the arrows which sit in the inner box padding,
    // and if the inner box ever spills out of the outer box, that will get clipped too.
    let outerBox = LayoutRectWrapper(
      x: additionalOffset.x + borderLeft() + paddingLeft(),
      y: additionalOffset.y + borderTop() + paddingTop(),
      width: contentWidth(),
      height: contentHeight())

    let innerBox = LayoutRectWrapper(
      x: additionalOffset.x + innerBlock!.x() + innerBlock!.paddingLeft(),
      y: additionalOffset.y + innerBlock!.y() + innerBlock!.paddingTop(),
      width: innerBlock!.contentWidth(),
      height: innerBlock!.contentHeight())

    return intersection(a: outerBox, b: innerBox)
  }

  override func hasControlClip() -> Bool {
    assert(isNativeImpl())
    return true
  }

  override func computeIntrinsicLogicalWidths(
    minLogicalWidth: inout LayoutUnit, maxLogicalWidth: inout LayoutUnit
  ) {
    // FIXME: Fix field-sizing: content with size containment
    // https://bugs.webkit.org/show_bug.cgi?id=269169
    if style().fieldSizing() == .Content {
      return super.computeIntrinsicLogicalWidths(
        minLogicalWidth: &minLogicalWidth, maxLogicalWidth: &maxLogicalWidth)
    }

    maxLogicalWidth = LayoutUnit(
      value: shouldApplySizeContainment()
        ? theme().minimumMenuListSize(style())
        : max(optionsWidth, theme().minimumMenuListSize(style())))
    maxLogicalWidth += innerBlock!.paddingStart() + innerBlock!.paddingEnd()
    if shouldApplySizeOrInlineSizeContainment(),
      let logicalWidth = explicitIntrinsicInnerLogicalWidth()
    {
      maxLogicalWidth = logicalWidth
    }
    let logicalWidth = style().logicalWidth()
    if logicalWidth.isCalculated() {
      let zero = LayoutUnit(value: UInt64(0))
      minLogicalWidth = max(zero, valueForLength(length: logicalWidth, maximumValue: zero))
    } else if !logicalWidth.isPercent() {
      minLogicalWidth = maxLogicalWidth
    }
  }

  override func computePreferredLogicalWidths() {
    if style().fieldSizing() == .Content {
      super.computePreferredLogicalWidths()
      return
    }

    m_minPreferredLogicalWidth = LayoutUnit(value: 0)
    m_maxPreferredLogicalWidth = LayoutUnit(value: 0)

    if style().logicalWidth().isFixed() && style().logicalWidth().value() > 0 {
      m_maxPreferredLogicalWidth = adjustContentBoxLogicalWidthForBoxSizing(
        logicalWidth: style().logicalWidth())
      m_minPreferredLogicalWidth = m_maxPreferredLogicalWidth
    } else {
      computeIntrinsicLogicalWidths(
        minLogicalWidth: &m_minPreferredLogicalWidth, maxLogicalWidth: &m_maxPreferredLogicalWidth)
    }

    super.computePreferredLogicalWidths(
      style().logicalMinWidth(), style().logicalMaxWidth(),
      style().isHorizontalWritingMode()
        ? horizontalBorderAndPaddingExtent() : verticalBorderAndPaddingExtent())

    setPreferredLogicalWidthsDirty(shouldBeDirty: false)
  }

  override func styleDidChange(diff: StyleDifference, oldStyle: RenderStyleWrapper?) {
    styleDidChangeRenderBlock(diff: diff, oldStyle: oldStyle)

    if innerBlock != nil {  // RenderBlock handled updating the anonymous block's style.
      adjustInnerStyle()
    }

    let fontChanged = oldStyle == nil || oldStyle!.fontCascade() != style().fontCascade()
    if fontChanged {
      updateOptionsWidth()
      needsOptionsWidthUpdate = false
    }
  }

  override func hasLineIfEmpty() -> Bool {
    assert(isNativeImpl())
    return true
  }

  override final func baselinePosition(
    baselineType: FontBaseline, firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode
  ) -> LayoutUnit {
    // Flexbox defines baselines differently than regular blocks.
    // For backwards compatibility, menulists need to do the regular block behavior.
    if isNativeImpl() {
      return blockBaselinePosition(
        baselineType: baselineType, firstLine: firstLine, direction: direction,
        linePositionMode: linePositionMode)
    }
    return LayoutUnit.fromRawValue(
      value: wk_interop.RenderBoxModelObject_baselinePosition(
        id(), baselineType.rawValue, firstLine, direction.rawValue, linePositionMode.rawValue))
  }

  override final func inlineBlockBaseline(_ direction: LineDirectionMode) -> LayoutUnit? {
    if isNativeImpl() {
      return blockInlineBlockBaseline(direction)
    }
    let baseline = wk_interop.RenderBox_inlineBlockBaseline(id(), direction == .VerticalLine)
    return baseline.is_valid ? LayoutUnit.fromRawValue(value: baseline.value) : nil
  }

  private func adjustInnerStyle() {
    let innerStyle = innerBlock!.mutableStyle()
    innerStyle.setFlexGrow(1)
    innerStyle.setFlexShrink(1)
    // min-width: 0; is needed for correct shrinking.
    innerStyle.setLogicalMinWidth(Length(value: Int32(0), type: .Fixed))
    // Use margin:auto instead of align-items:center to get safe centering, i.e.
    // when the content overflows, treat it the same as align-items: flex-start.
    // But we only do that for the cases where html.css would otherwise use center.
    if style().alignItems().position == .Center {
      innerStyle.setMarginBefore(Length())
      innerStyle.setMarginAfter(Length())

      innerStyle.setAlignSelfPosition(.FlexStart)
    }

    var paddingBox = theme().popupInternalPaddingBox(style())
    if !style().isHorizontalWritingMode() {
      paddingBox = LengthBox(
        top: Int32(paddingBox.left().value()), right: Int32(paddingBox.top().value()),
        bottom: Int32(paddingBox.right().value()), left: Int32(paddingBox.bottom().value()))
    }
    innerStyle.setPaddingBox(paddingBox)

    if document().page()!.chrome().selectItemWritingDirectionIsNatural() {
      // Items in the popup will not respect the CSS text-align and direction properties,
      // so we must adjust our own style to match.
      innerStyle.setTextAlign(.Left)
      let direction: TextDirection =
        (buttonText != nil && buttonText!.text().defaultWritingDirection() == .U_RIGHT_TO_LEFT)
        ? .RTL : .LTR
      innerStyle.setDirection(direction)
    } else if optionStyle != nil  // TODO(asuhan): add iOS support
      && document().page()!.chrome().selectItemAlignmentFollowsMenuWritingDirection()
    {
      if optionStyle!.direction() != innerStyle.direction()
        || optionStyle!.unicodeBidi() != innerStyle.unicodeBidi()
      {
        innerBlock!.setNeedsLayoutAndPrefWidthsRecalc()
      }
      innerStyle.setTextAlign(style().isLeftToRightDirection() ? .Left : .Right)
      innerStyle.setDirection(optionStyle!.direction())
      innerStyle.setUnicodeBidi(v: optionStyle!.unicodeBidi())
    }

    if innerBlock?.layoutBox() == nil {
      return
    }
    if let inlineFormattingContextRoot = innerBlock as? RenderBlockFlowWrapper {
      inlineFormattingContextRoot.inlineLayout()?.rootStyleWillChange(
        root: inlineFormattingContextRoot, newStyle: innerStyle)
    }
    if let lineLayout = LayoutIntegration.LineLayout.containing(renderer: innerBlock!) {
      lineLayout.styleWillChange(renderer: innerBlock!, newStyle: innerStyle, diff: .Layout)
    }
    LayoutIntegration.LineLayout.updateStyle(innerBlock!)
    for child: RenderTextWrapper in childrenOfType(parent: innerBlock!) {
      LayoutIntegration.LineLayout.updateStyle(child)
    }
  }

  private func updateOptionsWidth() {
    var maxOptionWidth: Float32 = 0
    let listItems = selectElement().listItems()

    for listItem in listItems {
      guard let option = listItem as? HTMLOptionElementWrapper else { continue }

      var text = option.textIndentedToRespectGroupLabel()
      text = applyTextTransform(style(), text, UChar(Character(" ").asciiValue!))
      if theme().popupOptionSupportsTextIndent() {
        // Add in the option's text indent.  We can't calculate percentage values for now.
        var optionWidth: Float32 = 0
        if let optionStyle = option.computedStyleForEditability() {
          optionWidth += minimumValueForLength(length: optionStyle.textIndent(), maximumValue: 0)
        }
        if !text.isEmpty() {
          let font = style().fontCascade()
          let run = RenderBlockWrapper.constructTextRun(text, style())
          optionWidth += font.width(run: run)
        }
        maxOptionWidth = max(maxOptionWidth, optionWidth)
      } else if !text.isEmpty() {
        let font = style().fontCascade()
        let run = RenderBlockWrapper.constructTextRun(text, style())
        maxOptionWidth = max(maxOptionWidth, font.width(run: run))
      }
    }

    let width = Int32(ceilf(maxOptionWidth))
    if optionsWidth == width {
      return
    }

    optionsWidth = width
    if parent() != nil {
      setNeedsLayoutAndPrefWidthsRecalc()
    }
  }

  override func isFlexibleBoxImpl() -> Bool {
    assert(isNativeImpl())
    return true
  }

  private weak var buttonText: RenderTextWrapper? = nil
  private var innerBlock: RenderBlockWrapper? = nil

  private var needsOptionsWidthUpdate = true
  private var optionsWidth: Int32 = 0

  private var lastActiveIndex: Int32? = nil

  private var optionStyle: RenderStyleWrapper? = nil
}
