/*
 * Copyright (C) 2003-2023 Apple Inc. All rights reserved.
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
 * THIS SOFTWARE IS PROVIDED BY APPLE INC. AND ITS CONTRIBUTORS ``AS IS''
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO,
 * THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL APPLE INC. OR ITS CONTRIBUTORS
 * BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF
 * THE POSSIBILITY OF SUCH DAMAGE.
 */

import wk_interop

func toFloatRectRaw(_ rect: FloatRectWrapper) -> FloatRectRaw {
  return FloatRectRaw(x: rect.x(), y: rect.y(), width: rect.width(), height: rect.height())
}

func toFloatRect(_ rect: FloatRectRaw) -> FloatRectWrapper {
  return FloatRectWrapper(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
}

class GraphicsContextWrapper {
  init(_ p: UnsafeMutableRawPointer) { self.p = p }

  init() {
    // TODO(asuhan): implement this
    self.p = nil
  }

  func paintingDisabled() -> Bool { return wk_interop.GraphicsContext_paintingDisabled(p!) }

  func performingPaintInvalidation() -> Bool {
    return wk_interop.GraphicsContext_performingPaintInvalidation(p!)
  }

  func invalidatingControlTints() -> Bool {
    return wk_interop.GraphicsContext_invalidatingControlTints(p!)
  }

  func invalidatingImagesWithAsyncDecodes() -> Bool {
    return wk_interop.GraphicsContext_invalidatingImagesWithAsyncDecodes(p!)
  }

  func detectingContentfulPaint() -> Bool {
    return wk_interop.GraphicsContext_detectingContentfulPaint(p!)
  }

  func fillColor() -> ColorWrapper {
    let c = wk_interop.GraphicsContext_fillColor(p!)
    return ColorWrapper(SRGBA(red: c.red, green: c.green, blue: c.blue, alpha: c.alpha))
  }

  func fillGradient() -> GradientWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func fillGradientSpaceTransform() -> AffineTransform {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func fillPattern() -> PatternWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setFillColor(color: ColorWrapper) {
    let srgba = color.toSRGBA()
    wk_interop.GraphicsContext_setFillColor(
      p!, SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha))
  }

  func setFillPattern(pattern: PatternWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setFillRule(fillRule: WindRule) {
    wk_interop.GraphicsContext_setFillRule(p!, fillRule.rawValue)
  }

  func strokeColor() -> ColorWrapper {
    let c = wk_interop.GraphicsContext_strokeColor(p!)
    return ColorWrapper(SRGBA(red: c.red, green: c.green, blue: c.blue, alpha: c.alpha))
  }

  func strokeGradient() -> GradientWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func strokeGradientSpaceTransform() -> AffineTransform {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func strokePattern() -> PatternWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setStrokeColor(color: ColorWrapper) {
    let srgba = color.toSRGBA()
    wk_interop.GraphicsContext_setStrokeColor(
      p!, SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha))
  }

  func strokeThickness() -> Float32 { return wk_interop.GraphicsContext_strokeThickness(p!) }

  func setStrokeThickness(thickness: Float32) {
    wk_interop.GraphicsContext_setStrokeThickness(p!, thickness)
  }

  func strokeStyle() -> StrokeStyle {
    return StrokeStyle(rawValue: wk_interop.GraphicsContext_strokeStyle(p!))!
  }

  func setStrokeStyle(style: StrokeStyle) {
    wk_interop.GraphicsContext_setStrokeStyle(p!, style.rawValue)
  }

  func setDropShadow(dropShadow: GraphicsDropShadow) {
    // Colors cross the bridge as 8-bit sRGBA, like setFillColor and setStrokeColor.
    let srgba = dropShadow.color.toSRGBA()
    wk_interop.GraphicsContext_setDropShadow(
      p!, dropShadow.offset.width, dropShadow.offset.height, dropShadow.radius,
      SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha),
      dropShadow.radiusMode == .Legacy, dropShadow.opacity)
  }

  func clearDropShadow() { wk_interop.GraphicsContext_clearDropShadow(p!) }

  func compositeOperation() -> CompositeOperator {
    return CompositeOperator(rawValue: wk_interop.GraphicsContext_compositeOperation(p!))!
  }

  func setCompositeOperation(operation: CompositeOperator, blendMode: BlendMode = .Normal) {
    wk_interop.GraphicsContext_setCompositeOperation(p!, operation.rawValue, blendMode.rawValue)
  }

  func alpha() -> Float32 { return wk_interop.GraphicsContext_alpha(p!) }

  func setAlpha(alpha: Float32) { wk_interop.GraphicsContext_setAlpha(p!, alpha) }

  func textDrawingMode() -> TextDrawingModeFlags {
    return TextDrawingModeFlags(rawValue: wk_interop.GraphicsContext_textDrawingMode(p!))
  }

  func setTextDrawingMode(textDrawingMode: TextDrawingModeFlags) {
    wk_interop.GraphicsContext_setTextDrawingMode(p!, textDrawingMode.rawValue)
  }

  func imageInterpolationQuality() -> InterpolationQuality {
    return InterpolationQuality(rawValue: wk_interop.GraphicsContext_imageInterpolationQuality(p!))!
  }

  func setImageInterpolationQuality(_ imageInterpolationQuality: InterpolationQuality) {
    wk_interop.GraphicsContext_setImageInterpolationQuality(p!, imageInterpolationQuality.rawValue)
  }

  func shouldAntialias() -> Bool { return wk_interop.GraphicsContext_shouldAntialias(p!) }

  func setShouldAntialias(shouldAntialias: Bool) {
    wk_interop.GraphicsContext_setShouldAntialias(p!, shouldAntialias)
  }

  // Normally CG enables subpixel-quantization because it improves the performance of aligning glyphs.
  // In some cases we have to disable to to ensure a high-quality output of the glyphs.
  func shouldSubpixelQuantizeFonts() -> Bool {
    return wk_interop.GraphicsContext_shouldSubpixelQuantizeFonts(p!)
  }

  func setShouldSubpixelQuantizeFonts(shouldSubpixelQuantizeFonts: Bool) {
    wk_interop.GraphicsContext_setShouldSubpixelQuantizeFonts(p!, shouldSubpixelQuantizeFonts)
  }

  func setDrawLuminanceMask(drawLuminanceMask: Bool) {
    wk_interop.GraphicsContext_setDrawLuminanceMask(p!, drawLuminanceMask)
  }

  func save(purpose: GraphicsContextState.Purpose = .SaveRestore) {
    wk_interop.GraphicsContext_save(p!, purpose.rawValue)
  }

  func restore(purpose: GraphicsContextState.Purpose = .SaveRestore) {
    wk_interop.GraphicsContext_restore(p!, purpose.rawValue)
  }

  func adjustLineToPixelBoundaries(
    p1: inout FloatPoint, p2: inout FloatPoint, strokeWidth: Float32, penStyle: StrokeStyle
  ) {
    let pair = wk_interop.GraphicsContext_adjustLineToPixelBoundaries(
      p!, FloatPointRaw(x: p1.x, y: p1.y), FloatPointRaw(x: p2.x, y: p2.y), strokeWidth,
      penStyle.rawValue)
    p1 = FloatPoint(x: pair.p1.x, y: pair.p1.y)
    p2 = FloatPoint(x: pair.p2.x, y: pair.p2.y)
  }

  // These draw methods will do both stroking and filling.
  // FIXME: ...except drawRect(), which fills properly but always strokes
  // using a 1-pixel stroke inset from the rect borders (of the correct
  // stroke color).
  func drawRect(rect: FloatRectWrapper, borderThickness: Float32 = 1) {
    wk_interop.GraphicsContext_drawRect(p!, toFloatRectRaw(rect), borderThickness)
  }

  // This is only used to draw borders, so we should not draw shadows.
  func drawLine(point1: FloatPoint, point2: FloatPoint) {
    wk_interop.GraphicsContext_drawLine(
      p!, FloatPointRaw(x: point1.x, y: point1.y), FloatPointRaw(x: point2.x, y: point2.y))
  }

  func fillPath(path: PathWrapper) {
    wk_interop.GraphicsContext_fillPath(p!, path.interop())
  }

  func strokePath(path: PathWrapper) {
    wk_interop.GraphicsContext_strokePath(p!, path.interop())
  }

  func fillEllipse(_ ellipse: FloatRectWrapper) {
    wk_interop.GraphicsContext_fillEllipse(p!, toFloatRectRaw(ellipse))
  }

  func strokeEllipse(_ ellipse: FloatRectWrapper) {
    wk_interop.GraphicsContext_strokeEllipse(p!, toFloatRectRaw(ellipse))
  }

  enum RequiresClipToRect {
    case No
    case Yes
  }

  func fillRect(_ rect: FloatRectWrapper, _ requiresClipToRect: RequiresClipToRect = .Yes) {
    wk_interop.GraphicsContext_fillRectWithClipping(
      p!, toFloatRectRaw(rect), requiresClipToRect == .Yes)
  }

  func fillRect(rect: FloatRectWrapper, color: ColorWrapper) {
    let srgba = color.toSRGBA()
    wk_interop.GraphicsContext_fillRect(
      p!, toFloatRectRaw(rect),
      SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha))
  }

  func fillRect(
    _ rect: FloatRectWrapper, _ gradient: GradientWrapper,
    _ gradientSpaceTransform: AffineTransform, _ requiresClipToRect: RequiresClipToRect = .Yes
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func fillRect(
    rect: FloatRectWrapper, color: ColorWrapper, op: CompositeOperator,
    blendMode: BlendMode = .Normal
  ) {
    let srgba = color.toSRGBA()
    wk_interop.GraphicsContext_fillRectComposite(
      p!, toFloatRectRaw(rect),
      SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha),
      op.rawValue, blendMode.rawValue)
  }

  func fillRoundedRect(rect: FloatRoundedRect, color: ColorWrapper, blendMode: BlendMode = .Normal)
  {
    let srgba = color.toSRGBA()
    wk_interop.GraphicsContext_fillRoundedRect(
      p!, convertFloatRoundedRect(rect),
      SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha),
      blendMode.rawValue)
  }

  func fillRectWithRoundedHole(
    rect: FloatRectWrapper, roundedHoleRect: FloatRoundedRect, color: ColorWrapper
  ) {
    let srgba = color.toSRGBA()
    wk_interop.GraphicsContext_fillRectWithRoundedHole(
      p!, toFloatRectRaw(rect), convertFloatRoundedRect(roundedHoleRect),
      SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha))
  }

  func clearRect(rect: FloatRectWrapper) {
    wk_interop.GraphicsContext_clearRect(p!, toFloatRectRaw(rect))
  }

  func strokeRect(_ rect: FloatRectWrapper, _ lineWidth: Float32) {
    wk_interop.GraphicsContext_strokeRect(p!, toFloatRectRaw(rect), lineWidth)
  }

  func setLineCap(lineCap: LineCap) { wk_interop.GraphicsContext_setLineCap(p!, lineCap.rawValue) }

  func setLineDash(dashArray: DashArray, dashOffset: Float32) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setLineJoin(lineJoin: LineJoin) {
    wk_interop.GraphicsContext_setLineJoin(p!, lineJoin.rawValue)
  }

  func setMiterLimit(miter: Float32) { wk_interop.GraphicsContext_setMiterLimit(p!, miter) }

  func createScaledImageBuffer(
    _ rect: FloatRectWrapper, _ scale: FloatSize = FloatSize(width: 1, height: 1),
    _ colorSpace: DestinationColorSpace = DestinationColorSpace.SRGB(),
    _ renderingMode: RenderingMode? = nil, _ renderingMethod: RenderingMethod? = nil
  ) -> ImageBufferWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func createAlignedImageBuffer(
    _ size: FloatSize, _ colorSpace: DestinationColorSpace = DestinationColorSpace.SRGB(),
    _ renderingMethod: RenderingMethod? = nil
  ) -> ImageBufferWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  @discardableResult
  func drawImage(
    _ image: ImageWrapper, _ destination: FloatRectWrapper,
    _ imagePaintingOptions: ImagePaintingOptionsWrapper = ImagePaintingOptionsWrapper(
      ImageOrientation(orientation: .FromImage))
  ) -> ImageDrawResult {
    let options = imagePaintingOptions
    let optionsRaw = ImagePaintingOptionsRaw(
      compositeOperator: options.compositeOperator.rawValue, blendMode: options.blendMode.rawValue,
      decodingMode: options.decodingMode.rawValue, orientation: options.orientation.rawValue,
      interpolationQuality: options.interpolationQuality.rawValue,
      allowImageSubsampling: options.allowImageSubsampling.rawValue,
      showDebugBackground: options.showDebugBackground.rawValue)
    return ImageDrawResult(
      rawValue: wk_interop.GraphicsContext_drawImage(
        p!, image.p, toFloatRectRaw(destination), optionsRaw))!
  }

  func drawImage(
    _ image: ImageWrapper, _ destination: FloatRectWrapper, _ source: FloatRectWrapper,
    _ imagePaintingOptions: ImagePaintingOptionsWrapper = ImagePaintingOptionsWrapper(
      ImageOrientation(orientation: .FromImage))
  ) -> ImageDrawResult {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func drawTiledImage(
    image: ImageWrapper, destination: FloatRectWrapper, source: FloatPoint, tileSize: FloatSize,
    spacing: FloatSize, options: ImagePaintingOptionsWrapper = ImagePaintingOptionsWrapper()
  ) -> ImageDrawResult {
    let optionsRaw = ImagePaintingOptionsRaw(
      compositeOperator: options.compositeOperator.rawValue, blendMode: options.blendMode.rawValue,
      decodingMode: options.decodingMode.rawValue, orientation: options.orientation.rawValue,
      interpolationQuality: options.interpolationQuality.rawValue,
      allowImageSubsampling: options.allowImageSubsampling.rawValue,
      showDebugBackground: options.showDebugBackground.rawValue)
    return ImageDrawResult(
      rawValue: wk_interop.GraphicsContext_drawTiledImage(
        p!, image.p, toFloatRectRaw(destination), FloatPointRaw(x: source.x, y: source.y),
        FloatSizeRaw(width: tileSize.width, height: tileSize.height),
        FloatSizeRaw(width: spacing.width, height: spacing.height), optionsRaw))!
  }

  func drawImageBuffer(
    _ image: ImageBufferWrapper, _ destination: FloatRectWrapper,
    _ imagePaintingOptions: ImagePaintingOptionsWrapper = ImagePaintingOptionsWrapper()
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func drawControlPart(
    part: ControlPartWrapper, borderRect: FloatRoundedRect, deviceScaleFactor: Float32,
    style: ControlStyle
  ) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func clip(rect: FloatRectWrapper) { wk_interop.GraphicsContext_clip(p!, toFloatRectRaw(rect)) }

  func clipRoundedRect(rect: FloatRoundedRect) {
    wk_interop.GraphicsContext_clipRoundedRect(p!, convertFloatRoundedRect(rect))
  }

  func clipOut(rect: FloatRectWrapper) {
    wk_interop.GraphicsContext_clipOut(p!, toFloatRectRaw(rect))
  }

  func clipOutRoundedRect(rect: FloatRoundedRect) {
    wk_interop.GraphicsContext_clipOutRoundedRect(p!, convertFloatRoundedRect(rect))
  }

  func clipPath(path: PathWrapper, clipRule: WindRule = .EvenOdd) {
    wk_interop.GraphicsContext_clipPath(p!, path.interop(), clipRule == .EvenOdd)
  }

  func clipToImageBuffer(_ imageBuffer: ImageBufferWrapper, _ destRect: FloatRectWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  @discardableResult
  func drawText(
    font: FontCascadeWrapper, run: TextRunWrapper, point: FloatPoint,
    from: UInt32 = 0, to: UInt32? = nil
  ) -> FloatSize {
    let size = wk_interop.GraphicsContext_drawText(
      p!, font.p!, run.p!, FloatPointRaw(x: point.x, y: point.y), from,
      OptionalUIntRaw(value: to ?? 0, is_valid: to != nil))
    return FloatSize(width: size.width, height: size.height)
  }

  func drawBidiText(
    font: FontCascadeWrapper, run: TextRunWrapper, point: FloatPoint,
    customFontNotReadyAction: FontCascadeWrapper.CustomFontNotReadyAction =
      .DoNotPaintIfFontNotReady
  ) {
    wk_interop.GraphicsContext_drawBidiText(
      p!, font.p!, run.p!, FloatPointRaw(x: point.x, y: point.y),
      customFontNotReadyAction == .UseFallbackIfFontNotReady)
  }

  func drawEmphasisMarks(
    font: FontCascadeWrapper, run: TextRunWrapper, mark: AtomStringWrapper, point: FloatPoint,
    from: UInt32 = 0, to: UInt32? = nil
  ) {
    wk_interop.GraphicsContext_drawEmphasisMarks(
      p!, font.p!, run.p!, mark.p!, FloatPointRaw(x: point.x, y: point.y), from,
      OptionalUIntRaw(value: to ?? 0, is_valid: to != nil))
  }

  func computeUnderlineBoundsForText(rect: FloatRectWrapper, printing: Bool) -> FloatRectWrapper {
    return toFloatRect(
      wk_interop.GraphicsContext_computeUnderlineBoundsForText(p!, toFloatRectRaw(rect), printing))
  }

  func drawLineForText(
    rect: FloatRectWrapper, printing: Bool, doubleUnderlines: Bool = false,
    style: StrokeStyle = .SolidStroke
  ) {
    wk_interop.GraphicsContext_drawLineForText(
      p!, toFloatRectRaw(rect), printing, doubleUnderlines, style.rawValue)
  }

  func drawLinesForText(
    point: FloatPoint, thickness: Float32, widths: DashArray, printing: Bool,
    doubleUnderlines: Bool, strokeStyle: StrokeStyle
  ) {
    widths.withUnsafeBufferPointer { buffer in
      wk_interop.GraphicsContext_drawLinesForText(
        p!, convertFloatPoint(point), thickness, buffer.baseAddress, UInt64(buffer.count), printing,
        doubleUnderlines, strokeStyle.rawValue)
    }
  }

  func drawDotsForDocumentMarker(rect: FloatRectWrapper, style: DocumentMarkerLineStyle) {
    let color = style.color.toSRGBA()
    wk_interop.GraphicsContext_drawDotsForDocumentMarker(
      p!, toFloatRectRaw(rect), style.mode.rawValue,
      SRGBARaw(red: color.red, green: color.green, blue: color.blue, alpha: color.alpha))
  }

  // DisplayList
  func drawDisplayListItems(
    items: DisplayListItemsWrapper, resourceHeap: DisplayList.ResourceHeapWrapper,
    controlFactory: ControlFactoryWrapper, destination: FloatPoint
  ) {
    wk_interop.GraphicsContext_drawDisplayListItems(
      p!, items.interop(), resourceHeap.interop(), controlFactory.interop(),
      FloatPointRaw(x: destination.x, y: destination.y))
  }

  func beginTransparencyLayer(opacity: Float32) {
    wk_interop.GraphicsContext_beginTransparencyLayer(p!, opacity)
  }

  func endTransparencyLayer() { wk_interop.GraphicsContext_endTransparencyLayer(p!) }

  // Focus Rings

  func drawFocusRing(_ path: PathWrapper, _ outlineWidth: Float32, _ color: ColorWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func drawFocusRing(
    _ rects: [FloatRectWrapper], _ outlineOffset: Float32, _ outlineWidth: Float32,
    _ color: ColorWrapper
  ) {
    let srgba = color.toSRGBA()
    let rectsRaw = rects.map { toFloatRectRaw($0) }
    rectsRaw.withUnsafeBufferPointer { buffer in
      wk_interop.GraphicsContext_drawFocusRingRects(
        p!, buffer.baseAddress, UInt64(buffer.count), outlineOffset, outlineWidth,
        SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha))
    }
  }

  // Transforms

  func scale(_ s: Float32) { wk_interop.GraphicsContext_scale(p!, s) }

  func rotate(_ angleInRadians: Float32) { wk_interop.GraphicsContext_rotate(p!, angleInRadians) }

  func translate(size: FloatSize) {
    wk_interop.GraphicsContext_translateBySize(
      p!, FloatSizeRaw(width: size.width, height: size.height))
  }

  func translate(p: FloatPoint) {
    wk_interop.GraphicsContext_translateByPoint(self.p!, FloatPointRaw(x: p.x, y: p.y))
  }

  func translate(x: Float32, y: Float32) { wk_interop.GraphicsContext_translateByXy(p!, x, y) }

  func concatCTM(transform: AffineTransform) {
    wk_interop.GraphicsContext_concatCTM(
      p!,
      AffineTransformRaw(
        a: transform.a(), b: transform.b(), c: transform.c(), d: transform.d(), e: transform.e(),
        f: transform.f()))
  }

  func setCTM(transform: AffineTransform) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  enum IncludeDeviceScale {
    case DefinitelyIncludeDeviceScale
    case PossiblyIncludeDeviceScale
  }

  func getCTM(includeScale: IncludeDeviceScale = .PossiblyIncludeDeviceScale) -> AffineTransform {
    let ctm = wk_interop.GraphicsContext_getCTM(p!, includeScale == .PossiblyIncludeDeviceScale)
    return AffineTransform(a: ctm.a, b: ctm.b, c: ctm.c, d: ctm.d, e: ctm.e, f: ctm.f)
  }

  func scaleFactor() -> FloatSize {
    let size = wk_interop.GraphicsContext_scaleFactor(p!)
    return FloatSize(width: size.width, height: size.height)
  }

  func setContentfulPaintDetected() { wk_interop.GraphicsContext_setContentfulPaintDetected(p!) }

  func contentfulPaintDetected() -> Bool {
    return wk_interop.GraphicsContext_contentfulPaintDetected(p!)
  }

  let p: UnsafeMutableRawPointer?
}
