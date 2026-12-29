/*
 * Copyright (C) 2005-2024 Apple Inc. All rights reserved.
 * Copyright (C) 2014 Google Inc. All rights reserved.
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

private func effectiveRendererForAppearance(renderObject: RenderObjectWrapper)
  -> RenderObjectWrapper?
{
  var renderer: RenderObjectWrapper? = renderObject
  let type = renderObject.style().usedAppearance()

  if type == .SearchFieldCancelButton
    || type == .SwitchTrack
    || type == .SwitchThumb
  {
    let input = renderObject.node()!.shadowHost() ?? renderObject.node()

    renderer = input!.renderer() as? RenderBoxWrapper
  }
  return renderer
}

struct RenderTheme {
  init(_ p: UnsafeMutableRawPointer) { self.p = p }

  // This function is to be implemented in platform-specific theme implementations to hand back the
  // appropriate platform theme.
  static func singleton() -> RenderTheme { return RenderTheme(wk_interop.RenderTheme_singleton()) }

  func fileListDefaultLabel(multipleFilesAllowed: Bool) -> StringWrapper {
    assert(!isNativeImpl())
    return StringWrapper(
      p: wk_interop.RenderTheme_fileListDefaultLabel(p!, multipleFilesAllowed), owner: true)
  }

  func fileListNameForWidth(
    fileList: FileListWrapper?, font: FontCascadeWrapper, width: Int32, multipleFilesAllowed: Bool
  ) -> StringWrapper {
    assert(!isNativeImpl())
    return StringWrapper(
      p: wk_interop.RenderTheme_fileListNameForWidth(
        p!, fileList?.p, font.p!, width, multipleFilesAllowed), owner: true)
  }

  func canCreateControlPartForRenderer(_ renderer: RenderObjectWrapper) -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderTheme_canCreateControlPartForRenderer(p!, wkRenderObject(renderer))
    }
    return false
  }

  func canCreateControlPartForBorderOnly(_ renderer: RenderObjectWrapper) -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderTheme_canCreateControlPartForBorderOnly(p!, wkRenderObject(renderer))
    }
    return false
  }

  func canCreateControlPartForDecorations(_ renderer: RenderObjectWrapper) -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderTheme_canCreateControlPartForDecorations(p!, wkRenderObject(renderer))
    }
    return false
  }

  func createControlPart(_ renderer: RenderObjectWrapper) -> ControlPartWrapper? {
    if !isNativeImpl() {
      guard let part = wk_interop.RenderTheme_createControlPart(p!, wkRenderObject(renderer)) else {
        return nil
      }
      return ControlPartWrapper(adoptRef: part)
    }
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func updateControlPartForRenderer(part: ControlPartWrapper, renderer: RenderObjectWrapper)
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // These methods are called to paint the widget as a background of the RenderObject. A widget's foreground, e.g., the
  // text of a button, is always rendered by the engine itself. The boolean return value indicates
  // whether the CSS border/background should also be painted.
  @discardableResult
  func paint(
    box: RenderBoxWrapper, part: ControlPartWrapper, paintInfo: PaintInfoWrapper,
    rect: LayoutRectWrapper
  ) -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderTheme_paintControlPart(
        p!, wkRenderObject(box), part.p, paintInfo.p!, convertLayoutRect(rect))
    }
    // If painting is disabled, but we aren't updating control tints, then just bail.
    // If we are updating control tints, just schedule a repaint if the theme supports tinting
    // for that control.
    if paintInfo.context().invalidatingControlTints() {
      if controlSupportsTints(o: box) {
        box.repaint()
      }
      return false
    }

    if paintInfo.context().paintingDisabled() {
      return false
    }

    updateControlPartForRenderer(part: part, renderer: box)

    let deviceScaleFactor = box.document().deviceScaleFactor()
    let zoomedRect = snapRectToDevicePixels(rect: rect, pixelSnappingFactor: deviceScaleFactor)
    let borderShape = BorderShape.shapeForBorderRect(
      style: box.style(), borderRect: LayoutRectWrapper(r: zoomedRect))
    let controlStyle = extractControlStyleForRenderer(renderObject: box)
    let context = paintInfo.context()

    context.drawControlPart(
      part: part,
      borderRect: borderShape.deprecatedPixelSnappedRoundedRect(
        deviceScaleFactor: deviceScaleFactor),
      deviceScaleFactor: deviceScaleFactor, style: controlStyle)
    return false
  }

  @discardableResult
  func paint(box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: LayoutRectWrapper) -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderTheme_paint(
        p!, wkRenderObject(box), paintInfo.p!, convertLayoutRect(rect))
    }
    // If painting is disabled, but we aren't updating control tints, then just bail.
    // If we are updating control tints, just schedule a repaint if the theme supports tinting
    // for that control.
    if paintInfo.context().invalidatingControlTints() {
      if controlSupportsTints(o: box) {
        box.repaint()
      }
      return false
    }
    if paintInfo.context().paintingDisabled() {
      return false
    }

    let appearance = box.style().usedAppearance()

    if !canPaint(paintInfo: paintInfo, settings: box.settings(), appearance: appearance) {
      return false
    }

    let integralSnappedRect = snappedIntRect(rect: rect)
    let deviceScaleFactor = box.document().deviceScaleFactor()
    let devicePixelSnappedRect = snapRectToDevicePixels(
      rect: rect, pixelSnappingFactor: deviceScaleFactor)

    switch appearance {
    case .Checkbox:
      return paintCheckbox(box: box, paintInfo: paintInfo, rect: devicePixelSnappedRect)
    case .Radio:
      return paintRadio(box: box, paintInfo: paintInfo, rect: devicePixelSnappedRect)
    case .ColorWell:
      return paintColorWell(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .PushButton, .SquareButton, .DefaultButton, .Button:
      return paintButton(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .Menulist:
      return paintMenuList(
        box: box, paintInfo: paintInfo, devicePixelSnappedRect: devicePixelSnappedRect)
    case .Meter:
      return paintMeter(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .ProgressBar:
      return paintProgressBar(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .SliderHorizontal, .SliderVertical:
      return paintSliderTrack(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .SliderThumbHorizontal, .SliderThumbVertical:
      return paintSliderThumb(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .MenulistButton, .TextField, .TextArea, .Listbox:
      return true
    case .SearchField:
      return paintSearchField(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .SearchFieldCancelButton:
      return paintSearchFieldCancelButton(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .SearchFieldDecoration:
      return paintSearchFieldDecorationPart(
        box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .SearchFieldResultsDecoration:
      return paintSearchFieldResultsDecorationPart(
        box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .SearchFieldResultsButton:
      return paintSearchFieldResultsButton(
        box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .Switch:
      return true
    case .SwitchThumb:
      return paintSwitchThumb(
        renderer: box, paintInfo: paintInfo, devicePixelSnappedRect: devicePixelSnappedRect)
    case .SwitchTrack:
      return paintSwitchTrack(
        renderer: box, paintInfo: paintInfo, devicePixelSnappedRect: devicePixelSnappedRect)
    case .ListButton:
      return paintListButton(
        renderer: box, paintInfo: paintInfo, devicePixelSnappedRect: devicePixelSnappedRect)
    case .None, .Auto, .Base, .InnerSpinButton:
      return true  // We don't support the appearance, so let the normal background/border paint.
    }
  }

  func paintBorderOnly(box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: LayoutRectWrapper)
    -> Bool
  {
    if !isNativeImpl() {
      return wk_interop.RenderTheme_paintBorderOnly(
        p!, wkRenderObject(box), paintInfo.p!, convertLayoutRect(rect))
    }
    if paintInfo.context().paintingDisabled() {
      return false
    }

    let devicePixelSnappedRect = snapRectToDevicePixels(
      rect: rect, pixelSnappingFactor: box.document().deviceScaleFactor())
    // Call the appropriate paint method based off the appearance value.
    switch box.style().usedAppearance() {
    case .TextField:
      return paintTextField(
        box: box, paintInfo: paintInfo, devicePixelSnappedRect: devicePixelSnappedRect)
    case .Listbox, .TextArea:
      return paintTextArea(
        box: box, paintInfo: paintInfo, devicePixelSnappedRect: devicePixelSnappedRect)
    case .MenulistButton, .SearchField:
      return true
    case .None,
      .Auto,
      .Base,
      .Checkbox,
      .Radio,
      .PushButton,
      .SquareButton,
      .ColorWell,
      .DefaultButton,
      .Button,
      .Menulist,
      .Meter,
      .ProgressBar,
      .SliderHorizontal,
      .SliderVertical,
      .SliderThumbHorizontal,
      .SliderThumbVertical,
      .SearchFieldCancelButton,
      .InnerSpinButton,
      .ListButton,
      .SearchFieldDecoration,
      .SearchFieldResultsDecoration,
      .SearchFieldResultsButton,
      .Switch,
      .SwitchThumb,
      .SwitchTrack:
      return false
    }
  }

  func paintDecorations(box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: LayoutRectWrapper)
  {
    if !isNativeImpl() {
      wk_interop.RenderTheme_paintDecorations(
        p!, wkRenderObject(box), paintInfo.p!, convertLayoutRect(rect))
      return
    }
    if paintInfo.context().paintingDisabled() {
      return
    }

    // FIXME: Investigate whether all controls can use a device-pixel-snapped rect
    // rather than an integral-snapped rect.

    let integralSnappedRect = snappedIntRect(rect: rect)
    let devicePixelSnappedRect = snapRectToDevicePixels(
      rect: rect, pixelSnappingFactor: box.document().deviceScaleFactor())

    // Call the appropriate paint method based off the appearance value.
    switch box.style().usedAppearance() {
    case .MenulistButton:
      paintMenuListButtonDecorations(box: box, paintInfo: paintInfo, rect: devicePixelSnappedRect)
    case .TextField:
      paintTextFieldDecorations(box: box, paintInfo: paintInfo, rect: devicePixelSnappedRect)
    case .TextArea:
      paintTextAreaDecorations(box: box, paintInfo: paintInfo, rect: devicePixelSnappedRect)
    case .SquareButton:
      paintSquareButtonDecorations(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .ColorWell:
      paintColorWellDecorations(box: box, paintInfo: paintInfo, rect: devicePixelSnappedRect)
    case .Menulist:
      paintMenuListDecorations(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    case .SliderThumbHorizontal, .SearchField:
      paintSearchFieldDecorations(box: box, paintInfo: paintInfo, rect: integralSnappedRect)
    default:
      break
    }
  }

  func adjustedPaintRect(box: RenderBoxWrapper, paintRect: LayoutRectWrapper) -> LayoutRectWrapper {
    if !isNativeImpl() {
      return convertLayoutRect(
        wk_interop.RenderTheme_adjustedPaintRect(
          p!, wkRenderObject(box), convertLayoutRect(paintRect)))
    }
    return paintRect
  }

  // A method to obtain the baseline position for a "leaf" control.  This will only be used if a baseline
  // position cannot be determined by examining child content. Checkboxes and radio buttons are examples of
  // controls that need to do this.
  func baselinePosition(_ box: RenderBoxWrapper) -> Int32 {
    assert(!isNativeImpl())
    return wk_interop.RenderTheme_baselinePosition(p!, wkRenderObject(box))
  }

  // A method for asking if a control is a container or not.  Leaf controls have to have some special behavior (like
  // the baseline position API above).
  func isControlContainer(_ appearance: StyleAppearance) -> Bool {
    // There are more leaves than this, but we'll patch this function as we add support for
    // more controls.
    return appearance != .Checkbox && appearance != .Radio
  }

  // A method asking if the control changes its tint when the window has focus or not.
  func controlSupportsTints(o: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func adjustRepaintRect(renderer: RenderBoxWrapper, rect: inout FloatRectWrapper) {
    rect = toFloatRect(
      wk_interop.RenderTheme_adjustRepaintRect(p!, wkRenderObject(renderer), toFloatRectRaw(rect)))
  }

  // A method asking if the theme is able to draw the focus ring.
  func supportsFocusRing(style: RenderStyleWrapper) -> Bool {
    if !isNativeImpl() {
      return wk_interop.RenderTheme_supportsFocusRing(p!, style.p!)
    }
    return style.hasUsedAppearance()
      && style.usedAppearance() != .TextField
      && style.usedAppearance() != .TextArea
      && style.usedAppearance() != .MenulistButton
      && style.usedAppearance() != .Listbox
  }

  func supportsLargeFormControls() -> Bool {
    assert(isNativeImpl())
    return false
  }

  // Text selection colors.
  func activeSelectionBackgroundColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_activeSelectionBackgroundColor(p!, UInt32(options.rawValue)))
  }

  func inactiveSelectionBackgroundColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_inactiveSelectionBackgroundColor(p!, UInt32(options.rawValue)))
  }

  func transformSelectionBackgroundColor(color: ColorWrapper, options: StyleColorOptions)
    -> ColorWrapper
  {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_transformSelectionBackgroundColor(
          p!, color.raw(),
          UInt32(options.rawValue)))
  }

  func activeSelectionForegroundColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_activeSelectionForegroundColor(p!, UInt32(options.rawValue)))
  }

  func inactiveSelectionForegroundColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_inactiveSelectionForegroundColor(p!, UInt32(options.rawValue)))
  }

  // List box selection colors
  func activeListBoxSelectionBackgroundColor(_ options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_activeListBoxSelectionBackgroundColor(p!, UInt32(options.rawValue)))
  }

  func activeListBoxSelectionForegroundColor(_ options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_activeListBoxSelectionForegroundColor(p!, UInt32(options.rawValue)))
  }

  func inactiveListBoxSelectionBackgroundColor(_ options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_inactiveListBoxSelectionBackgroundColor(p!, UInt32(options.rawValue))
    )
  }

  func inactiveListBoxSelectionForegroundColor(_ options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_inactiveListBoxSelectionForegroundColor(p!, UInt32(options.rawValue))
    )
  }

  // Highlighting color for search matches.
  func textSearchHighlightColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_textSearchHighlightColor(p!, UInt32(options.rawValue)))
  }

  // Default highlighting color for app highlights.
  func annotationHighlightColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw:
        wk_interop.RenderTheme_annotationHighlightColor(p!, UInt32(options.rawValue)))
  }

  func defaultButtonTextColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(
      raw: wk_interop.RenderTheme_defaultButtonTextColor(p!, UInt32(options.rawValue)))
  }

  func documentMarkerLineColor(renderer: RenderTextWrapper, mode: DocumentMarkerLineStyleMode)
    -> ColorWrapper
  {
    if !isNativeImpl() {
      return ColorWrapper(
        raw:
          wk_interop.RenderTheme_documentMarkerLineColor(
            p!, wkRenderObject(renderer), mode.rawValue))
    }
    let options = renderer.styleColorOptions()

    switch mode {
    case .Spelling:
      return spellingMarkerColor(options: options)
    case .DictationAlternatives, .TextCheckingDictationPhraseWithAlternatives:
      return dictationAlternativesMarkerColor(options: options)
    case .AutocorrectionReplacement:
      return autocorrectionReplacementMarkerColor(renderer: renderer)
    case .Grammar:
      return grammarMarkerColor(options: options)
    }
  }

  func focusRingColor(options: StyleColorOptions) -> ColorWrapper {
    assert(!isNativeImpl())
    return ColorWrapper(raw: wk_interop.RenderTheme_focusRingColor(p!, UInt32(options.rawValue)))
  }

  func minimumMenuListSize(_ style: RenderStyleWrapper) -> Int32 {
    assert(!isNativeImpl())
    return wk_interop.RenderTheme_minimumMenuListSize(p!, style.p!)
  }

  func popupInternalPaddingBox(_ style: RenderStyleWrapper) -> LengthBox {
    assert(!isNativeImpl())
    return LengthBox(raw: wk_interop.RenderTheme_popupInternalPaddingBox(p!, style.p!))
  }

  func popupOptionSupportsTextIndent() -> Bool {
    assert(!isNativeImpl())
    return wk_interop.RenderTheme_popupOptionSupportsTextIndent(p!)
  }

  func progressBarRectForBounds(_ renderProgress: RenderProgressWrapper, _ bounds: IntRect)
    -> IntRect
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func extractControlStyleStatesForRenderer(renderObject: RenderObjectWrapper)
    -> ControlStyle.State
  {
    assert(isNativeImpl())
    if let renderer = effectiveRendererForAppearance(renderObject: renderObject) {
      return extractControlStyleStatesForRendererInternal(renderer: renderer)
    }
    return []
  }

  private func extractControlStyleForRenderer(renderObject: RenderObjectWrapper) -> ControlStyle {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func canPaint(paintInfo: PaintInfoWrapper, settings: SettingsWrapper, appearance: StyleAppearance)
    -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintCheckbox(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: FloatRectWrapper)
    -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintRadio(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: FloatRectWrapper)
    -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintButton(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintColorWell(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect) -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintColorWellDecorations(
    box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: FloatRectWrapper
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintTextField(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, devicePixelSnappedRect: FloatRectWrapper
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintTextFieldDecorations(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: FloatRectWrapper
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintTextArea(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, devicePixelSnappedRect: FloatRectWrapper
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintTextAreaDecorations(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: FloatRectWrapper
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintMenuList(
    box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, devicePixelSnappedRect: FloatRectWrapper
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintMenuListDecorations(
    box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintMenuListButtonDecorations(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: FloatRectWrapper
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSquareButtonDecorations(
    box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintMeter(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintProgressBar(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect)
    -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSliderTrack(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect)
    -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSliderThumb(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect)
    -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSearchField(box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect)
    -> Bool
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSearchFieldDecorations(
    box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSearchFieldCancelButton(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: IntRect
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSearchFieldDecorationPart(
    box: RenderObjectWrapper, paintInfo: PaintInfoWrapper, rect: IntRect
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSearchFieldResultsDecorationPart(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: IntRect
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSearchFieldResultsButton(
    box: RenderBoxWrapper, paintInfo: PaintInfoWrapper, rect: IntRect
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSwitchThumb(
    renderer: RenderObjectWrapper, paintInfo: PaintInfoWrapper,
    devicePixelSnappedRect: FloatRectWrapper
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintSwitchTrack(
    renderer: RenderObjectWrapper, paintInfo: PaintInfoWrapper,
    devicePixelSnappedRect: FloatRectWrapper
  ) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func paintListButton(
    renderer: RenderObjectWrapper, paintInfo: PaintInfoWrapper,
    devicePixelSnappedRect: FloatRectWrapper
  ) -> Bool {
    return true
  }

  private func extractControlStyleStatesForRendererInternal(renderer: RenderObjectWrapper)
    -> ControlStyle.State
  {
    assert(isNativeImpl())
    var states = ControlStyle.State()
    if isHovered(renderer: renderer) {
      states.update(with: .Hovered)
      if isSpinUpButtonPartHovered(renderer: renderer) {
        states.update(with: .SpinUp)
      }
    }
    if isPressed(renderer: renderer) {
      states.update(with: .Pressed)
      if isSpinUpButtonPartPressed(renderer: renderer) {
        states.update(with: .SpinUp)
      }
    }
    if isFocused(renderer: renderer) && renderer.style().outlineStyleIsAuto() == .On {
      states.update(with: .Focused)
    }
    if isEnabled(renderer: renderer) {
      states.update(with: .Enabled)
    }
    if isChecked(renderer: renderer) {
      states.update(with: .Checked)
    }
    if isDefault(o: renderer) {
      states.update(with: .Default)
    }
    if isWindowActive(renderer: renderer) {
      states.update(with: .WindowActive)
    }
    if isIndeterminate(renderer: renderer) {
      states.update(with: .Indeterminate)
    }
    if isPresenting(renderer: renderer) {
      states.update(with: .Presenting)
    }
    if useFormSemanticContext {
      states.update(with: .FormSemanticContext)
    }
    if renderer.useDarkAppearance() {
      states.update(with: .DarkAppearance)
    }
    if !renderer.style().isLeftToRightDirection() {
      states.update(with: .RightToLeft)
    }
    if supportsLargeFormControls() {
      states.update(with: .LargeControls)
    }
    if isReadOnlyControl(renderer: renderer) {
      states.update(with: .ReadOnly)
    }
    if !renderer.style().isHorizontalWritingMode() {
      states.update(with: .VerticalWritingMode)
    }
    return states
  }

  private func isWindowActive(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isChecked(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isIndeterminate(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isEnabled(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isFocused(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isPressed(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isSpinUpButtonPartPressed(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isHovered(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isSpinUpButtonPartHovered(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isPresenting(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isReadOnlyControl(renderer: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isDefault(o: RenderObjectWrapper) -> Bool {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func autocorrectionReplacementMarkerColor(renderer: RenderTextWrapper) -> ColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func spellingMarkerColor(options: StyleColorOptions) -> ColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func dictationAlternativesMarkerColor(options: StyleColorOptions) -> ColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func grammarMarkerColor(options: StyleColorOptions) -> ColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func isNativeImpl() -> Bool { return p == nil }

  private let useFormSemanticContext = false

  private let p: UnsafeMutableRawPointer?
}
