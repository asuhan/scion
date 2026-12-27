/*
 * Copyright (C) 2006, 2007 Apple Inc. All rights reserved.
 *           (C) 2008 Torch Mobile Inc. All rights reserved. (http://www.torchmobile.com/)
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

class RenderTextControlWrapper: RenderBlockFlowWrapper {
  override func renderName() -> String { return "RenderTextControl" }

  init(type: `Type`, element: HTMLTextFormControlElementWrapper, style: RenderStyleWrapper) {
    super.init(type: type, element: element, style: style, flags: .IsTextControl)
    assert(isRenderTextControl())
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  func textFormControlElement() -> HTMLTextFormControlElementWrapper {
    assert(isNativeImpl())
    return nodeForNonAnonymous() as! HTMLTextFormControlElementWrapper
  }

  // This convenience function should not be made public because innerTextElement may outlive the render tree.
  func innerTextElement() -> TextControlInnerTextElementWrapper? {
    assert(isNativeImpl())
    return textFormControlElement().innerTextElement()
  }

  func scrollbarThickness() -> Int32 {
    assert(isNativeImpl())
    // FIXME: We should get the size of the scrollbar from the RenderTheme instead.
    return ScrollbarTheme.theme().scrollbarThickness(scrollbarWidth: style().scrollbarWidth())
  }

  override func styleDidChange(diff: StyleDifference, oldStyle: RenderStyleWrapper?) {
    super.styleDidChange(diff: diff, oldStyle: oldStyle)
    guard let innerText = innerTextElement() else { return }
    if let innerTextRenderer = innerText.renderer(), oldStyle != nil {
      // FIXME: The height property of the inner text block style may be mutated by RenderTextControlSingleLine::layout.
      // See if the original has changed before setting it and triggering a layout.
      let newInnerTextStyle = textFormControlElement().createInnerTextStyle(style())
      let oldInnerTextStyle = textFormControlElement().createInnerTextStyle(oldStyle!)
      if newInnerTextStyle != oldInnerTextStyle {
        innerTextRenderer.setStyle(style: newInnerTextStyle)
      } else if diff == .RepaintIfText || diff == .Repaint {
        // Repaint is expected to be propagated down to the shadow tree when non-inherited style property changes
        // (e.g. text-decoration-color) since that's where the value actually takes effect.
        innerTextRenderer.repaint()
      }
    }
    textFormControlElement().updatePlaceholderVisibility()
  }

  func hitInnerTextElement(
    _ result: inout HitTestResultWrapper, _ pointInContainer: LayoutPointWrapper,
    _ accumulatedOffset: LayoutPointWrapper
  ) {
    assert(isNativeImpl())
    let innerText = innerTextElement()!
    if innerText.renderer() == nil {
      return
    }

    let adjustedLocation = accumulatedOffset + location()
    let localPoint =
      pointInContainer
      - toLayoutSize(point: adjustedLocation + innerText.renderBox()!.location())
      + toLayoutSize(point: LayoutPointWrapper(point: scrollPosition()))
    result.setInnerNode(innerText)
    result.setInnerNonSharedNode(innerText)
    result.setLocalPoint(localPoint)
  }

  func scaleEmToUnits(_ x: Int32) -> Float32 {
    assert(isNativeImpl())
    // This matches the unitsPerEm value for MS Shell Dlg and Courier New from the "head" font table.
    let unitsPerEm: Float32 = 2048
    return (style().fontCascade().size() * Float32(x) / unitsPerEm).rounded()
  }

  func getAverageCharWidth() -> Float32 {
    assert(isNativeImpl())
    var width: Float32 = 0
    if style().fontCascade().fastAverageCharWidthIfAvailable(&width) {
      return width
    }

    let ch = UChar(Character("0").asciiValue!)
    let str = StringWrapper(characters: WTF.span(character: ch))
    let font = style().fontCascade()
    let textRun = RenderBlockWrapper.constructTextRun(
      str, style(), ExpansionBehaviorWrapper.allowRightOnly())
    return font.width(run: textRun)
  }

  func preferredContentLogicalWidth(_ charWidth: Float32) -> LayoutUnit {
    fatalError("Not reached")
  }

  func computeControlLogicalHeight(lineHeight: LayoutUnit, nonContentHeight: LayoutUnit)
    -> LayoutUnit
  {
    fatalError("Not reached")
  }

  override func computeLogicalHeight(logicalHeight: LayoutUnit, logicalTop: LayoutUnit)
    -> LogicalExtentComputedValues
  {
    guard let innerText = innerTextElement() else {
      return boxComputeLogicalHeight(logicalHeight: LayoutUnit(), logicalTop: LayoutUnit())
    }

    if style().fieldSizing() == .Content {
      return boxComputeLogicalHeight(logicalHeight: logicalHeight, logicalTop: logicalTop)
    }

    var logicalHeight = logicalHeight
    if let innerTextBox = innerText.renderBox() {
      let nonContentHeight =
        innerTextBox.borderAndPaddingLogicalHeight() + innerTextBox.marginLogicalHeight()
      logicalHeight = computeControlLogicalHeight(
        lineHeight: innerTextBox.lineHeight(
          firstLine: true, direction: .HorizontalLine,
          linePositionMode: .PositionOfInteriorLineBoxes),
        nonContentHeight: nonContentHeight)

      // We are able to have a horizontal scrollbar if the overflow style is scroll, or if its auto and there's no word wrap.
      let style = style()
      let isHorizontalWritingMode = isHorizontalWritingMode()
      let shouldIncludeScrollbarHeight =
        (isHorizontalWritingMode && style.overflowX() == .Scroll)
        || (!isHorizontalWritingMode && style.overflowY() == .Scroll)
      if shouldIncludeScrollbarHeight {
        logicalHeight += scrollbarThickness()
      }

      // FIXME: The logical height of the inner text box should have been added
      // before calling computeLogicalHeight to avoid this hack.
      cacheIntrinsicContentLogicalHeightForFlexItem(height: logicalHeight)

      logicalHeight += borderAndPaddingLogicalHeight()
    }

    return boxComputeLogicalHeight(logicalHeight: logicalHeight, logicalTop: logicalTop)
  }

  override func layoutExcludedChildren(relayoutChildren: Bool) {
    super.layoutExcludedChildren(relayoutChildren: relayoutChildren)

    let placeholder = textFormControlElement().placeholderElement()
    guard let placeholderRenderer = placeholder?.containerRenderer() else {
      return
    }
    placeholderRenderer.setIsExcludedFromNormalLayout(excluded: true)

    if relayoutChildren {
      // The markParents arguments should be false because this function is
      // called from layout() of the parent and the placeholder layout doesn't
      // affect the parent layout.
      placeholderRenderer.setChildNeedsLayout(markParents: .MarkOnlyThis)
    }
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

    if shouldApplySizeOrInlineSizeContainment() {
      if let width = explicitIntrinsicInnerLogicalWidth() {
        minLogicalWidth = width
        maxLogicalWidth = width
      }
      return
    }
    // Use average character width. Matches IE.
    maxLogicalWidth = preferredContentLogicalWidth(getAverageCharWidth())
    if let innerTextRenderBox = innerTextElement() != nil ? innerTextElement()!.renderBox() : nil {
      maxLogicalWidth += innerTextRenderBox.paddingStart() + innerTextRenderBox.paddingEnd()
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
    assert(preferredLogicalWidthsDirty())
    if style().fieldSizing() == .Content {
      super.computePreferredLogicalWidths()
      return
    }

    m_minPreferredLogicalWidth = LayoutUnit(value: 0)
    m_maxPreferredLogicalWidth = LayoutUnit(value: 0)

    if style().logicalWidth().isFixed() && style().logicalWidth().value() >= 0 {
      m_maxPreferredLogicalWidth = adjustContentBoxLogicalWidthForBoxSizing(
        logicalWidth: style().logicalWidth())
      m_minPreferredLogicalWidth = m_maxPreferredLogicalWidth
    } else {
      computeIntrinsicLogicalWidths(
        minLogicalWidth: &m_minPreferredLogicalWidth, maxLogicalWidth: &m_maxPreferredLogicalWidth)
    }

    super.computePreferredLogicalWidths(
      minWidth: style().logicalMinWidth(), maxWidth: style().logicalMaxWidth(),
      borderAndPadding: borderAndPaddingLogicalWidth())

    setPreferredLogicalWidthsDirty(shouldBeDirty: false)
  }

  override func avoidsFloats() -> Bool {
    assert(isNativeImpl())
    return true
  }

  override func addFocusRingRects(
    rects: inout [LayoutRectWrapper], additionalOffset: LayoutPointWrapper,
    paintContainer: RenderLayerModelObjectWrapper? = nil
  ) {
    assert(isNativeImpl())
    if !size().isEmpty() {
      rects.append(LayoutRectWrapper(location: additionalOffset, size: size()))
    }
  }

  override final func canBeProgramaticallyScrolled() -> Bool {
    assert(isNativeImpl())
    return true
  }
}

// Renderer for our inner container, for <search> and others.
// We can't use RenderFlexibleBox directly, because flexboxes have a different
// baseline definition, and then inputs of different types wouldn't line up
// anymore.
final class RenderTextControlInnerContainerWrapper: RenderFlexibleBoxWrapper {
  init(_ element: ElementWrapper, _ style: RenderStyleWrapper) {
    super.init(type: .TextControlInnerContainer, element: element, style: style)
  }

  override init(p: UnsafeMutableRawPointer) { super.init(p: p) }

  override final func baselinePosition(
    baselineType: FontBaseline, firstLine: Bool, direction: LineDirectionMode,
    linePositionMode: LinePositionMode
  ) -> LayoutUnit {
    if !isNativeImpl() {
      return LayoutUnit.fromRawValue(
        value: wk_interop.RenderBoxModelObject_baselinePosition(
          id(), baselineType.rawValue, firstLine, direction.rawValue, linePositionMode.rawValue))
    }
    return blockBaselinePosition(
      baselineType: baselineType, firstLine: firstLine, direction: direction,
      linePositionMode: linePositionMode)
  }

  override func canHaveGeneratedChildren() -> Bool {
    // NB(asuhan): this returns a literal, we can skip the native check
    return false
  }

  override final func firstLineBaseline() -> LayoutUnit? {
    assert(isNativeImpl())
    return blockFirstLineBaseline()
  }

  override final func inlineBlockBaseline(_ direction: LineDirectionMode) -> LayoutUnit? {
    if !isNativeImpl() {
      let baseline = wk_interop.RenderBox_inlineBlockBaseline(id(), direction == .VerticalLine)
      return baseline.is_valid ? LayoutUnit.fromRawValue(value: baseline.value) : nil
    }
    return blockInlineBlockBaseline(direction)
  }

  override func isFlexibleBoxImpl() -> Bool {
    assert(isNativeImpl())
    return true
  }
}
