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

#include "config.h"
#include "GraphicsContext.h"

#include "BidiResolver.h"
#include "DecomposedGlyphs.h"
#include "DisplayListReplayer.h"
#include "Filter.h"
#include "FilterImage.h"
#include "FloatRoundedRect.h"
#include "Gradient.h"
#include "ImageBuffer.h"
#include "ImageOrientation.h"
#include "IntRect.h"
#include "RoundedRect.h"
#include "SystemImage.h"
#include "TextBoxIterator.h"
#include "VideoFrame.h"
#include <wtf/TZoneMallocInlines.h>
#include <wtf/text/TextStream.h>

extern "C" WEBCORE_EXPORT bool GraphicsContext_paintingDisabled(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->paintingDisabled();
}

extern "C" WEBCORE_EXPORT bool GraphicsContext_performingPaintInvalidation(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->performingPaintInvalidation();
}

extern "C" WEBCORE_EXPORT bool GraphicsContext_invalidatingControlTints(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->invalidatingControlTints();
}

extern "C" WEBCORE_EXPORT bool GraphicsContext_invalidatingImagesWithAsyncDecodes(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->invalidatingImagesWithAsyncDecodes();
}

extern "C" WEBCORE_EXPORT bool GraphicsContext_detectingContentfulPaint(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->detectingContentfulPaint();
}

struct SRGBARaw {
    uint8_t red;
    uint8_t green;
    uint8_t blue;
    uint8_t alpha;
};

extern "C" WEBCORE_EXPORT SRGBARaw GraphicsContext_fillColor(const void* p)
{
    const auto& color = static_cast<const WebCore::GraphicsContext*>(p)->fillColor();
    const auto [r, g, b, a] = color.tryGetAsSRGBABytes()->resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setFillColor(void* p, SRGBARaw color)
{
    static_cast<WebCore::GraphicsContext*>(p)->setFillColor(
        WebCore::SRGBA<uint8_t> { color.red, color.green, color.blue, color.alpha });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setFillRule(void* p, uint8_t fillRule)
{
    static_cast<WebCore::GraphicsContext*>(p)->setFillRule(static_cast<WebCore::WindRule>(fillRule));
}

extern "C" WEBCORE_EXPORT SRGBARaw GraphicsContext_strokeColor(const void* p)
{
    const auto& color = static_cast<const WebCore::GraphicsContext*>(p)->strokeColor();
    const auto [r, g, b, a] = color.tryGetAsSRGBABytes()->resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT uint8_t GraphicsContext_strokeStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::GraphicsContext*>(p)->strokeStyle());
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setStrokeStyle(void* p, uint8_t style)
{
    static_cast<WebCore::GraphicsContext*>(p)->setStrokeStyle(static_cast<WebCore::StrokeStyle>(style));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setDropShadow(void* p, float offset_width, float offset_height, float radius, SRGBARaw color, bool legacy_radius_mode, float opacity)
{
    static_cast<WebCore::GraphicsContext*>(p)->setDropShadow({
        { offset_width, offset_height },
        radius,
        WebCore::SRGBA<uint8_t> { color.red, color.green, color.blue, color.alpha },
        legacy_radius_mode ? WebCore::ShadowRadiusMode::Legacy : WebCore::ShadowRadiusMode::Default,
        opacity
    });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_clearDropShadow(void* p)
{
    static_cast<WebCore::GraphicsContext*>(p)->clearDropShadow();
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setStrokeColor(void* p, SRGBARaw color)
{
    static_cast<WebCore::GraphicsContext*>(p)->setStrokeColor(
        WebCore::SRGBA<uint8_t> { color.red, color.green, color.blue, color.alpha });
}

extern "C" WEBCORE_EXPORT float GraphicsContext_strokeThickness(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->strokeThickness();
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setStrokeThickness(void* p, float thickness)
{
    static_cast<WebCore::GraphicsContext*>(p)->setStrokeThickness(thickness);
}

extern "C" WEBCORE_EXPORT uint8_t GraphicsContext_compositeOperation(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::GraphicsContext*>(p)->compositeOperation());
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setCompositeOperation(void* p, uint8_t operation, uint8_t blendMode)
{
    static_cast<WebCore::GraphicsContext*>(p)->setCompositeOperation(static_cast<WebCore::CompositeOperator>(operation), static_cast<WebCore::BlendMode>(blendMode));
}

extern "C" WEBCORE_EXPORT float GraphicsContext_alpha(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->alpha();
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setAlpha(void* p, float alpha)
{
    static_cast<WebCore::GraphicsContext*>(p)->setAlpha(alpha);
}

extern "C" WEBCORE_EXPORT uint8_t GraphicsContext_textDrawingMode(const void* p)
{
    const auto o = static_cast<const WebCore::GraphicsContext*>(p)->textDrawingMode();
    return o.toRaw();
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setTextDrawingMode(void* p, uint8_t textDrawingMode)
{
    static_cast<WebCore::GraphicsContext*>(p)->setTextDrawingMode(WebCore::TextDrawingModeFlags::fromRaw(textDrawingMode));
}

extern "C" WEBCORE_EXPORT uint8_t GraphicsContext_imageInterpolationQuality(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::GraphicsContext*>(p)->imageInterpolationQuality());
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setImageInterpolationQuality(void* p, uint8_t imageInterpolationQuality)
{
    static_cast<WebCore::GraphicsContext*>(p)->setImageInterpolationQuality(static_cast<WebCore::InterpolationQuality>(imageInterpolationQuality));
}

extern "C" WEBCORE_EXPORT bool GraphicsContext_shouldAntialias(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->shouldAntialias();
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setShouldAntialias(void* p, bool shouldAntialias)
{
    static_cast<WebCore::GraphicsContext*>(p)->setShouldAntialias(shouldAntialias);
}

extern "C" WEBCORE_EXPORT bool GraphicsContext_shouldSubpixelQuantizeFonts(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->shouldSubpixelQuantizeFonts();
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setShouldSubpixelQuantizeFonts(void* p, bool shouldSubpixelQuantizeFonts)
{
    static_cast<WebCore::GraphicsContext*>(p)->setShouldSubpixelQuantizeFonts(shouldSubpixelQuantizeFonts);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setDrawLuminanceMask(void* p, bool drawLuminanceMask)
{
    static_cast<WebCore::GraphicsContext*>(p)->setDrawLuminanceMask(drawLuminanceMask);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_save(void* p, uint8_t purpose)
{
    static_cast<WebCore::GraphicsContext*>(p)->save(static_cast<WebCore::GraphicsContextState::Purpose>(purpose));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_restore(void* p, uint8_t purpose)
{
    static_cast<WebCore::GraphicsContext*>(p)->restore(static_cast<WebCore::GraphicsContextState::Purpose>(purpose));
}

struct FloatPointRaw {
    float x;
    float y;
};

struct FloatPairRaw {
    struct FloatPointRaw p1;
    struct FloatPointRaw p2;
};

extern "C" WEBCORE_EXPORT FloatPairRaw GraphicsContext_adjustLineToPixelBoundaries(void* p, FloatPointRaw p1_raw, FloatPointRaw p2_raw, float strokeWidth, uint8_t penStyle)
{
    auto p1 = WebCore::FloatPoint { p1_raw.x, p1_raw.y };
    auto p2 = WebCore::FloatPoint { p2_raw.x, p2_raw.y };
    static_cast<WebCore::GraphicsContext*>(p)->adjustLineToPixelBoundaries(p1, p2, strokeWidth, static_cast<WebCore::StrokeStyle>(penStyle));
    return { { p1.x(), p1.y() }, { p2.x(), p2.y() } };
}

struct FloatRectRaw {
    float x;
    float y;
    float width;
    float height;
};

extern "C" WEBCORE_EXPORT void GraphicsContext_drawRect(void* p, FloatRectRaw rect, float borderThickness)
{
    static_cast<WebCore::GraphicsContext*>(p)->drawRect({ rect.x, rect.y, rect.width, rect.height }, borderThickness);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_drawLine(void* p, FloatPointRaw point1, FloatPointRaw point2)
{
    static_cast<WebCore::GraphicsContext*>(p)->drawLine({ point1.x, point1.y }, { point2.x, point2.y });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_fillPath(void* p, const void* path)
{
    static_cast<WebCore::GraphicsContext*>(p)->fillPath(*static_cast<const WebCore::Path*>(path));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_strokePath(void* p, const void* path)
{
    static_cast<WebCore::GraphicsContext*>(p)->strokePath(*static_cast<const WebCore::Path*>(path));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_fillEllipse(void* p, FloatRectRaw ellipse)
{
    static_cast<WebCore::GraphicsContext*>(p)->fillEllipse({ ellipse.x, ellipse.y, ellipse.width, ellipse.height });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_strokeEllipse(void* p, FloatRectRaw ellipse)
{
    static_cast<WebCore::GraphicsContext*>(p)->strokeEllipse({ ellipse.x, ellipse.y, ellipse.width, ellipse.height });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_fillRectWithClipping(void* p, FloatRectRaw rect_raw, bool requiresClipToRect)
{
    static_cast<WebCore::GraphicsContext*>(p)->fillRect(
        { rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height },
        requiresClipToRect
            ? WebCore::GraphicsContext::RequiresClipToRect::Yes
            : WebCore::GraphicsContext::RequiresClipToRect::No);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_fillRect(void* p, FloatRectRaw rect_raw, SRGBARaw srgba)
{
    static_cast<WebCore::GraphicsContext*>(p)->fillRect({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height }, WebCore::SRGBA { srgba.red, srgba.green, srgba.blue, srgba.alpha });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_drawFocusRingRects(void* p, const FloatRectRaw* rects_raw, uint64_t count, float outlineOffset, float outlineWidth, SRGBARaw srgba)
{
    Vector<WebCore::FloatRect> rects(count, [&](size_t i) {
        return WebCore::FloatRect { rects_raw[i].x, rects_raw[i].y, rects_raw[i].width, rects_raw[i].height };
    });
    static_cast<WebCore::GraphicsContext*>(p)->drawFocusRing(rects, outlineOffset, outlineWidth, WebCore::SRGBA { srgba.red, srgba.green, srgba.blue, srgba.alpha });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_fillRectComposite(void* p, FloatRectRaw rect_raw, SRGBARaw srgba, uint8_t op, uint8_t blendMode)
{
    static_cast<WebCore::GraphicsContext*>(p)->fillRect({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height }, WebCore::SRGBA { srgba.red, srgba.green, srgba.blue, srgba.alpha }, static_cast<WebCore::CompositeOperator>(op), static_cast<WebCore::BlendMode>(blendMode));
}

struct FloatSizeRaw {
    float width;
    float height;
};

struct ImagePaintingOptionsRaw {
    uint8_t compositeOperator;
    uint8_t blendMode;
    uint8_t decodingMode;
    uint8_t orientation;
    uint8_t interpolationQuality;
    uint8_t allowImageSubsampling;
    uint8_t showDebugBackground;
};

extern "C" WEBCORE_EXPORT uint8_t GraphicsContext_drawTiledImage(void* p, void* image, FloatRectRaw destination, FloatPointRaw source, FloatSizeRaw tileSize, FloatSizeRaw spacing, ImagePaintingOptionsRaw options)
{
    WebCore::ImagePaintingOptions imagePaintingOptions {
        static_cast<WebCore::CompositeOperator>(options.compositeOperator),
        static_cast<WebCore::BlendMode>(options.blendMode),
        static_cast<WebCore::DecodingMode>(options.decodingMode),
        static_cast<WebCore::ImageOrientation::Orientation>(options.orientation),
        static_cast<WebCore::InterpolationQuality>(options.interpolationQuality),
        static_cast<WebCore::AllowImageSubsampling>(options.allowImageSubsampling),
        static_cast<WebCore::ShowDebugBackground>(options.showDebugBackground)
    };
    auto result = static_cast<WebCore::GraphicsContext*>(p)->drawTiledImage(*static_cast<WebCore::Image*>(image),
        { destination.x, destination.y, destination.width, destination.height }, { source.x, source.y },
        { tileSize.width, tileSize.height }, { spacing.width, spacing.height }, imagePaintingOptions);
    return static_cast<uint8_t>(result);
}

extern "C" WEBCORE_EXPORT uint8_t GraphicsContext_drawImage(void* p, void* image, FloatRectRaw destination, ImagePaintingOptionsRaw options)
{
    WebCore::ImagePaintingOptions imagePaintingOptions {
        static_cast<WebCore::CompositeOperator>(options.compositeOperator),
        static_cast<WebCore::BlendMode>(options.blendMode),
        static_cast<WebCore::DecodingMode>(options.decodingMode),
        static_cast<WebCore::ImageOrientation::Orientation>(options.orientation),
        static_cast<WebCore::InterpolationQuality>(options.interpolationQuality),
        static_cast<WebCore::AllowImageSubsampling>(options.allowImageSubsampling),
        static_cast<WebCore::ShowDebugBackground>(options.showDebugBackground)
    };
    auto result = static_cast<WebCore::GraphicsContext*>(p)->drawImage(*static_cast<WebCore::Image*>(image),
        { destination.x, destination.y, destination.width, destination.height }, imagePaintingOptions);
    return static_cast<uint8_t>(result);
}

struct FloatRadiiRaw {
    FloatSizeRaw topLeft;
    FloatSizeRaw topRight;
    FloatSizeRaw bottomLeft;
    FloatSizeRaw bottomRight;
};

struct FloatRoundedRectRaw {
    FloatRectRaw rect;
    FloatRadiiRaw radii;
};

namespace {

WebCore::FloatRect toFloatRect(const FloatRectRaw& r)
{
    return { r.x, r.y, r.width, r.height };
}

WebCore::FloatSize convertFloatSizeRaw(const FloatSizeRaw& size)
{
    return { size.width, size.height };
}

WebCore::FloatRoundedRect::Radii toFloatRadii(FloatRadiiRaw radii)
{
    return {
        convertFloatSizeRaw(radii.topLeft),
        convertFloatSizeRaw(radii.topRight),
        convertFloatSizeRaw(radii.bottomLeft),
        convertFloatSizeRaw(radii.bottomRight)
    };
}

WebCore::FloatRoundedRect toFloatRoundedRect(FloatRoundedRectRaw rect)
{
    return WebCore::FloatRoundedRect { toFloatRect(rect.rect), toFloatRadii(rect.radii) };
}

} // namespace

extern "C" WEBCORE_EXPORT void GraphicsContext_fillRoundedRect(void* p, FloatRoundedRectRaw rectRaw, SRGBARaw srgba, uint8_t blendMode)
{
    static_cast<WebCore::GraphicsContext*>(p)->fillRoundedRect(
        toFloatRoundedRect(rectRaw),
        WebCore::SRGBA { srgba.red, srgba.green, srgba.blue, srgba.alpha },
        static_cast<WebCore::BlendMode>(blendMode));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_fillRectWithRoundedHole(void* p, FloatRectRaw rectRaw, FloatRoundedRectRaw roundedHoleRectRaw, SRGBARaw srgba)
{
    static_cast<WebCore::GraphicsContext*>(p)->fillRectWithRoundedHole(
        toFloatRect(rectRaw),
        toFloatRoundedRect(roundedHoleRectRaw),
        WebCore::SRGBA { srgba.red, srgba.green, srgba.blue, srgba.alpha });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_clearRect(void* p, FloatRectRaw rect_raw)
{
    static_cast<WebCore::GraphicsContext*>(p)->clearRect({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_strokeRect(void* p, FloatRectRaw rect_raw, float lineWidth)
{
    static_cast<WebCore::GraphicsContext*>(p)->strokeRect({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height }, lineWidth);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setLineCap(void* p, uint8_t lineCap)
{
    static_cast<WebCore::GraphicsContext*>(p)->setLineCap(static_cast<WebCore::LineCap>(lineCap));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setLineJoin(void* p, uint8_t lineJoin)
{
    static_cast<WebCore::GraphicsContext*>(p)->setLineJoin(static_cast<WebCore::LineJoin>(lineJoin));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setMiterLimit(void* p, float miter)
{
    static_cast<WebCore::GraphicsContext*>(p)->setMiterLimit(miter);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_clip(void* p, FloatRectRaw rect_raw)
{
    static_cast<WebCore::GraphicsContext*>(p)->clip({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_clipRoundedRect(void* p, FloatRoundedRectRaw rect)
{
    static_cast<WebCore::GraphicsContext*>(p)->clipRoundedRect(toFloatRoundedRect(rect));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_clipOut(void* p, FloatRectRaw rect_raw)
{
    static_cast<WebCore::GraphicsContext*>(p)->clipOut({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_clipOutRoundedRect(void* p, FloatRoundedRectRaw rect)
{
    static_cast<WebCore::GraphicsContext*>(p)->clipOutRoundedRect(toFloatRoundedRect(rect));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_clipPath(void* p, const void* path_raw, bool is_even_odd)
{
    const auto& path = *static_cast<const WebCore::Path*>(path_raw);
    const auto clipRule = is_even_odd ? WebCore::WindRule::EvenOdd : WebCore::WindRule::NonZero;
    static_cast<WebCore::GraphicsContext*>(p)->clipPath(path, clipRule);
}

struct OptionalUIntRaw {
    uint32_t value;
    bool is_valid;
};

extern "C" WEBCORE_EXPORT void GraphicsContext_drawBidiText(void* p, const void* fontRaw, const void* runRaw, FloatPointRaw pointRaw, bool useFallbackIfFontNotReady)
{
    auto context = static_cast<WebCore::GraphicsContext*>(p);
    const auto& font = *static_cast<const WebCore::FontCascade*>(fontRaw);
    const auto& run = *static_cast<const WebCore::TextRun*>(runRaw);
    WebCore::FloatPoint point { pointRaw.x, pointRaw.y };
    context->drawBidiText(font, run, point, useFallbackIfFontNotReady ? WebCore::FontCascade::CustomFontNotReadyAction::UseFallbackIfFontNotReady : WebCore::FontCascade::CustomFontNotReadyAction::DoNotPaintIfFontNotReady);
}

extern "C" WEBCORE_EXPORT FloatSizeRaw GraphicsContext_drawText(void* p, const void* fontRaw, const void* runRaw, FloatPointRaw pointRaw, uint32_t from, OptionalUIntRaw toRaw)
{
    auto context = static_cast<WebCore::GraphicsContext*>(p);
    const auto& font = *static_cast<const WebCore::FontCascade*>(fontRaw);
    const auto& run = *static_cast<const WebCore::TextRun*>(runRaw);
    WebCore::FloatPoint point { pointRaw.x, pointRaw.y };
    auto to = toRaw.is_valid ? std::make_optional(toRaw.value) : std::optional<uint32_t>();
    const auto size = context->drawText(font, run, point, from, to);
    return { size.width(), size.height() };
}

extern "C" WEBCORE_EXPORT void GraphicsContext_drawEmphasisMarks(void* p, const void* fontRaw, const void* runRaw, const void* markRaw, FloatPointRaw pointRaw, uint32_t from, OptionalUIntRaw toRaw)
{
    auto context = static_cast<WebCore::GraphicsContext*>(p);
    const auto& font = *static_cast<const WebCore::FontCascade*>(fontRaw);
    const auto& run = *static_cast<const WebCore::TextRun*>(runRaw);
    const auto& mark = *static_cast<const AtomString*>(markRaw);
    WebCore::FloatPoint point { pointRaw.x, pointRaw.y };
    auto to = toRaw.is_valid ? std::make_optional(toRaw.value) : std::optional<uint32_t>();
    context->drawEmphasisMarks(font, run, mark, point, from, to);
}

extern "C" WEBCORE_EXPORT FloatRectRaw GraphicsContext_computeUnderlineBoundsForText(void* p, FloatRectRaw rect_raw, bool printing)
{
    const auto bounds = static_cast<WebCore::GraphicsContext*>(p)->computeUnderlineBoundsForText({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height }, printing);
    return { bounds.x(), bounds.y(), bounds.width(), bounds.height() };
}

extern "C" WEBCORE_EXPORT void GraphicsContext_drawLineForText(void* p, FloatRectRaw rect_raw, bool printing, bool doubleUnderlines, uint8_t style)
{
    static_cast<WebCore::GraphicsContext*>(p)->drawLineForText({ rect_raw.x, rect_raw.y, rect_raw.width, rect_raw.height }, printing, doubleUnderlines, static_cast<WebCore::StrokeStyle>(style));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_drawDotsForDocumentMarker(void* p, FloatRectRaw rect, uint8_t mode, SRGBARaw color)
{
    WebCore::DocumentMarkerLineStyle style { static_cast<WebCore::DocumentMarkerLineStyleMode>(mode), WebCore::Color { WebCore::SRGBA<uint8_t> { color.red, color.green, color.blue, color.alpha } } };
    static_cast<WebCore::GraphicsContext*>(p)->drawDotsForDocumentMarker({ rect.x, rect.y, rect.width, rect.height }, style);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_drawLinesForText(void* p, FloatPointRaw point_raw, float thickness, const double* widths, uint64_t widths_count, bool printing, bool doubleUnderlines, uint8_t style)
{
    WebCore::DashArray dashes;
    dashes.reserveInitialCapacity(widths_count);
    for (uint64_t i = 0; i < widths_count; ++i)
        dashes.append(static_cast<WebCore::DashArrayElement>(widths[i]));
    static_cast<WebCore::GraphicsContext*>(p)->drawLinesForText({ point_raw.x, point_raw.y }, thickness, dashes, printing, doubleUnderlines, static_cast<WebCore::StrokeStyle>(style));
}

extern "C" WEBCORE_EXPORT void GraphicsContext_drawDisplayListItems(void* p, const void* itemsRaw, const void* resourceHeapRaw, void* controlFactoryRaw, FloatPointRaw destinationRaw)
{
    const auto& items = *static_cast<const Vector<WebCore::DisplayList::Item>*>(itemsRaw);
    const auto& resourceHeap = *static_cast<const WebCore::DisplayList::ResourceHeap*>(resourceHeapRaw);
    auto& controlFactory = *static_cast<WebCore::ControlFactory*>(controlFactoryRaw);
    static_cast<WebCore::GraphicsContext*>(p)->drawDisplayListItems(items, resourceHeap, controlFactory, { destinationRaw.x, destinationRaw.y });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_beginTransparencyLayer(void* p, float opacity)
{
    static_cast<WebCore::GraphicsContext*>(p)->beginTransparencyLayer(opacity);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_endTransparencyLayer(void* p)
{
    static_cast<WebCore::GraphicsContext*>(p)->endTransparencyLayer();
}

extern "C" WEBCORE_EXPORT void GraphicsContext_scale(void* p, float s)
{
    static_cast<WebCore::GraphicsContext*>(p)->scale(s);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_rotate(void* p, float angleInRadians)
{
    static_cast<WebCore::GraphicsContext*>(p)->rotate(angleInRadians);
}

extern "C" WEBCORE_EXPORT void GraphicsContext_translateBySize(void* p, FloatSizeRaw size)
{
    static_cast<WebCore::GraphicsContext*>(p)->translate(WebCore::FloatSize { size.width, size.height });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_translateByPoint(void* p, FloatPointRaw point)
{
    static_cast<WebCore::GraphicsContext*>(p)->translate(WebCore::FloatPoint { point.x, point.y });
}

extern "C" WEBCORE_EXPORT void GraphicsContext_translateByXy(void* p, float x, float y)
{
    static_cast<WebCore::GraphicsContext*>(p)->translate(x, y);
}

struct AffineTransformRaw {
    double a;
    double b;
    double c;
    double d;
    double e;
    double f;
};

extern "C" WEBCORE_EXPORT void GraphicsContext_concatCTM(void* p, AffineTransformRaw t)
{
    WebCore::AffineTransform transform(t.a, t.b, t.c, t.d, t.e, t.f);
    static_cast<WebCore::GraphicsContext*>(p)->concatCTM(transform);
}

extern "C" WEBCORE_EXPORT AffineTransformRaw GraphicsContext_getCTM(const void* p, bool possiblyIncludeDeviceScale)
{
    const auto ctm = static_cast<const WebCore::GraphicsContext*>(p)->getCTM(possiblyIncludeDeviceScale
        ? WebCore::GraphicsContext::IncludeDeviceScale::PossiblyIncludeDeviceScale
        : WebCore::GraphicsContext::IncludeDeviceScale::DefinitelyIncludeDeviceScale);
    return { ctm.a(), ctm.b(), ctm.c(), ctm.d(), ctm.e(), ctm.f() };
}

extern "C" WEBCORE_EXPORT FloatSizeRaw GraphicsContext_scaleFactor(const void* p)
{
    const auto size = static_cast<const WebCore::GraphicsContext*>(p)->scaleFactor();
    return { size.width(), size.height() };
}

extern "C" WEBCORE_EXPORT void GraphicsContext_setContentfulPaintDetected(void* p)
{
    static_cast<WebCore::GraphicsContext*>(p)->setContentfulPaintDetected();
}

extern "C" WEBCORE_EXPORT bool GraphicsContext_contentfulPaintDetected(const void* p)
{
    return static_cast<const WebCore::GraphicsContext*>(p)->contentfulPaintDetected();
}

namespace WebCore {

WTF_MAKE_TZONE_ALLOCATED_IMPL(GraphicsContext);

GraphicsContext::GraphicsContext(IsDeferred isDeferred, const GraphicsContextState::ChangeFlags& changeFlags, InterpolationQuality imageInterpolationQuality)
    : m_state(changeFlags, imageInterpolationQuality)
    , m_isDeferred(isDeferred)
{
}

GraphicsContext::GraphicsContext(IsDeferred isDeferred, const GraphicsContextState& state)
    : m_state(state)
    , m_isDeferred(isDeferred)
{
}

GraphicsContext::~GraphicsContext()
{
    ASSERT(m_stack.isEmpty());
    ASSERT(!m_transparencyLayerCount);
}

void GraphicsContext::save(GraphicsContextState::Purpose purpose)
{
    ASSERT(purpose == GraphicsContextState::Purpose::SaveRestore || purpose == GraphicsContextState::Purpose::TransparencyLayer);
    m_stack.append(m_state);
    m_state.repurpose(purpose);
}

void GraphicsContext::restore(GraphicsContextState::Purpose purpose)
{
    if (m_stack.isEmpty()) {
        LOG_ERROR("ERROR void GraphicsContext::restore() stack is empty");
        return;
    }

    ASSERT_UNUSED(purpose, purpose == m_state.purpose());
    ASSERT_UNUSED(purpose, purpose == GraphicsContextState::Purpose::SaveRestore || purpose == GraphicsContextState::Purpose::TransparencyLayer);

    m_state = m_stack.last();
    m_stack.removeLast();

    // Make sure we deallocate the state stack buffer when it goes empty.
    // Canvas elements will immediately save() again, but that goes into inline capacity.
    if (m_stack.isEmpty())
        m_stack.clear();
}

void GraphicsContext::unwindStateStack(unsigned count)
{
    ASSERT(count <= stackSize());
    while (count-- > 0) {
        switch (m_state.purpose()) {
        case GraphicsContextState::Purpose::SaveRestore:
            restore();
            break;
        case GraphicsContextState::Purpose::TransparencyLayer:
            endTransparencyLayer();
            break;
        default:
            ASSERT_NOT_REACHED();
        }
    }
}

FloatSize GraphicsContext::platformShadowOffset(const FloatSize& shadowOffset) const
{
#if USE(CG)
    if (shadowsIgnoreTransforms())
        return { shadowOffset.width(), -shadowOffset.height() };
#endif
    return shadowOffset;
}

void GraphicsContext::mergeLastChanges(const GraphicsContextState& state, const std::optional<GraphicsContextState>& lastDrawingState)
{
    m_state.mergeLastChanges(state, lastDrawingState);
    didUpdateState(m_state);
}

void GraphicsContext::mergeAllChanges(const GraphicsContextState& state)
{
    m_state.mergeAllChanges(state);
    didUpdateState(m_state);
}

void GraphicsContext::drawRaisedEllipse(const FloatRect& rect, const Color& ellipseColor, const Color& shadowColor)
{
    save();

    setStrokeColor(shadowColor);
    setFillColor(shadowColor);

    drawEllipse(FloatRect(rect.x(), rect.y() + 1, rect.width(), rect.height()));

    setStrokeColor(ellipseColor);
    setFillColor(ellipseColor);

    drawEllipse(rect);

    restore();
}

void GraphicsContext::beginTransparencyLayer(float)
{
    ++m_transparencyLayerCount;
}

void GraphicsContext::beginTransparencyLayer(CompositeOperator, BlendMode)
{
    ++m_transparencyLayerCount;
}

void GraphicsContext::endTransparencyLayer()
{
    ASSERT(m_transparencyLayerCount > 0);
    --m_transparencyLayerCount;
}

FloatSize GraphicsContext::drawText(const FontCascade& font, const TextRun& run, const FloatPoint& point, unsigned from, std::optional<unsigned> to)
{
    // Display list recording for text content is done at glyphs level. See GraphicsContext::drawGlyphs.
    return font.drawText(*this, run, point, from, to);
}

void GraphicsContext::drawGlyphs(const Font& font, const GlyphBufferGlyph* glyphs, const GlyphBufferAdvance* advances, unsigned numGlyphs, const FloatPoint& point, FontSmoothingMode fontSmoothingMode)
{
    FontCascade::drawGlyphs(*this, font, glyphs, advances, numGlyphs, point, fontSmoothingMode);
}

void GraphicsContext::drawDecomposedGlyphs(const Font& font, const DecomposedGlyphs& decomposedGlyphs)
{
    auto positionedGlyphs = decomposedGlyphs.positionedGlyphs();
    FontCascade::drawGlyphs(*this, font, positionedGlyphs.glyphs.data(), positionedGlyphs.advances.data(), positionedGlyphs.glyphs.size(), positionedGlyphs.localAnchor, positionedGlyphs.smoothingMode);
}

void GraphicsContext::drawEmphasisMarks(const FontCascade& font, const TextRun& run, const AtomString& mark, const FloatPoint& point, unsigned from, std::optional<unsigned> to)
{
    font.drawEmphasisMarks(*this, run, mark, point, from, to);
}

void GraphicsContext::drawBidiText(const FontCascade& font, const TextRun& run, const FloatPoint& point, FontCascade::CustomFontNotReadyAction customFontNotReadyAction)
{
    BidiResolver<TextBoxIterator, BidiCharacterRun> bidiResolver;
    bidiResolver.setStatus(BidiStatus(run.direction(), run.directionalOverride()));
    bidiResolver.setPositionIgnoringNestedIsolates(TextBoxIterator(&run, 0));

    // FIXME: This ownership should be reversed. We should pass BidiRunList
    // to BidiResolver in createBidiRunsForLine.
    BidiRunList<BidiCharacterRun>& bidiRuns = bidiResolver.runs();
    bidiResolver.createBidiRunsForLine(TextBoxIterator(&run, run.length()));

    if (!bidiRuns.runCount())
        return;

    FloatPoint currPoint = point;
    BidiCharacterRun* bidiRun = bidiRuns.firstRun();
    while (bidiRun) {
        TextRun subrun = run.subRun(bidiRun->start(), bidiRun->stop() - bidiRun->start());
        bool isRTL = bidiRun->level() % 2;
        subrun.setDirection(isRTL ? TextDirection::RTL : TextDirection::LTR);
        subrun.setDirectionalOverride(bidiRun->dirOverride(false));

        auto advance = font.drawText(*this, subrun, currPoint, 0, std::nullopt, customFontNotReadyAction);
        currPoint.move(advance);

        bidiRun = bidiRun->next();
    }

    bidiRuns.clear();
}

void GraphicsContext::drawDisplayListItems(const Vector<DisplayList::Item>& items, const DisplayList::ResourceHeap& resourceHeap, ControlFactory& controlFactory, const FloatPoint& destination)
{
    translate(destination);
    DisplayList::Replayer(*this, items, resourceHeap, controlFactory).replay();
    translate(-destination);
}

static IntSize scaledImageBufferSize(const FloatSize& size, const FloatSize& scale)
{
    // Enlarge the buffer size if the context's transform is scaling it so we need a higher
    // resolution than one pixel per unit.
    return expandedIntSize(size * scale);
}

static IntRect scaledImageBufferRect(const FloatRect& rect, const FloatSize& scale)
{
    auto scaledRect = rect;
    scaledRect.scale(scale);
    return enclosingIntRect(scaledRect);
}

static FloatSize clampingScaleForImageBufferSize(const FloatSize& size)
{
    FloatSize clampingScale(1, 1);
    ImageBuffer::sizeNeedsClamping(size, clampingScale);
    return clampingScale;
}

IntSize GraphicsContext::compatibleImageBufferSize(const FloatSize& size) const
{
    return scaledImageBufferSize(size, scaleFactor());
}

RefPtr<ImageBuffer> GraphicsContext::createImageBuffer(const FloatSize& size, float resolutionScale, const DestinationColorSpace& colorSpace, std::optional<RenderingMode> renderingMode, std::optional<RenderingMethod>) const
{
    auto bufferOptions = bufferOptionsForRendingMode(renderingMode.value_or(this->renderingMode()));
    return ImageBuffer::create(size, RenderingPurpose::Unspecified, resolutionScale, colorSpace, ImageBufferPixelFormat::BGRA8, bufferOptions);
}

RefPtr<ImageBuffer> GraphicsContext::createScaledImageBuffer(const FloatSize& size, const FloatSize& scale, const DestinationColorSpace& colorSpace, std::optional<RenderingMode> renderingMode, std::optional<RenderingMethod> renderingMethod) const
{
    auto expandedScaledSize = scaledImageBufferSize(size, scale);
    if (expandedScaledSize.isEmpty())
        return nullptr;

    auto clampingScale = clampingScaleForImageBufferSize(expandedScaledSize);

    auto imageBuffer = createImageBuffer(expandedScaledSize * clampingScale, 1, colorSpace, renderingMode, renderingMethod);
    if (!imageBuffer)
        return nullptr;

    imageBuffer->context().scale(clampingScale);

    // 'expandedScaledSize' is mapped to 'size'. So use 'expandedScaledSize / size'
    // not 'scale' because they are not necessarily equal.
    imageBuffer->context().scale(expandedScaledSize / size);
    return imageBuffer;
}

RefPtr<ImageBuffer> GraphicsContext::createScaledImageBuffer(const FloatRect& rect, const FloatSize& scale, const DestinationColorSpace& colorSpace, std::optional<RenderingMode> renderingMode, std::optional<RenderingMethod> renderingMethod) const
{
    auto expandedScaledRect = scaledImageBufferRect(rect, scale);
    if (expandedScaledRect.isEmpty())
        return nullptr;

    auto clampingScale = clampingScaleForImageBufferSize(expandedScaledRect.size());

    auto imageBuffer = createImageBuffer(expandedScaledRect.size() * clampingScale, 1, colorSpace, renderingMode, renderingMethod);
    if (!imageBuffer)
        return nullptr;

    imageBuffer->context().scale(clampingScale);
    
    // 'rect' is mapped to a rectangle inside expandedScaledRect.
    imageBuffer->context().translate(-expandedScaledRect.location());
    
    // The size of this rectangle is not necessarily equal to expandedScaledRect.size().
    // So use 'scale' not 'expandedScaledRect.size() / rect.size()'.
    imageBuffer->context().scale(scale);
    return imageBuffer;
}

RefPtr<ImageBuffer> GraphicsContext::createAlignedImageBuffer(const FloatSize& size, const DestinationColorSpace& colorSpace, std::optional<RenderingMethod> renderingMethod) const
{
    return createScaledImageBuffer(size, scaleFactor(), colorSpace, renderingMode(), renderingMethod);
}

RefPtr<ImageBuffer> GraphicsContext::createAlignedImageBuffer(const FloatRect& rect, const DestinationColorSpace& colorSpace, std::optional<RenderingMethod> renderingMethod) const
{
    return createScaledImageBuffer(rect, scaleFactor(), colorSpace, renderingMode(), renderingMethod);
}

void GraphicsContext::drawNativeImage(NativeImage& image, const FloatRect& destination, const FloatRect& source, ImagePaintingOptions options)
{
    image.draw(*this, destination, source, options);
}

void GraphicsContext::drawSystemImage(SystemImage& systemImage, const FloatRect& destinationRect)
{
    systemImage.draw(*this, destinationRect);
}

ImageDrawResult GraphicsContext::drawImage(Image& image, const FloatPoint& destination, ImagePaintingOptions imagePaintingOptions)
{
    return drawImage(image, FloatRect(destination, image.size()), FloatRect(FloatPoint(), image.size()), imagePaintingOptions);
}

ImageDrawResult GraphicsContext::drawImage(Image& image, const FloatRect& destination, ImagePaintingOptions imagePaintingOptions)
{
    FloatRect srcRect(FloatPoint(), image.size(imagePaintingOptions.orientation()));
    return drawImage(image, destination, srcRect, imagePaintingOptions);
}

ImageDrawResult GraphicsContext::drawImage(Image& image, const FloatRect& destination, const FloatRect& source, ImagePaintingOptions options)
{
    InterpolationQualityMaintainer interpolationQualityForThisScope(*this, options.interpolationQuality());
    return image.draw(*this, destination, source, options);
}

ImageDrawResult GraphicsContext::drawTiledImage(Image& image, const FloatRect& destination, const FloatPoint& source, const FloatSize& tileSize, const FloatSize& spacing, ImagePaintingOptions options)
{
    InterpolationQualityMaintainer interpolationQualityForThisScope(*this, options.interpolationQuality());
    return image.drawTiled(*this, destination, source, tileSize, spacing, options);
}

ImageDrawResult GraphicsContext::drawTiledImage(Image& image, const FloatRect& destination, const FloatRect& source, const FloatSize& tileScaleFactor,
    Image::TileRule hRule, Image::TileRule vRule, ImagePaintingOptions options)
{
    if (hRule == Image::StretchTile && vRule == Image::StretchTile) {
        // Just do a scale.
        return drawImage(image, destination, source, options);
    }

    InterpolationQualityMaintainer interpolationQualityForThisScope(*this, options.interpolationQuality());
    return image.drawTiled(*this, destination, source, tileScaleFactor, hRule, vRule, { options.compositeOperator() });
}

RefPtr<NativeImage> GraphicsContext::nativeImageForDrawing(ImageBuffer& imageBuffer)
{
    if (m_isDeferred == IsDeferred::Yes || &imageBuffer.context() == this)
        return imageBuffer.copyNativeImage();
    return imageBuffer.createNativeImageReference();
}

void GraphicsContext::drawImageBuffer(ImageBuffer& image, const FloatPoint& destination, ImagePaintingOptions imagePaintingOptions)
{
    drawImageBuffer(image, FloatRect(destination, image.logicalSize()), FloatRect({ }, image.logicalSize()), imagePaintingOptions);
}

void GraphicsContext::drawImageBuffer(ImageBuffer& image, const FloatRect& destination, ImagePaintingOptions imagePaintingOptions)
{
    drawImageBuffer(image, destination, FloatRect({ }, image.logicalSize()), imagePaintingOptions);
}

void GraphicsContext::drawImageBuffer(ImageBuffer& image, const FloatRect& destination, const FloatRect& source, ImagePaintingOptions options)
{
    InterpolationQualityMaintainer interpolationQualityForThisScope(*this, options.interpolationQuality());
    FloatRect sourceScaled = source;
    sourceScaled.scale(image.resolutionScale());
    if (auto nativeImage = nativeImageForDrawing(image))
        drawNativeImageInternal(*nativeImage, destination, sourceScaled, options);
}

void GraphicsContext::drawConsumingImageBuffer(RefPtr<ImageBuffer> image, const FloatPoint& destination, ImagePaintingOptions imagePaintingOptions)
{
    if (!image)
        return;
    auto imageLogicalSize = image->logicalSize();
    drawConsumingImageBuffer(WTFMove(image), FloatRect(destination, imageLogicalSize), FloatRect({ }, imageLogicalSize), imagePaintingOptions);
}

void GraphicsContext::drawConsumingImageBuffer(RefPtr<ImageBuffer> image, const FloatRect& destination, ImagePaintingOptions imagePaintingOptions)
{
    if (!image)
        return;
    auto imageLogicalSize = image->logicalSize();
    drawConsumingImageBuffer(WTFMove(image), destination, FloatRect({ }, imageLogicalSize), imagePaintingOptions);
}

void GraphicsContext::drawConsumingImageBuffer(RefPtr<ImageBuffer> image, const FloatRect& destination, const FloatRect& source, ImagePaintingOptions options)
{
    if (!image)
        return;
    ASSERT(this != &image->context());
    InterpolationQualityMaintainer interpolationQualityForThisScope(*this, options.interpolationQuality());
    FloatRect scaledSource = source;
    scaledSource.scale(image->resolutionScale());
    if (auto nativeImage = ImageBuffer::sinkIntoNativeImage(WTFMove(image)))
        drawNativeImageInternal(*nativeImage, destination, scaledSource, options);
}

void GraphicsContext::drawFilteredImageBuffer(ImageBuffer* sourceImage, const FloatRect& sourceImageRect, Filter& filter, FilterResults& results)
{
    auto result = filter.apply(sourceImage, sourceImageRect, results);
    if (!result)
        return;
    
    RefPtr imageBuffer = result->imageBuffer();
    if (!imageBuffer)
        return;

    scale({ 1 / filter.filterScale().width(), 1 / filter.filterScale().height() });
    drawImageBuffer(*imageBuffer, result->absoluteImageRect());
    scale(filter.filterScale());
}

void GraphicsContext::drawPattern(ImageBuffer& image, const FloatRect& destRect, const FloatRect& source, const AffineTransform& patternTransform, const FloatPoint& phase, const FloatSize& spacing, ImagePaintingOptions options)
{
    FloatRect scaledSource = source;
    scaledSource.scale(image.resolutionScale());
    if (auto nativeImage = nativeImageForDrawing(image))
        drawPattern(*nativeImage, destRect, source, patternTransform, phase, spacing, options);
}

void GraphicsContext::drawControlPart(ControlPart& part, const FloatRoundedRect& borderRect, float deviceScaleFactor, const ControlStyle& style)
{
    part.draw(*this, borderRect, deviceScaleFactor, style);
}

#if ENABLE(VIDEO)
void GraphicsContext::drawVideoFrame(VideoFrame& frame, const FloatRect& destination, ImageOrientation orientation, bool shouldDiscardAlpha)
{
    frame.draw(*this, destination, orientation, shouldDiscardAlpha);
}
#endif

void GraphicsContext::clipRoundedRect(const FloatRoundedRect& rect)
{
    Path path;
    path.addRoundedRect(rect);
    clipPath(path);
}

void GraphicsContext::clipOutRoundedRect(const FloatRoundedRect& rect)
{
    if (!rect.isRounded()) {
        clipOut(rect.rect());
        return;
    }

    Path path;
    path.addRoundedRect(rect);
    clipOut(path);
}

IntRect GraphicsContext::clipBounds() const
{
    ASSERT_NOT_REACHED();
    return IntRect();
}

void GraphicsContext::fillRect(const FloatRect& rect, Gradient& gradient)
{
    gradient.fill(*this, rect);
}

void GraphicsContext::fillRect(const FloatRect& rect, const Color& color, CompositeOperator op, BlendMode blendMode)
{
    CompositeOperator previousOperator = compositeOperation();
    setCompositeOperation(op, blendMode);
    fillRect(rect, color);
    setCompositeOperation(previousOperator);
}

void GraphicsContext::fillRoundedRect(const FloatRoundedRect& rect, const Color& color, BlendMode blendMode)
{
    if (rect.isRounded()) {
        setCompositeOperation(compositeOperation(), blendMode);
        fillRoundedRectImpl(rect, color);
        setCompositeOperation(compositeOperation());
    } else
        fillRect(rect.rect(), color, compositeOperation(), blendMode);
}

void GraphicsContext::fillRectWithRoundedHole(const FloatRect& rect, const FloatRoundedRect& roundedHoleRect, const Color& color)
{
    Path path;
    path.addRect(rect);

    if (!roundedHoleRect.radii().isZero())
        path.addRoundedRect(roundedHoleRect);
    else
        path.addRect(roundedHoleRect.rect());

    WindRule oldFillRule = fillRule();
    Color oldFillColor = fillColor();
    
    setFillRule(WindRule::EvenOdd);
    setFillColor(color);

    fillPath(path);
    
    setFillRule(oldFillRule);
    setFillColor(oldFillColor);
}

void GraphicsContext::adjustLineToPixelBoundaries(FloatPoint& p1, FloatPoint& p2, float strokeWidth, StrokeStyle penStyle)
{
    // For odd widths, we add in 0.5 to the appropriate x/y so that the float arithmetic
    // works out.  For example, with a border width of 3, WebKit will pass us (y1+y2)/2, e.g.,
    // (50+53)/2 = 103/2 = 51 when we want 51.5.  It is always true that an even width gave
    // us a perfect position, but an odd width gave us a position that is off by exactly 0.5.
    if (penStyle == StrokeStyle::DottedStroke || penStyle == StrokeStyle::DashedStroke) {
        if (p1.x() == p2.x()) {
            p1.setY(p1.y() + strokeWidth);
            p2.setY(p2.y() - strokeWidth);
        } else {
            p1.setX(p1.x() + strokeWidth);
            p2.setX(p2.x() - strokeWidth);
        }
    }

    if (static_cast<int>(strokeWidth) % 2) { //odd
        if (p1.x() == p2.x()) {
            // We're a vertical line.  Adjust our x.
            p1.setX(p1.x() + 0.5f);
            p2.setX(p2.x() + 0.5f);
        } else {
            // We're a horizontal line. Adjust our y.
            p1.setY(p1.y() + 0.5f);
            p2.setY(p2.y() + 0.5f);
        }
    }
}

FloatSize GraphicsContext::scaleFactor() const
{
    AffineTransform transform = getCTM(GraphicsContext::DefinitelyIncludeDeviceScale);
    return FloatSize(transform.xScale(), transform.yScale());
}

FloatSize GraphicsContext::scaleFactorForDrawing(const FloatRect& destRect, const FloatRect& srcRect) const
{
    AffineTransform transform = getCTM(GraphicsContext::DefinitelyIncludeDeviceScale);
    auto transformedDestRect = transform.mapRect(destRect);
    return transformedDestRect.size() / srcRect.size();
}

void GraphicsContext::drawPath(const Path& path)
{
    fillPath(path);
    strokePath(path);
}

void GraphicsContext::fillEllipseAsPath(const FloatRect& ellipse)
{
    Path path;
    path.addEllipseInRect(ellipse);
    fillPath(path);
}

void GraphicsContext::strokeEllipseAsPath(const FloatRect& ellipse)
{
    Path path;
    path.addEllipseInRect(ellipse);
    strokePath(path);
}

void GraphicsContext::drawLineForText(const FloatRect& rect, bool printing, bool doubleUnderlines, StrokeStyle style)
{
    drawLinesForText(rect.location(), rect.height(), DashArray { 0, rect.width() }, printing, doubleUnderlines, style);
}

FloatRect GraphicsContext::computeUnderlineBoundsForText(const FloatRect& rect, bool printing)
{
    Color dummyColor;
    return computeLineBoundsAndAntialiasingModeForText(rect, printing, dummyColor);
}

FloatRect GraphicsContext::computeLineBoundsAndAntialiasingModeForText(const FloatRect& rect, bool printing, Color& color)
{
    FloatPoint origin = rect.location();
    float thickness = std::max(rect.height(), 0.5f);
    if (printing)
        return FloatRect(origin, FloatSize(rect.width(), thickness));

    AffineTransform transform = getCTM(GraphicsContext::DefinitelyIncludeDeviceScale);
    // Just compute scale in x dimension, assuming x and y scales are equal.
    float scale = transform.b() ? std::hypot(transform.a(), transform.b()) : transform.a();
    if (scale < 1.0) {
        // This code always draws a line that is at least one-pixel line high,
        // which tends to visually overwhelm text at small scales. To counter this
        // effect, an alpha is applied to the underline color when text is at small scales.
        static const float minimumUnderlineAlpha = 0.4f;
        float shade = scale > minimumUnderlineAlpha ? scale : minimumUnderlineAlpha;
        color = color.colorWithAlphaMultipliedBy(shade);
    }

    FloatPoint devicePoint = transform.mapPoint(rect.location());
    // Visual overflow might occur here due to integral roundf/ceilf. visualOverflowForDecorations adjusts the overflow value for underline decoration.
    FloatPoint deviceOrigin = FloatPoint(roundf(devicePoint.x()), ceilf(devicePoint.y()));
    if (auto inverse = transform.inverse())
        origin = inverse.value().mapPoint(deviceOrigin);
    return FloatRect(origin, FloatSize(rect.width(), thickness));
}

float GraphicsContext::dashedLineCornerWidthForStrokeWidth(float strokeWidth) const
{
    float thickness = strokeThickness();
    return strokeStyle() == StrokeStyle::DottedStroke ? thickness : std::min(2.0f * thickness, std::max(thickness, strokeWidth / 3.0f));
}

float GraphicsContext::dashedLinePatternWidthForStrokeWidth(float strokeWidth) const
{
    float thickness = strokeThickness();
    return strokeStyle() == StrokeStyle::DottedStroke ? thickness : std::min(3.0f * thickness, std::max(thickness, strokeWidth / 3.0f));
}

float GraphicsContext::dashedLinePatternOffsetForPatternAndStrokeWidth(float patternWidth, float strokeWidth) const
{
    // Pattern starts with full fill and ends with the empty fill.
    // 1. Let's start with the empty phase after the corner.
    // 2. Check if we've got odd or even number of patterns and whether they fully cover the line.
    // 3. In case of even number of patterns and/or remainder, move the pattern start position
    // so that the pattern is balanced between the corners.
    float patternOffset = patternWidth;
    int numberOfSegments = std::floor(strokeWidth / patternWidth);
    bool oddNumberOfSegments = numberOfSegments % 2;
    float remainder = strokeWidth - (numberOfSegments * patternWidth);
    if (oddNumberOfSegments && remainder)
        patternOffset -= remainder / 2.0f;
    else if (!oddNumberOfSegments) {
        if (remainder)
            patternOffset += patternOffset - (patternWidth + remainder) / 2.0f;
        else
            patternOffset += patternWidth / 2.0f;
    }

    return patternOffset;
}

Vector<FloatPoint> GraphicsContext::centerLineAndCutOffCorners(bool isVerticalLine, float cornerWidth, FloatPoint point1, FloatPoint point2) const
{
    // Center line and cut off corners for pattern painting.
    if (isVerticalLine) {
        float centerOffset = (point2.x() - point1.x()) / 2.0f;
        point1.move(centerOffset, cornerWidth);
        point2.move(-centerOffset, -cornerWidth);
    } else {
        float centerOffset = (point2.y() - point1.y()) / 2.0f;
        point1.move(cornerWidth, centerOffset);
        point2.move(-cornerWidth, -centerOffset);
    }

    return { point1, point2 };
}

} // namespace WebCore
