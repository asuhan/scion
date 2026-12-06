/*
 * Copyright (C) 1999 Antti Koivisto (koivisto@kde.org)
 * Copyright (C) 2004-2023 Apple Inc. All rights reserved.
 * Copyright (C) 2011 Adobe Systems Incorporated. All rights reserved.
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

#include "config.h"
#include "RenderStyle.h"

#include "CSSCustomPropertyValue.h"
#include "CSSParser.h"
#include "CSSPropertyNames.h"
#include "CSSPropertyParser.h"
#include "ColorBlending.h"
#include "ComputedStyleExtractor.h"
#include "ContentData.h"
#include "CursorList.h"
#include "CustomPropertyRegistry.h"
#include "FloatRoundedRect.h"
#include "FontCascade.h"
#include "FontSelector.h"
#include "InlineIteratorTextBox.h"
#include "InlineTextBoxStyle.h"
#include "Logging.h"
#include "MotionPath.h"
#include "Pagination.h"
#include "PathTraversalState.h"
#include "QuotesData.h"
#include "RenderBlock.h"
#include "RenderObject.h"
#include "RenderStyleSetters.h"
#include "RenderTheme.h"
#include "ScaleTransformOperation.h"
#include "ScrollAxis.h"
#include "ScrollbarGutter.h"
#include "ShadowData.h"
#include "StyleBuilderConverter.h"
#include "StyleImage.h"
#include "StyleInheritedData.h"
#include "StyleResolver.h"
#include "StyleScrollSnapPoints.h"
#include "StyleSelfAlignmentData.h"
#include "StyleTextEdge.h"
#include "StyleTreeResolver.h"
#include "TransformOperationData.h"
#include <algorithm>
#include <wtf/MathExtras.h>
#include <wtf/PointerComparison.h>
#include <wtf/StdLibExtras.h>

struct ChangedContextSensitiveProperties {
    uint8_t diff;
    bool requires_layout;
};

extern "C" WEBCORE_EXPORT ChangedContextSensitiveProperties RenderStyle_changeRequiresLayout(const void* p, const void* other)
{
    OptionSet<WebCore::StyleDifferenceContextSensitiveProperty> diff;
    auto requires_layout = static_cast<const WebCore::RenderStyle*>(p)->changeRequiresLayout(*static_cast<const WebCore::RenderStyle*>(other), diff);
    return { diff.toRaw(), requires_layout };
}

extern "C" WEBCORE_EXPORT ChangedContextSensitiveProperties RenderStyle_changeRequiresPositionedLayoutOnly(const void* p, const void* other)
{
    OptionSet<WebCore::StyleDifferenceContextSensitiveProperty> diff;
    auto requires_layout = static_cast<const WebCore::RenderStyle*>(p)->changeRequiresPositionedLayoutOnly(*static_cast<const WebCore::RenderStyle*>(other), diff);
    return { diff.toRaw(), requires_layout };
}

extern "C" WEBCORE_EXPORT ChangedContextSensitiveProperties RenderStyle_changeRequiresLayerRepaint(const void* p, const void* other)
{
    OptionSet<WebCore::StyleDifferenceContextSensitiveProperty> diff;
    auto requires_layout = static_cast<const WebCore::RenderStyle*>(p)->changeRequiresLayerRepaint(*static_cast<const WebCore::RenderStyle*>(other), diff);
    return { diff.toRaw(), requires_layout };
}

extern "C" WEBCORE_EXPORT ChangedContextSensitiveProperties RenderStyle_changeRequiresRepaint(const void* p, const void* other)
{
    OptionSet<WebCore::StyleDifferenceContextSensitiveProperty> diff;
    auto requires_layout = static_cast<const WebCore::RenderStyle*>(p)->changeRequiresRepaint(*static_cast<const WebCore::RenderStyle*>(other), diff);
    return { diff.toRaw(), requires_layout };
}

extern "C" WEBCORE_EXPORT ChangedContextSensitiveProperties RenderStyle_changeRequiresRepaintIfText(const void* p, const void* other)
{
    OptionSet<WebCore::StyleDifferenceContextSensitiveProperty> diff;
    auto requires_layout = static_cast<const WebCore::RenderStyle*>(p)->changeRequiresRepaintIfText(*static_cast<const WebCore::RenderStyle*>(other), diff);
    return { diff.toRaw(), requires_layout };
}

extern "C" WEBCORE_EXPORT ChangedContextSensitiveProperties RenderStyle_changeRequiresRecompositeLayer(const void* p, const void* other)
{
    OptionSet<WebCore::StyleDifferenceContextSensitiveProperty> diff;
    auto requires_layout = static_cast<const WebCore::RenderStyle*>(p)->changeRequiresRecompositeLayer(*static_cast<const WebCore::RenderStyle*>(other), diff);
    return { diff.toRaw(), requires_layout };
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_create()
{
    return new WebCore::RenderStyle(WebCore::RenderStyle::create());
}

extern "C" WEBCORE_EXPORT void RenderStyle_inheritFrom(const void* p, const void* inheritParent)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->inheritFrom(*static_cast<const WebCore::RenderStyle*>(inheritParent));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setWhiteSpaceCollapse(const void* p, uint8_t v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setWhiteSpaceCollapse(static_cast<WebCore::WhiteSpaceCollapse>(v));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setTextTransform(const void* p, uint8_t v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setTextTransform(OptionSet<WebCore::TextTransform>::fromRaw(v));
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_clone(const void* p)
{
    auto cloned = WebCore::RenderStyle::clonePtr(*static_cast<const WebCore::RenderStyle*>(p));
    return cloned.release();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_replace(const void* a, const void* b)
{
    return new WebCore::RenderStyle(
        *static_cast<WebCore::RenderStyle*>(const_cast<void*>(a)),
        std::move(*static_cast<WebCore::RenderStyle*>(const_cast<void*>(b))));
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_createAnonymousStyleWithDisplay(const void* parent_style_raw, uint8_t display_raw)
{
    const auto& parentStyle = *static_cast<const WebCore::RenderStyle*>(parent_style_raw);
    const auto display = static_cast<WebCore::DisplayType>(display_raw);
    return new WebCore::RenderStyle(WebCore::RenderStyle::createAnonymousStyleWithDisplay(parentStyle, display));
}

extern "C" WEBCORE_EXPORT void RenderStyle_destroy(const void* p)
{
    delete static_cast<const WebCore::RenderStyle*>(p);
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_pseudoElementNameArgument(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->pseudoElementNameArgument();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_getCachedPseudoStyle(const void* p, uint32_t pseudo_id_raw, const void* name_argument_raw)
{
    const auto pseudoId = static_cast<WebCore::PseudoId>(pseudo_id_raw);
    const auto& nameArgument = *static_cast<const AtomString*>(name_argument_raw);
    return static_cast<const WebCore::RenderStyle*>(p)->getCachedPseudoStyle({pseudoId, nameArgument});
}

// Takes ownership of the pseudo style and returns the cached instance.
extern "C" WEBCORE_EXPORT const void* RenderStyle_addCachedPseudoStyle(const void* p, void* pseudoRaw)
{
    std::unique_ptr<WebCore::RenderStyle> pseudo(static_cast<WebCore::RenderStyle*>(pseudoRaw));
    return static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->addCachedPseudoStyle(WTFMove(pseudo));
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isFloating(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isFloating();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_width(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->width();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_height(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->height();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_minWidth(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->minWidth();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_maxWidth(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->maxWidth();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_minHeight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->minHeight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_maxHeight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->maxHeight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalWidth(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalWidth();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalHeight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalHeight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalMinWidth(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalMinWidth();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalMaxWidth(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalMaxWidth();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalMinHeight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalMinHeight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalMaxHeight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalMaxHeight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_borderImage(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->borderImage();
}

extern "C" WEBCORE_EXPORT float RenderStyle_borderStartWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderStartWidth();
}

extern "C" WEBCORE_EXPORT float RenderStyle_borderEndWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderEndWidth();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_metricsOfPrimaryFont(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->metricsOfPrimaryFont();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_fontDescription(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->fontDescription();
}

extern "C" WEBCORE_EXPORT float RenderStyle_computedFontSize(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->computedFontSize();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasPseudoStyle(const void* p, uint32_t pseudo)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasPseudoStyle(static_cast<WebCore::PseudoId>(pseudo));
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasDisplayAffectedByAnimations(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->hasDisplayAffectedByAnimations());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_left(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->left();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_right(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->right();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_top(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->top();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_bottom(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->bottom();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalLeft(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalLeft();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalRight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalRight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalTop(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalTop();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_logicalBottom(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->logicalBottom();
}

struct LengthSizeRaw {
    const void* width;
    const void* height;
};

extern "C" WEBCORE_EXPORT LengthSizeRaw RenderStyle_borderTopLeftRadius(const void* p)
{
    const auto& radius = static_cast<const WebCore::RenderStyle*>(p)->borderTopLeftRadius();
    return { &radius.width, &radius.height };
}

extern "C" WEBCORE_EXPORT LengthSizeRaw RenderStyle_borderTopRightRadius(const void* p)
{
    const auto& radius = static_cast<const WebCore::RenderStyle*>(p)->borderTopRightRadius();
    return { &radius.width, &radius.height };
}

extern "C" WEBCORE_EXPORT LengthSizeRaw RenderStyle_borderBottomLeftRadius(const void* p)
{
    const auto& radius = static_cast<const WebCore::RenderStyle*>(p)->borderBottomLeftRadius();
    return { &radius.width, &radius.height };
}

extern "C" WEBCORE_EXPORT LengthSizeRaw RenderStyle_borderBottomRightRadius(const void* p)
{
    const auto& radius = static_cast<const WebCore::RenderStyle*>(p)->borderBottomRightRadius();
    return { &radius.width, &radius.height };
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_backgroundLayers(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->backgroundLayers();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_maskLayers(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->maskLayers();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_maskBorder(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->maskBorder();
}

extern "C" WEBCORE_EXPORT float RenderStyle_horizontalBorderSpacing(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->horizontalBorderSpacing();
}

extern "C" WEBCORE_EXPORT float RenderStyle_verticalBorderSpacing(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->verticalBorderSpacing();
}

struct ListStyleTypeRaw {
    uint8_t type;
    const void* identifier;
};

// The identifier is handed over as a heap-allocated AtomString owned by the caller.
extern "C" WEBCORE_EXPORT ListStyleTypeRaw RenderStyle_listStyleType(const void* p)
{
    auto listStyleType = static_cast<const WebCore::RenderStyle*>(p)->listStyleType();
    return { static_cast<uint8_t>(listStyleType.type), new AtomString(listStyleType.identifier) };
}

extern "C" WEBCORE_EXPORT void* RenderStyle_listStyleImage(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->listStyleImage();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_boxShadow(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->boxShadow();
}

struct LayoutBoxExtentRaw {
    int32_t top;
    int32_t right;
    int32_t bottom;
    int32_t left;
};

extern "C" WEBCORE_EXPORT LayoutBoxExtentRaw RenderStyle_boxShadowExtent(const void* p)
{
    const auto extent = static_cast<const WebCore::RenderStyle*>(p)->boxShadowExtent();
    return { extent.top().rawValue(), extent.right().rawValue(), extent.bottom().rawValue(), extent.left().rawValue() };
}

extern "C" WEBCORE_EXPORT LayoutBoxExtentRaw RenderStyle_boxShadowInsetExtent(const void* p)
{
    const auto extent = static_cast<const WebCore::RenderStyle*>(p)->boxShadowInsetExtent();
    return { extent.top().rawValue(), extent.right().rawValue(), extent.bottom().rawValue(), extent.left().rawValue() };
}

extern "C" WEBCORE_EXPORT void* RenderStyle_boxReflect(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->boxReflect();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_boxDecorationBreak(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->boxDecorationBreak());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textOverflow(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textOverflow());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_wordBreak(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->wordBreak());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_overflowWrap(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->overflowWrap());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_computedLocale(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->computedLocale();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasInlineColumnAxis(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasInlineColumnAxis();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_columnProgression(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->columnProgression());
}

extern "C" WEBCORE_EXPORT float RenderStyle_columnWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->columnWidth();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAutoColumnWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAutoColumnWidth();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAutoColumnCount(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAutoColumnCount();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_specifiesColumns(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->specifiesColumns();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_columnFill(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->columnFill());
}

struct GapLengthRaw {
    bool isNormal;
    const void* length;
};

namespace {

struct GapLengthRaw convertGapLength(const WebCore::GapLength& gap) {
    // TODO(asuhan): allow access to length for normal gap and unify the paths here
    if (gap.isNormal()) {
        return { true, nullptr };
    }
    return { false, &gap.length() };
}

}  // namespace

extern "C" WEBCORE_EXPORT GapLengthRaw RenderStyle_columnGap(const void* p)
{
    return convertGapLength(static_cast<const WebCore::RenderStyle*>(p)->columnGap());
}

extern "C" WEBCORE_EXPORT GapLengthRaw RenderStyle_rowGap(const void* p)
{
    return convertGapLength(static_cast<const WebCore::RenderStyle*>(p)->rowGap());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_transformOriginX(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->transformOriginX();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_transformOriginY(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->transformOriginY();
}

extern "C" WEBCORE_EXPORT float RenderStyle_transformOriginZ(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->transformOriginZ();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_transformBox(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->transformBox());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_affectsTransform(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->affectsTransform();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasTransform(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasTransform();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_textEmphasisMarkString(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->textEmphasisMarkString();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_rubyPosition(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->rubyPosition());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isInterCharacterRubyPosition(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isInterCharacterRubyPosition();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_rubyAlign(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->rubyAlign());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_rubyOverhang(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->rubyOverhang());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textOrientation(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textOrientation());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_objectFit(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->objectFit());
}

struct LengthPointRaw {
    const void* x;
    const void* y;
};

extern "C" WEBCORE_EXPORT LengthPointRaw RenderStyle_objectPosition(const void* p)
{
    const auto& object_position = static_cast<const WebCore::RenderStyle*>(p)->objectPosition();
    return { &object_position.x, &object_position.y };
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_initialLetterDrop(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->initialLetterDrop();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_initialLetterHeight(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->initialLetterHeight();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_eventListenerRegionTypes(const void* p)
{
    auto o = static_cast<const WebCore::RenderStyle*>(p)->eventListenerRegionTypes();
    return o.toRaw();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_effectiveInert(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->effectiveInert();
}

struct LengthBoxRaw {
    const void* top;
    const void* right;
    const void* bottom;
    const void* left;
};

extern "C" WEBCORE_EXPORT LengthBoxRaw RenderStyle_scrollMargin(const void* p)
{
    auto& scrollMargin = static_cast<const WebCore::RenderStyle*>(p)->scrollMargin();
    return { &scrollMargin.top(), &scrollMargin.right(), &scrollMargin.bottom(), &scrollMargin.left() };
}

extern "C" WEBCORE_EXPORT LengthBoxRaw RenderStyle_scrollPadding(const void* p)
{
    auto& scrollPadding = static_cast<const WebCore::RenderStyle*>(p)->scrollPadding();
    return { &scrollPadding.top(), &scrollPadding.right(), &scrollPadding.bottom(), &scrollPadding.left() };
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasSnapPosition(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasSnapPosition();
}

struct ScrollSnapAlignRaw {
    uint8_t blockAlign;
    uint8_t inlineAlign;
};

extern "C" WEBCORE_EXPORT ScrollSnapAlignRaw RenderStyle_scrollSnapAlign(const void* p)
{
    auto& scrollSnapAlign = static_cast<const WebCore::RenderStyle*>(p)->scrollSnapAlign();
    return { static_cast<uint8_t>(scrollSnapAlign.blockAlign), static_cast<uint8_t>(scrollSnapAlign.inlineAlign) };
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_scrollSnapStop(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->scrollSnapStop());
}

struct ScrollbarGutterRaw {
    bool isAuto;
    bool bothEdges;
};

extern "C" WEBCORE_EXPORT ScrollbarGutterRaw RenderStyle_scrollbarGutter(const void* p)
{
    const auto raw = static_cast<const WebCore::RenderStyle*>(p)->scrollbarGutter();
    return { raw.isAuto, raw.bothEdges };
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_scrollbarWidth(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->scrollbarWidth());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textSecurity(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textSecurity());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isHorizontalWritingMode(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isHorizontalWritingMode();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isVerticalWritingMode(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isVerticalWritingMode();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isFlippedLinesWritingMode(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isFlippedLinesWritingMode();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isFlippedBlocksWritingMode(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isFlippedBlocksWritingMode();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_blockFlowDirection(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->blockFlowDirection());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_typographicMode(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->typographicMode() == WebCore::TypographicMode::Vertical;
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_imageOrientation(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->imageOrientation().orientation());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_imageRendering(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->imageRendering());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_filter(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->filter();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasFilter(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasFilter();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasReferenceFilterOnly(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasReferenceFilterOnly();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBackdropFilter(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBackdropFilter();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAppleColorFilter(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAppleColorFilter();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isInSubtreeWithBlendMode(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isInSubtreeWithBlendMode();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_blendMode(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->blendMode());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBlendMode(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBlendMode();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isolation(const void* p)
{
    return static_cast<bool>(static_cast<const WebCore::RenderStyle*>(p)->isolation());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_usesStandardScrollbarStyle(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->usesStandardScrollbarStyle();
}

struct LayoutSizeRaw {
    int32_t width;
    int32_t height;
};

struct LayoutRectRaw {
    int32_t x;
    int32_t y;
    int32_t width;
    int32_t height;
};

struct RoundedRectRadiiRaw {
    LayoutSizeRaw topLeft;
    LayoutSizeRaw topRight;
    LayoutSizeRaw bottomLeft;
    LayoutSizeRaw bottomRight;
};

struct RoundedRectRaw {
    LayoutRectRaw rect;
    RoundedRectRadiiRaw radii;
};

struct BorderDataRadiiRaw {
    LengthSizeRaw topLeft;
    LengthSizeRaw topRight;
    LengthSizeRaw bottomLeft;
    LengthSizeRaw bottomRight;
};

struct OptionalBorderDataRadiiRaw {
    BorderDataRadiiRaw value;
    bool is_valid;
};

extern "C" WEBCORE_EXPORT BorderDataRadiiRaw RenderStyle_borderRadii(const void* p)
{
    const auto& radii = static_cast<const WebCore::RenderStyle*>(p)->borderRadii();
    return {
        { &radii.topLeft.width, &radii.topLeft.height },
        { &radii.topRight.width, &radii.topRight.height },
        { &radii.bottomLeft.width, &radii.bottomLeft.height },
        { &radii.bottomRight.width, &radii.bottomRight.height },
    };
}

namespace {

LayoutRectRaw convertLayoutRect(const WebCore::LayoutRect& r)
{
    return { r.x().rawValue(), r.y().rawValue(), r.width().rawValue(), r.height().rawValue() };
}

WebCore::LayoutRect convertLayoutRectRaw(const LayoutRectRaw& r)
{
    return { WebCore::LayoutUnit::fromRawValue(r.x), WebCore::LayoutUnit::fromRawValue(r.y), WebCore::LayoutUnit::fromRawValue(r.width), WebCore::LayoutUnit::fromRawValue(r.height) };
}

} // namespace

extern "C" WEBCORE_EXPORT RoundedRectRaw RenderStyle_getRoundedInnerBorderFor_instance(
    const void* p,
    LayoutRectRaw borderRectRaw,
    int32_t topWidthRaw,
    int32_t bottomWidthRaw,
    int32_t leftWidthRaw,
    int32_t rightWidthRaw,
    bool includeLogicalLeftEdge,
    bool includeLogicalRightEdge)
{
    const auto borderRect = convertLayoutRectRaw(borderRectRaw);
    const auto topWidth = WebCore::LayoutUnit::fromRawValue(topWidthRaw);
    const auto bottomWidth = WebCore::LayoutUnit::fromRawValue(bottomWidthRaw);
    const auto leftWidth = WebCore::LayoutUnit::fromRawValue(leftWidthRaw);
    const auto rightWidth = WebCore::LayoutUnit::fromRawValue(rightWidthRaw);
    const auto rounded_rect = static_cast<const WebCore::RenderStyle*>(p)->getRoundedInnerBorderFor(
        borderRect,
        topWidth,
        bottomWidth,
        leftWidth,
        rightWidth,
        includeLogicalLeftEdge,
        includeLogicalRightEdge);
    RoundedRectRadiiRaw rounded_radii {
        { rounded_rect.radii().topLeft().width().rawValue(), rounded_rect.radii().topLeft().height().rawValue() },
        { rounded_rect.radii().topRight().width().rawValue(), rounded_rect.radii().topRight().height().rawValue() },
        { rounded_rect.radii().bottomLeft().width().rawValue(), rounded_rect.radii().bottomLeft().height().rawValue() },
        { rounded_rect.radii().bottomRight().width().rawValue(), rounded_rect.radii().bottomRight().height().rawValue() },
    };
    return { convertLayoutRect(rounded_rect.rect()), rounded_radii };
}

extern "C" WEBCORE_EXPORT RoundedRectRaw RenderStyle_getRoundedInnerBorderFor(
    LayoutRectRaw borderRectRaw,
    int32_t topWidthRaw,
    int32_t bottomWidthRaw,
    int32_t leftWidthRaw,
    int32_t rightWidthRaw,
    OptionalBorderDataRadiiRaw radiiRaw,
    bool isHorizontalWritingMode,
    bool includeLogicalLeftEdge,
    bool includeLogicalRightEdge)
{
    const auto borderRect = convertLayoutRectRaw(borderRectRaw);
    const auto topWidth = WebCore::LayoutUnit::fromRawValue(topWidthRaw);
    const auto bottomWidth = WebCore::LayoutUnit::fromRawValue(bottomWidthRaw);
    const auto leftWidth = WebCore::LayoutUnit::fromRawValue(leftWidthRaw);
    const auto rightWidth = WebCore::LayoutUnit::fromRawValue(rightWidthRaw);
    std::optional<WebCore::BorderDataRadii> radii;
    if (radiiRaw.is_valid) {
        radii = WebCore::BorderDataRadii {
            { *static_cast<const WebCore::Length*>(radiiRaw.value.topLeft.width), *static_cast<const WebCore::Length*>(radiiRaw.value.topLeft.height) },
            { *static_cast<const WebCore::Length*>(radiiRaw.value.topRight.width), *static_cast<const WebCore::Length*>(radiiRaw.value.topRight.height) },
            { *static_cast<const WebCore::Length*>(radiiRaw.value.bottomLeft.width), *static_cast<const WebCore::Length*>(radiiRaw.value.bottomLeft.height) },
            { *static_cast<const WebCore::Length*>(radiiRaw.value.bottomRight.width), *static_cast<const WebCore::Length*>(radiiRaw.value.bottomRight.height) },
        };
    }
    const auto rounded_rect = WebCore::RenderStyle::getRoundedInnerBorderFor(
        borderRect,
        topWidth,
        bottomWidth,
        leftWidth,
        rightWidth,
        radii,
        isHorizontalWritingMode,
        includeLogicalLeftEdge,
        includeLogicalRightEdge);
    RoundedRectRadiiRaw rounded_radii {
        { rounded_rect.radii().topLeft().width().rawValue(), rounded_rect.radii().topLeft().height().rawValue() },
        { rounded_rect.radii().topRight().width().rawValue(), rounded_rect.radii().topRight().height().rawValue() },
        { rounded_rect.radii().bottomLeft().width().rawValue(), rounded_rect.radii().bottomLeft().height().rawValue() },
        { rounded_rect.radii().bottomRight().width().rawValue(), rounded_rect.radii().bottomRight().height().rawValue() },
    };
    return { convertLayoutRect(rounded_rect.rect()), rounded_radii };
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_usedZIndex(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->usedZIndex();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAutoUsedZIndex(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAutoUsedZIndex();
}

extern "C" WEBCORE_EXPORT void RenderStyle_setUsedZIndex(const void* p, int32_t index)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setUsedZIndex(index);
}

extern "C" WEBCORE_EXPORT void RenderStyle_setFlexGrow(const void* p, float grow)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setFlexGrow(grow);
}

extern "C" WEBCORE_EXPORT void RenderStyle_setMinWidth(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setMinWidth(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setMinHeight(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setMinHeight(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setWidth(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setWidth(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setHeight(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setHeight(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setLogicalWidth(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setLogicalWidth(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setLogicalHeight(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setLogicalHeight(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setMarginTop(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setMarginTop(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setMarginBottom(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setMarginBottom(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setMarginLeft(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setMarginLeft(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setMarginRight(const void* p, const void* length)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setMarginRight(WebCore::Length(*static_cast<const WebCore::Length*>(length)));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setFlexShrink(const void* p, float shrink)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setFlexShrink(shrink);
}

extern "C" WEBCORE_EXPORT void RenderStyle_setAlignSelfPosition(const void* p, uint8_t position)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setAlignSelfPosition(static_cast<WebCore::ItemPosition>(position));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setFlexDirection(const void* p, uint8_t direction)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setFlexDirection(static_cast<WebCore::FlexDirection>(direction));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setFlexWrap(const void* p, uint8_t wrap)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setFlexWrap(static_cast<WebCore::FlexWrap>(wrap));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setColumnSpan(const void* p, bool span)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setColumnSpan(span ? WebCore::ColumnSpan::All : WebCore::ColumnSpan::None);
}

extern "C" WEBCORE_EXPORT void RenderStyle_setLineBoxContain(const void* p, uint8_t c)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setLineBoxContain(static_cast<WebCore::LineBoxContain>(c));
}

extern "C" WEBCORE_EXPORT float RenderStyle_computedStrokeWidth(const void* p, int32_t width, int32_t height)
{
    return static_cast<const WebCore::RenderStyle*>(p)->computedStrokeWidth(WebCore::IntSize(width, height));
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasExplicitlySetStrokeWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasExplicitlySetStrokeWidth();
}

extern "C" WEBCORE_EXPORT void* RenderStyle_willChange(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->willChange();
}

extern "C" WEBCORE_EXPORT LengthPointRaw RenderStyle_initialObjectPosition()
{
    const auto length_point = WebCore::RenderStyle::initialObjectPosition();
    return { new WebCore::Length(length_point.x), new WebCore::Length(length_point.y) };
}

extern "C" WEBCORE_EXPORT void* RenderStyle_initialMinSize()
{
    return new WebCore::Length(WebCore::RenderStyle::initialMinSize());
}

extern "C" WEBCORE_EXPORT void* RenderStyle_initialMaxSize()
{
    return new WebCore::Length(WebCore::RenderStyle::initialMaxSize());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_backgroundColor(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->backgroundColor();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_hyphenString(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->hyphenString();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isDisplayInlineType(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isDisplayInlineType();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isOriginalDisplayInlineType(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isOriginalDisplayInlineType();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isDisplayFlexibleBoxIncludingDeprecatedOrGridBox(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isDisplayFlexibleBoxIncludingDeprecatedOrGridBox();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isDisplayBlockLevel(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isDisplayBlockLevel();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isOriginalDisplayBlockType(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isOriginalDisplayBlockType();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isDisplayTableOrTablePart(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isDisplayTableOrTablePart();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isOriginalDisplayListItemType(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isOriginalDisplayListItemType();
}

struct SRGBARaw {
    uint8_t red;
    uint8_t green;
    uint8_t blue;
    uint8_t alpha;
};

extern "C" WEBCORE_EXPORT SRGBARaw RenderStyle_colorResolvingCurrentColor(const void* p, const void* colorRaw, bool visitedLink)
{
    const auto& color = *static_cast<const WebCore::StyleColor*>(colorRaw);
    const auto currentColor = static_cast<const WebCore::RenderStyle*>(p)->colorResolvingCurrentColor(color, visitedLink);
    const auto [r, g, b, a] = currentColor.tryGetAsSRGBABytes()->resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT SRGBARaw RenderStyle_visitedDependentColorWithColorFilter(const void* p, uint16_t colorPropertyRaw, uint32_t paintBehaviorRaw)
{
    const auto colorProperty = static_cast<WebCore::CSSPropertyID>(colorPropertyRaw);
    const auto paintBehavior = OptionSet<WebCore::PaintBehavior>::fromRaw(paintBehaviorRaw);
    const auto color = static_cast<const WebCore::RenderStyle*>(p)->visitedDependentColorWithColorFilter(colorProperty, paintBehavior);
    const auto [r, g, b, a] = color.tryGetAsSRGBABytes()->resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT SRGBARaw RenderStyle_colorByApplyingColorFilter(const void* p, SRGBARaw color)
{
    const auto new_color = static_cast<const WebCore::RenderStyle*>(p)->colorByApplyingColorFilter(WebCore::SRGBA { color.red, color.green, color.blue, color.alpha });
    const auto [r, g, b, a] = new_color.tryGetAsSRGBABytes()->resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT float RenderStyle_letterSpacing(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->letterSpacing();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_getBoxShadowHorizontalExtentLeft(const void* p)
{
    WebCore::LayoutUnit left;
    WebCore::LayoutUnit right;
    static_cast<const WebCore::RenderStyle*>(p)->getBoxShadowHorizontalExtent(left, right);
    return left;
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_getBoxShadowHorizontalExtentRight(const void* p)
{
    WebCore::LayoutUnit left;
    WebCore::LayoutUnit right;
    static_cast<const WebCore::RenderStyle*>(p)->getBoxShadowHorizontalExtent(left, right);
    return right;
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_getBoxShadowVerticalExtentTop(const void* p)
{
    WebCore::LayoutUnit top;
    WebCore::LayoutUnit bottom;
    static_cast<const WebCore::RenderStyle*>(p)->getBoxShadowVerticalExtent(top, bottom);
    return top.rawValue();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_getBoxShadowVerticalExtentBottom(const void* p)
{
    WebCore::LayoutUnit top;
    WebCore::LayoutUnit bottom;
    static_cast<const WebCore::RenderStyle*>(p)->getBoxShadowVerticalExtent(top, bottom);
    return bottom.rawValue();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBorder(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBorder();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBorderImage(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBorderImage();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasUsedAppearance(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasUsedAppearance();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBackground(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBackground();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBorderImageOutsets(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBorderImageOutsets();
}

extern "C" WEBCORE_EXPORT LayoutBoxExtentRaw RenderStyle_borderImageOutsets(const void* p)
{
    const auto extent = static_cast<const WebCore::RenderStyle*>(p)->borderImageOutsets();
    return { extent.top().rawValue(), extent.right().rawValue(), extent.bottom().rawValue(), extent.left().rawValue() };
}

extern "C" WEBCORE_EXPORT LayoutBoxExtentRaw RenderStyle_maskBorderOutsets(const void* p)
{
    const auto extent = static_cast<const WebCore::RenderStyle*>(p)->maskBorderOutsets();
    return { extent.top().rawValue(), extent.right().rawValue(), extent.bottom().rawValue(), extent.left().rawValue() };
}

struct IntOutsetsRaw {
    int32_t top;
    int32_t right;
    int32_t bottom;
    int32_t left;
};

extern "C" WEBCORE_EXPORT IntOutsetsRaw RenderStyle_filterOutsets(const void* p)
{
    const auto outsets = static_cast<const WebCore::RenderStyle*>(p)->filterOutsets();
    return { outsets.top(), outsets.right(), outsets.bottom(), outsets.left() };
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasStaticInlinePosition(const void* p, bool horizontal)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasStaticInlinePosition(horizontal);
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasStaticBlockPosition(const void* p, bool horizontal)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasStaticBlockPosition(horizontal);
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasViewportConstrainedPosition(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasViewportConstrainedPosition();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasVisibleBorder(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasVisibleBorder();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasPadding(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasPadding();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBackgroundImage(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBackgroundImage();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAnyFixedBackground(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAnyFixedBackground();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasEntirelyFixedBackground(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasEntirelyFixedBackground();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasBorderRadius(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasBorderRadius();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasOutline(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasOutline();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_outlineStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->outlineStyle());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isOverflowVisible(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isOverflowVisible();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_overscrollBehaviorX(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->overscrollBehaviorX());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_overscrollBehaviorY(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->overscrollBehaviorY());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_usedVisibility(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->usedVisibility());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_verticalAlign(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->verticalAlign());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_verticalAlignLength(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->verticalAlignLength();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_lineHeight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->lineHeight();
}

extern "C" WEBCORE_EXPORT float RenderStyle_computedLineHeight(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->computedLineHeight();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_autoWrap(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->autoWrap();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_preserveNewline(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->preserveNewline();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_textShadow(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->textShadow();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_textShadowExtent_top(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->textShadowExtent().top().rawValue();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_textShadowExtent_right(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->textShadowExtent().right().rawValue();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_textShadowExtent_bottom(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->textShadowExtent().bottom().rawValue();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_textShadowExtent_left(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->textShadowExtent().left().rawValue();
}

extern "C" WEBCORE_EXPORT float RenderStyle_textStrokeWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->textStrokeWidth();
}

extern "C" WEBCORE_EXPORT float RenderStyle_opacity(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->opacity();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasOpacity(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasOpacity();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_usedAppearance(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->usedAppearance());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_nbspMode(const void* p)
{
    return static_cast<bool>(static_cast<const WebCore::RenderStyle*>(p)->nbspMode());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_lineBreak(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->lineBreak());
}

extern "C" WEBCORE_EXPORT int16_t RenderStyle_hyphenationLimitLines(const void* p)
{
    return static_cast<int16_t>(static_cast<const WebCore::RenderStyle*>(p)->hyphenationLimitLines());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_hyphens(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->hyphens());
}

extern "C" WEBCORE_EXPORT int16_t RenderStyle_hyphenationLimitBefore(const void* p)
{
    return static_cast<uint16_t>(static_cast<const WebCore::RenderStyle*>(p)->hyphenationLimitBefore());
}

extern "C" WEBCORE_EXPORT int16_t RenderStyle_hyphenationLimitAfter(const void* p)
{
    return static_cast<uint16_t>(static_cast<const WebCore::RenderStyle*>(p)->hyphenationLimitAfter());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_columnSpan(const void* p)
{
    return static_cast<bool>(static_cast<const WebCore::RenderStyle*>(p)->columnSpan());
}

extern "C" WEBCORE_EXPORT uint16_t RenderStyle_columnCount(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->columnCount();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_columnRuleStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->columnRuleStyle());
}

extern "C" WEBCORE_EXPORT uint16_t RenderStyle_columnRuleWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->columnRuleWidth();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_columnRuleIsTransparent(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->columnRuleIsTransparent();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textEmphasisMark(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textEmphasisMark());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textEmphasisPosition(const void* p)
{
    const auto textEmphasisPosition = static_cast<const WebCore::RenderStyle*>(p)->textEmphasisPosition();
    return static_cast<uint8_t>(textEmphasisPosition.toRaw());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasTextCombine(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasTextCombine();
}

extern "C" WEBCORE_EXPORT void RenderStyle_setFloating(const void* p, uint8_t v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setFloating(static_cast<WebCore::Float>(v));
}

extern "C" WEBCORE_EXPORT bool RenderStyle_borderIsEquivalentForPainting(const void* p, const void* other)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderIsEquivalentForPainting(*static_cast<const WebCore::RenderStyle*>(other));
}

struct ScopedNameRaw {
    const void* name;
    int8_t scopeOrdinal;
    bool isIdentifier;
    bool is_valid;
};

extern "C" WEBCORE_EXPORT ScopedNameRaw RenderStyle_viewTransitionName(const void* p)
{
    auto transitionName = static_cast<const WebCore::RenderStyle*>(p)->viewTransitionName();
    if (!transitionName) {
        return { nullptr, 0, false, false };
    }
    return {
        new AtomString(transitionName->name),
        static_cast<int8_t>(transitionName->scopeOrdinal),
        transitionName->isIdentifier,
        true
    };
}

extern "C" WEBCORE_EXPORT void RenderStyle_setDisplay(const void* p, uint8_t value)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setDisplay(static_cast<WebCore::DisplayType>(value));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setPosition(const void* p, uint8_t v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setPosition(static_cast<WebCore::PositionType>(v));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setTextAlign(const void* p, uint8_t v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setTextAlign(static_cast<WebCore::TextAlignMode>(v));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setDirection(const void* p, bool v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setDirection(v ? WebCore::TextDirection::RTL : WebCore::TextDirection::LTR);
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textAlignLast(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textAlignLast());
}

extern "C" WEBCORE_EXPORT LengthBoxRaw RenderStyle_clip(const void* p)
{
    auto& clip = static_cast<const WebCore::RenderStyle*>(p)->clip();
    return { &clip.top(), &clip.right(), &clip.bottom(), &clip.left() };
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasClip(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasClip();
}

extern "C" WEBCORE_EXPORT uint16_t RenderStyle_lineFitEdge(const void* p)
{
    const auto lineFitEdge = static_cast<const WebCore::RenderStyle*>(p)->lineFitEdge();
    return (static_cast<uint8_t>(lineFitEdge.over) * 256) | static_cast<uint8_t>(lineFitEdge.under);
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_marginTrim(const void* p)
{
    const auto marginTrim = static_cast<const WebCore::RenderStyle*>(p)->marginTrim();
    return marginTrim.toRaw();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textIndentType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textIndentType());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textDecorationSkipInk(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textDecorationSkipInk());
}

extern "C" WEBCORE_EXPORT float RenderStyle_usedZoom(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->usedZoom();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_backgroundClip(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->backgroundClip());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_backgroundSizeType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->backgroundSizeType());
}

extern "C" WEBCORE_EXPORT LengthSizeRaw RenderStyle_backgroundSizeLength(const void* p)
{
    const auto& length = static_cast<const WebCore::RenderStyle*>(p)->backgroundSizeLength();
    return { &length.width, &length.height };
}

// Lives here rather than in FillLayer.cpp, which would need its own LengthSizeRaw.
extern "C" WEBCORE_EXPORT LengthSizeRaw FillLayer_sizeLength(const void* p)
{
    const auto& length = static_cast<const WebCore::FillLayer*>(p)->sizeLength();
    return { &length.width, &length.height };
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasTransformRelatedProperty(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasTransformRelatedProperty();
}

struct FloatRectRaw {
    float x;
    float y;
    float width;
    float height;
};

struct TransformOperationDataRaw {
    FloatRectRaw boundingBox;
    bool isSVGRenderer;
};

extern "C" WEBCORE_EXPORT void RenderStyle_applyTransform(const void* p, void* transformRaw, TransformOperationDataRaw transformDataRaw, uint8_t optionsRaw)
{
    auto& transform = *static_cast<WebCore::TransformationMatrix*>(transformRaw);
    // TODO(asuhan): handle motionPathData in transform operation data
    WebCore::TransformOperationData transformData(
        {
            transformDataRaw.boundingBox.x,
            transformDataRaw.boundingBox.y,
            transformDataRaw.boundingBox.width,
            transformDataRaw.boundingBox.height
        },
        std::nullopt,
        transformDataRaw.isSVGRenderer);
    return static_cast<const WebCore::RenderStyle*>(p)->applyTransform(transform, transformData, OptionSet<WebCore::RenderStyle::TransformOperationOption>::fromRaw(optionsRaw));
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasPositionedMask(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasPositionedMask();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasMask(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasMask();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_backfaceVisibility(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->backfaceVisibility());
}

extern "C" WEBCORE_EXPORT float RenderStyle_perspective(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->perspective();
}

extern "C" WEBCORE_EXPORT float RenderStyle_usedPerspective(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->usedPerspective();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasPerspective(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasPerspective();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_perspectiveOriginX(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->perspectiveOriginX();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_perspectiveOriginY(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->perspectiveOriginY();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_lineBoxContain(const void* p)
{
    const auto lineBoxContain = static_cast<const WebCore::RenderStyle*>(p)->lineBoxContain();
    return lineBoxContain.toRaw();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_equal(const void* p, const void* other)
{
    return *static_cast<const WebCore::RenderStyle*>(p) == *static_cast<const WebCore::RenderStyle*>(other);
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textUnderlinePosition(const void* p)
{
    const auto textUnderlinePosition = static_cast<const WebCore::RenderStyle*>(p)->textUnderlinePosition();
    return textUnderlinePosition.toRaw();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textDecorationStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textDecorationStyle());
}

extern "C" WEBCORE_EXPORT float RenderStyle_borderLeftWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderLeftWidth();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_borderLeftStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->borderLeftStyle());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_borderLeftIsTransparent(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderLeftIsTransparent();
}

extern "C" WEBCORE_EXPORT float RenderStyle_borderRightWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderRightWidth();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_borderRightStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->borderRightStyle());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_borderRightIsTransparent(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderRightIsTransparent();
}

extern "C" WEBCORE_EXPORT float RenderStyle_borderTopWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderTopWidth();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_borderTopStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->borderTopStyle());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_borderTopIsTransparent(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderTopIsTransparent();
}

extern "C" WEBCORE_EXPORT float RenderStyle_borderBottomWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderBottomWidth();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_borderBottomStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->borderBottomStyle());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_borderBottomIsTransparent(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->borderBottomIsTransparent();
}

extern "C" WEBCORE_EXPORT float RenderStyle_outlineSize(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->outlineSize();
}

extern "C" WEBCORE_EXPORT float RenderStyle_outlineWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->outlineWidth();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_outlineStyleIsAuto(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->outlineStyleIsAuto() == WebCore::OutlineIsAuto::On;
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasOutlineInVisualOverflow(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasOutlineInVisualOverflow();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_clipLeft(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->clipLeft();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_clipRight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->clipRight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_clipTop(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->clipTop();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_clipBottom(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->clipBottom();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_fieldSizing(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->fieldSizing() == WebCore::FieldSizing::Content;
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_textIndent(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->textIndent();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_textBoxTrim(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->textBoxTrim());
}

struct TextEdgeRaw {
    uint8_t over;
    uint8_t under;
};

extern "C" WEBCORE_EXPORT TextEdgeRaw RenderStyle_textBoxEdge(const void* p)
{
    const auto edge = static_cast<const WebCore::RenderStyle*>(p)->textBoxEdge();
    return { static_cast<uint8_t>(edge.over), static_cast<uint8_t>(edge.under) };
}

struct TextDecorationThicknessRaw {
    uint8_t type;
    const void* length;
};

extern "C" WEBCORE_EXPORT TextDecorationThicknessRaw RenderStyle_textDecorationThickness(const void* p)
{
    const auto thickness = static_cast<const WebCore::RenderStyle*>(p)->textDecorationThickness();
    if (thickness.isAuto())
        return { static_cast<uint8_t>(WebCore::TextDecorationThickness::Type::Auto), nullptr };
    if (thickness.isFromFont())
        return { static_cast<uint8_t>(WebCore::TextDecorationThickness::Type::FromFont), nullptr };
    return { static_cast<uint8_t>(WebCore::TextDecorationThickness::Type::Length), new WebCore::Length(thickness.length()) };
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isFixedTableLayout(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isFixedTableLayout();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginTop(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginTop();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginBottom(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginBottom();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginLeft(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginLeft();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginStart(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginStart();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginBefore(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginBefore();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginAfter(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginAfter();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginEnd(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginEnd();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginStartUsing(const void* p, const void* other_style_raw)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginStartUsing(static_cast<const WebCore::RenderStyle*>(other_style_raw));
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginEndUsing(const void* p, const void* other_style_raw)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginEndUsing(static_cast<const WebCore::RenderStyle*>(other_style_raw));
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginBeforeUsing(const void* p, const void* other_style_raw)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginBeforeUsing(static_cast<const WebCore::RenderStyle*>(other_style_raw));
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginAfterUsing(const void* p, const void* other_style_raw)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginAfterUsing(static_cast<const WebCore::RenderStyle*>(other_style_raw));
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_aspectRatioType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->aspectRatioType());
}

extern "C" WEBCORE_EXPORT double RenderStyle_aspectRatioWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->aspectRatioWidth();
}

extern "C" WEBCORE_EXPORT double RenderStyle_aspectRatioHeight(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->aspectRatioHeight();
}

extern "C" WEBCORE_EXPORT double RenderStyle_aspectRatioLogicalWidth(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->aspectRatioLogicalWidth();
}

extern "C" WEBCORE_EXPORT double RenderStyle_aspectRatioLogicalHeight(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->aspectRatioLogicalHeight();
}

extern "C" WEBCORE_EXPORT double RenderStyle_logicalAspectRatio(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->logicalAspectRatio();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_boxSizingForAspectRatio(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->boxSizingForAspectRatio() == WebCore::BoxSizing::BorderBox;
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAspectRatio(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAspectRatio();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_boxAlign(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->boxAlign());
}

extern "C" WEBCORE_EXPORT float RenderStyle_boxFlex(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->boxFlex();
}

extern "C" WEBCORE_EXPORT uint32_t RenderStyle_boxFlexGroup(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->boxFlexGroup();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_boxLines(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->boxLines() == WebCore::BoxLines::Multiple;
}

extern "C" WEBCORE_EXPORT bool RenderStyle_boxOrient(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->boxOrient() == WebCore::BoxOrient::Vertical;
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_boxPack(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->boxPack());
}

extern "C" WEBCORE_EXPORT uint32_t RenderStyle_gridAutoRepeatColumnsInsertionPoint(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->gridAutoRepeatColumnsInsertionPoint();
}

extern "C" WEBCORE_EXPORT uint32_t RenderStyle_gridAutoRepeatRowsInsertionPoint(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->gridAutoRepeatRowsInsertionPoint();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_gridAutoRepeatColumnsType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->gridAutoRepeatColumnsType());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_gridAutoRepeatRowsType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->gridAutoRepeatRowsType());
}

extern "C" WEBCORE_EXPORT uint64_t RenderStyle_namedGridAreaRowCount(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->namedGridAreaRowCount();
}

extern "C" WEBCORE_EXPORT uint64_t RenderStyle_namedGridAreaColumnCount(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->namedGridAreaColumnCount();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_gridAutoFlow(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->gridAutoFlow());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isGridAutoFlowDirectionColumn(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isGridAutoFlowDirectionColumn();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isGridAutoFlowAlgorithmDense(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isGridAutoFlowAlgorithmDense();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_marginRight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->marginRight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingLeft(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingLeft();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingRight(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingRight();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingBefore(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingBefore();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingAfter(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingAfter();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingStart(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingStart();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingEnd(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingEnd();
}

extern "C" WEBCORE_EXPORT uint16_t RenderStyle_widows(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->widows();
}

extern "C" WEBCORE_EXPORT uint16_t RenderStyle_orphans(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->orphans();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAutoWidows(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAutoWidows();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAutoOrphans(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAutoOrphans();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_breakInside(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->breakInside());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_breakBefore(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->breakBefore());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_breakAfter(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->breakAfter());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingTop(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingTop();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_paddingBottom(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->paddingBottom();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_hangingPunctuation(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hangingPunctuation().toRaw();
}

extern "C" WEBCORE_EXPORT float RenderStyle_outlineOffset(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->outlineOffset();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_usedContain(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->usedContain().toRaw();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_containsPaint(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->containsPaint();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_containsLayoutOrPaint(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->containsLayoutOrPaint();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_containerType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->containerType());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_contentVisibility(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->contentVisibility());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_usedContentVisibility(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->usedContentVisibility());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasSkippedContent(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasSkippedContent();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_containIntrinsicWidthType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicWidthType());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_containIntrinsicHeightType(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicHeightType());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_containIntrinsicWidthHasAuto(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicWidthHasAuto();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_containIntrinsicHeightHasAuto(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicHeightHasAuto();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_containIntrinsicLogicalWidthHasAuto(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicLogicalWidthHasAuto();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_containIntrinsicLogicalHeightHasAuto(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicLogicalHeightHasAuto();
}

extern "C" WEBCORE_EXPORT void* RenderStyle_containIntrinsicWidth(const void* p)
{
    const auto width = static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicWidth();
    return width ? new WebCore::Length(*width) : nullptr;
}

extern "C" WEBCORE_EXPORT void* RenderStyle_containIntrinsicHeight(const void* p)
{
    const auto height = static_cast<const WebCore::RenderStyle*>(p)->containIntrinsicHeight();
    return height ? new WebCore::Length(*height) : nullptr;
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasAutoLengthContainIntrinsicSize(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasAutoLengthContainIntrinsicSize();
}

extern "C" WEBCORE_EXPORT int32_t RenderStyle_order(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->order();
}

extern "C" WEBCORE_EXPORT float RenderStyle_flexGrow(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->flexGrow();
}

extern "C" WEBCORE_EXPORT float RenderStyle_flexShrink(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->flexShrink();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_flexBasis(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->flexBasis();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_flexDirection(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->flexDirection());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isRowFlexDirection(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isRowFlexDirection();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_isColumnFlexDirection(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->isColumnFlexDirection();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_flexWrap(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->flexWrap());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_gridSubgridRows(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->gridSubgridRows());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_gridSubgridColumns(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->gridSubgridColumns());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_gridMasonryRows(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->gridMasonryRows();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_gridMasonryColumns(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->gridMasonryColumns();
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_boxSizing(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->boxSizing());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_userModify(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->userModify());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_userDrag(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->userDrag());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_userSelect(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->userSelect());
}

struct StyleContentAlignmentDataRaw {
    uint8_t position;
    uint8_t distribution;
    uint8_t overflow;
};

extern "C" WEBCORE_EXPORT StyleContentAlignmentDataRaw RenderStyle_alignContent(const void* p)
{
    const auto align_content = static_cast<const WebCore::RenderStyle*>(p)->alignContent();
    return { static_cast<uint8_t>(align_content.position()), static_cast<uint8_t>(align_content.distribution()), static_cast<uint8_t>(align_content.overflow()) };
}

struct BorderValueRaw {
    float width;
    uint8_t style;
    bool isTransparent;
};

static BorderValueRaw convertBorderValue(const WebCore::BorderValue& border)
{
    return { border.width(), static_cast<uint8_t>(border.style()), border.isTransparent() };
}

extern "C" WEBCORE_EXPORT BorderValueRaw RenderStyle_borderLeft(const void* p)
{
    return convertBorderValue(static_cast<const WebCore::RenderStyle*>(p)->borderLeft());
}

extern "C" WEBCORE_EXPORT BorderValueRaw RenderStyle_borderRight(const void* p)
{
    return convertBorderValue(static_cast<const WebCore::RenderStyle*>(p)->borderRight());
}

extern "C" WEBCORE_EXPORT BorderValueRaw RenderStyle_borderTop(const void* p)
{
    return convertBorderValue(static_cast<const WebCore::RenderStyle*>(p)->borderTop());
}

extern "C" WEBCORE_EXPORT BorderValueRaw RenderStyle_borderBottom(const void* p)
{
    return convertBorderValue(static_cast<const WebCore::RenderStyle*>(p)->borderBottom());
}

struct CounterDirectivesRaw {
    int32_t resetValue;
    int32_t incrementValue;
    int32_t setValue;
    bool hasResetValue;
    bool hasIncrementValue;
    bool hasSetValue;
};

extern "C" WEBCORE_EXPORT const void* RenderStyle_counterDirectives(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->counterDirectives();
}

extern "C" WEBCORE_EXPORT CounterDirectivesRaw CounterDirectiveMap_get(const void* p, const void* name)
{
    auto directives = static_cast<const WebCore::CounterDirectiveMap*>(p)->map.get(AtomString(*static_cast<const String*>(name)));
    return { directives.resetValue.value_or(0), directives.incrementValue.value_or(0), directives.setValue.value_or(0),
        directives.resetValue.has_value(), directives.incrementValue.has_value(), directives.setValue.has_value() };
}

struct StyleSelfAlignmentDataRaw {
    uint8_t position;
    uint8_t overflow;
    bool isLegacy;
};

static StyleSelfAlignmentDataRaw convertStyleSelfAlignmentData(const WebCore::StyleSelfAlignmentData& data)
{
    return { static_cast<uint8_t>(data.position()), static_cast<uint8_t>(data.overflow()), data.positionType() == WebCore::ItemPositionType::Legacy };
}

static WebCore::StyleSelfAlignmentData convertStyleSelfAlignmentDataRaw(StyleSelfAlignmentDataRaw raw)
{
    return { static_cast<WebCore::ItemPosition>(raw.position), static_cast<WebCore::OverflowAlignment>(raw.overflow), raw.isLegacy ? WebCore::ItemPositionType::Legacy : WebCore::ItemPositionType::NonLegacy };
}

static WebCore::StyleContentAlignmentData convertStyleContentAlignmentDataRaw(StyleContentAlignmentDataRaw raw)
{
    return { static_cast<WebCore::ContentPosition>(raw.position), static_cast<WebCore::ContentDistribution>(raw.distribution), static_cast<WebCore::OverflowAlignment>(raw.overflow) };
}

extern "C" WEBCORE_EXPORT void RenderStyle_setAlignContent(const void* p, StyleContentAlignmentDataRaw data)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setAlignContent(convertStyleContentAlignmentDataRaw(data));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setAlignItems(const void* p, StyleSelfAlignmentDataRaw data)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setAlignItems(convertStyleSelfAlignmentDataRaw(data));
}

extern "C" WEBCORE_EXPORT void RenderStyle_setJustifyContent(const void* p, StyleContentAlignmentDataRaw data)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setJustifyContent(convertStyleContentAlignmentDataRaw(data));
}

extern "C" WEBCORE_EXPORT StyleSelfAlignmentDataRaw RenderStyle_alignItems(const void* p)
{
    return convertStyleSelfAlignmentData(static_cast<const WebCore::RenderStyle*>(p)->alignItems());
}

extern "C" WEBCORE_EXPORT StyleSelfAlignmentDataRaw RenderStyle_alignSelf(const void* p)
{
    return convertStyleSelfAlignmentData(static_cast<const WebCore::RenderStyle*>(p)->alignSelf());
}

extern "C" WEBCORE_EXPORT StyleSelfAlignmentDataRaw RenderStyle_justifyItems(const void* p)
{
    return convertStyleSelfAlignmentData(static_cast<const WebCore::RenderStyle*>(p)->justifyItems());
}

extern "C" WEBCORE_EXPORT StyleSelfAlignmentDataRaw RenderStyle_justifySelf(const void* p)
{
    return convertStyleSelfAlignmentData(static_cast<const WebCore::RenderStyle*>(p)->justifySelf());
}

extern "C" WEBCORE_EXPORT StyleContentAlignmentDataRaw RenderStyle_justifyContent(const void* p)
{
    const auto justify_content = static_cast<const WebCore::RenderStyle*>(p)->justifyContent();
    return { static_cast<uint8_t>(justify_content.position()), static_cast<uint8_t>(justify_content.distribution()), static_cast<uint8_t>(justify_content.overflow()) };
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_resize(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->resize());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_lineAlign(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->lineAlign());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_lineSnap(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->lineSnap());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_usedPointerEvents(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->usedPointerEvents());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_usedTransformStyle3D(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->usedTransformStyle3D());
}

extern "C" WEBCORE_EXPORT bool RenderStyle_preserves3D(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->preserves3D();
}

extern "C" WEBCORE_EXPORT void RenderStyle_setUnicodeBidi(const void* p, uint8_t v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setUnicodeBidi(static_cast<WebCore::UnicodeBidi>(v));
}

extern "C" WEBCORE_EXPORT bool RenderStyle_setFontDescription(const void* p, const void* description)
{
    return static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setFontDescription(WebCore::FontCascadeDescription { *static_cast<const WebCore::FontCascadeDescription*>(description) });
}

extern "C" WEBCORE_EXPORT void RenderStyle_setTextWrapMode(const void* p, bool v)
{
    static_cast<WebCore::RenderStyle*>(const_cast<void*>(p))->setTextWrapMode(v ? WebCore::TextWrapMode::NoWrap : WebCore::TextWrapMode::Wrap);
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_capStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->capStyle());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_paintOrder(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->paintOrder());
}

extern "C" WEBCORE_EXPORT uint8_t RenderStyle_joinStyle(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderStyle*>(p)->joinStyle());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_strokeWidth(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->strokeWidth();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_hasVisibleStroke(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->hasVisibleStroke();
}

extern "C" WEBCORE_EXPORT SRGBARaw RenderStyle_computedStrokeColor(const void* p)
{
    const auto color = static_cast<const WebCore::RenderStyle*>(p)->computedStrokeColor();
    const auto [r, g, b, a] = color.tryGetAsSRGBABytes()->resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT float RenderStyle_strokeMiterLimit(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->strokeMiterLimit();
}

extern "C" WEBCORE_EXPORT void* RenderStyle_shapeOutside(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->shapeOutside();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_shapeMargin(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->shapeMargin();
}

extern "C" WEBCORE_EXPORT void* RenderStyle_initialShapeMargin()
{
    const auto margin = WebCore::RenderStyle::initialShapeMargin();
    return new WebCore::Length(margin);
}

extern "C" WEBCORE_EXPORT float RenderStyle_shapeImageThreshold(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->shapeImageThreshold();
}

extern "C" WEBCORE_EXPORT void* RenderStyle_offsetPath(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->offsetPath();
}

struct PathOperationRaw {
    uint8_t type;
    uint8_t referenceBox;
    bool is_valid;
};

extern "C" WEBCORE_EXPORT PathOperationRaw RenderStyle_clipPath(const void* p) {
    const auto clipPath = static_cast<const WebCore::RenderStyle*>(p)->clipPath();
    if (!clipPath) {
        return { 0, 0, false };
    }
    return {
        static_cast<uint8_t>(clipPath->type()),
        static_cast<uint8_t>(clipPath->referenceBox()),
        true
    };
}

struct LineClampValueRaw {
    bool isPercentage;
    int32_t value;
};

extern "C" WEBCORE_EXPORT LineClampValueRaw RenderStyle_lineClamp(const void* p)
{
    const auto lineClamp = static_cast<const WebCore::RenderStyle*>(p)->lineClamp();
    return { lineClamp.isPercentage(), lineClamp.value() };
}

struct BlockEllipsisRaw {
    uint8_t type;
    const void* string;
};

extern "C" WEBCORE_EXPORT BlockEllipsisRaw RenderStyle_blockEllipsis(const void* p)
{
    const auto& blockEllipsis = static_cast<const WebCore::RenderStyle*>(p)->blockEllipsis();
    return BlockEllipsisRaw {
        static_cast<uint8_t>(blockEllipsis.type),
        &blockEllipsis.string
    };
}

extern "C" WEBCORE_EXPORT uint64_t RenderStyle_maxLines(const void* p)
{
    return static_cast<const WebCore::RenderStyle*>(p)->maxLines();
}

extern "C" WEBCORE_EXPORT bool RenderStyle_overflowContinue(const void* p)
{
    return static_cast<bool>(static_cast<const WebCore::RenderStyle*>(p)->overflowContinue());
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_offsetDistance(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->offsetDistance();
}

extern "C" WEBCORE_EXPORT LengthPointRaw RenderStyle_offsetPosition(const void* p)
{
    const auto& offset_position = static_cast<const WebCore::RenderStyle*>(p)->offsetPosition();
    return { &offset_position.x, &offset_position.y };
}

extern "C" WEBCORE_EXPORT LengthPointRaw RenderStyle_offsetAnchor(const void* p)
{
    const auto& offset_anchor = static_cast<const WebCore::RenderStyle*>(p)->offsetAnchor();
    return { &offset_anchor.x, &offset_anchor.y };
}

struct OffsetRotationRaw {
    float angle;
    bool hasAuto;
};

extern "C" WEBCORE_EXPORT OffsetRotationRaw RenderStyle_offsetRotate(const void* p)
{
    const auto offset_rotation = static_cast<const WebCore::RenderStyle*>(p)->offsetRotate();
    return { offset_rotation.angle(), offset_rotation.hasAuto() };
}

extern "C" WEBCORE_EXPORT void* RenderStyle_blockStepSize(const void* p)
{
    const auto blockStepSize = static_cast<const WebCore::RenderStyle*>(p)->blockStepSize();
    return blockStepSize ? new WebCore::Length(*blockStepSize) : nullptr;
}

extern "C" WEBCORE_EXPORT bool RenderStyle_scrollAnchoringSuppressionStyleDidChange(const void* p, const void* other_raw)
{
    const auto other = static_cast<const WebCore::RenderStyle*>(other_raw);
    return static_cast<const WebCore::RenderStyle*>(p)->scrollAnchoringSuppressionStyleDidChange(other);
}

extern "C" WEBCORE_EXPORT bool RenderStyle_outOfFlowPositionStyleDidChange(const void* p, const void* other_raw)
{
    const auto other = static_cast<const WebCore::RenderStyle*>(other_raw);
    return static_cast<const WebCore::RenderStyle*>(p)->outOfFlowPositionStyleDidChange(other);
}

struct GridLengthRaw {
    bool isFlex;
    double flex;
    const void* length;
};

struct GridTrackSizeRaw {
    uint8_t type;
    GridLengthRaw minTrackBreadth;
    GridLengthRaw maxTrackBreadth;
    GridLengthRaw fitContentTrackBreadth;
};

struct GridPositionRaw {
    uint8_t type;
    int32_t integerPosition;
};

extern "C" WEBCORE_EXPORT const void* RenderStyle_gridColumnTrackSizes(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->gridColumnTrackSizes();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_gridRowTrackSizes(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->gridRowTrackSizes();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_gridAutoRepeatColumns(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->gridAutoRepeatColumns();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_gridAutoRepeatRows(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->gridAutoRepeatRows();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_gridAutoColumns(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->gridAutoColumns();
}

extern "C" WEBCORE_EXPORT const void* RenderStyle_gridAutoRows(const void* p)
{
    return &static_cast<const WebCore::RenderStyle*>(p)->gridAutoRows();
}

extern "C" WEBCORE_EXPORT uint64_t GridTrackSizeVector_size(const void* p)
{
    return static_cast<const Vector<WebCore::GridTrackSize>*>(p)->size();
}

static GridLengthRaw convertGridLength(const WebCore::GridLength& length)
{
    if (length.isFlex())
        return { true, length.flex(), nullptr };
    return { false, 0, &length.length() };
}

// The lengths point into the style; callers copy them.
extern "C" WEBCORE_EXPORT GridTrackSizeRaw GridTrackSizeVector_at(const void* p, uint64_t index)
{
    auto& trackSize = static_cast<const Vector<WebCore::GridTrackSize>*>(p)->at(index);
    GridTrackSizeRaw raw { static_cast<uint8_t>(trackSize.type()), convertGridLength(trackSize.minTrackBreadth()), convertGridLength(trackSize.maxTrackBreadth()), { } };
    if (trackSize.isFitContent())
        raw.fitContentTrackBreadth = convertGridLength(trackSize.fitContentTrackBreadth());
    return raw;
}

static GridPositionRaw convertGridPosition(const WebCore::GridPosition& position)
{
    int integerPosition = 0;
    if (position.type() == WebCore::GridPositionType::ExplicitPosition)
        integerPosition = position.integerPosition();
    else if (position.isSpan())
        integerPosition = position.spanPosition();
    return { static_cast<uint8_t>(position.type()), integerPosition };
}

extern "C" WEBCORE_EXPORT GridPositionRaw RenderStyle_gridItemColumnStart(const void* p)
{
    return convertGridPosition(static_cast<const WebCore::RenderStyle*>(p)->gridItemColumnStart());
}

extern "C" WEBCORE_EXPORT GridPositionRaw RenderStyle_gridItemColumnEnd(const void* p)
{
    return convertGridPosition(static_cast<const WebCore::RenderStyle*>(p)->gridItemColumnEnd());
}

extern "C" WEBCORE_EXPORT GridPositionRaw RenderStyle_gridItemRowStart(const void* p)
{
    return convertGridPosition(static_cast<const WebCore::RenderStyle*>(p)->gridItemRowStart());
}

extern "C" WEBCORE_EXPORT GridPositionRaw RenderStyle_gridItemRowEnd(const void* p)
{
    return convertGridPosition(static_cast<const WebCore::RenderStyle*>(p)->gridItemRowEnd());
}

#if ENABLE(TEXT_AUTOSIZING)
#include <wtf/text/StringHash.h>
#endif

#define SET_VAR(group, variable, value) do { \
        if (!compareEqual(group->variable, value)) \
            group.access().variable = value; \
    } while (0)

#define SET_NESTED_VAR(group, parentVariable, variable, value) do { \
        if (!compareEqual(group->parentVariable->variable, value)) \
            group.access().parentVariable.access().variable = value; \
    } while (0)

namespace WebCore {

struct SameSizeAsBorderValue {
    StyleColor m_color;
    float m_width;
    int m_restBits;
};

static_assert(sizeof(BorderValue) == sizeof(SameSizeAsBorderValue), "BorderValue should not grow");

struct SameSizeAsRenderStyle : CanMakeCheckedPtr<SameSizeAsRenderStyle> {
    void* nonInheritedDataRefs[1];
    struct NonInheritedFlags {
        unsigned m_bitfields[2];
    } m_nonInheritedFlags;
    void* inheritedDataRefs[2];
    struct InheritedFlags {
        unsigned m_bitfields[2];
    } m_inheritedFlags;
    void* pseudos;
    void* dataRefSvgStyle;

#if ASSERT_ENABLED || ENABLE(SECURITY_ASSERTIONS)
    bool deletionCheck;
#endif
};

static_assert(sizeof(RenderStyle) == sizeof(SameSizeAsRenderStyle), "RenderStyle should stay small");

static_assert(PublicPseudoIDBits == enumToUnderlyingType(PseudoId::FirstInternalPseudoId) - enumToUnderlyingType(PseudoId::FirstPublicPseudoId));

static_assert(!(static_cast<unsigned>(maxTextDecorationLineValue) >> TextDecorationLineBits));

static_assert(!(static_cast<unsigned>(maxTextTransformValue) >> TextTransformBits));

static_assert(!((enumToUnderlyingType(PseudoId::AfterLastInternalPseudoId) - 1) >> PseudoElementTypeBits));

DEFINE_ALLOCATOR_WITH_HEAP_IDENTIFIER(PseudoStyleCache);
DEFINE_ALLOCATOR_WITH_HEAP_IDENTIFIER(RenderStyle);

RenderStyle& RenderStyle::defaultStyle()
{
    static NeverDestroyed<RenderStyle> style { CreateDefaultStyle };
    return style;
}

RenderStyle RenderStyle::create()
{
    return clone(defaultStyle());
}

std::unique_ptr<RenderStyle> RenderStyle::createPtr()
{
    return clonePtr(defaultStyle());
}

std::unique_ptr<RenderStyle> RenderStyle::createPtrWithRegisteredInitialValues(const Style::CustomPropertyRegistry& registry)
{
    return clonePtr(registry.initialValuePrototypeStyle());
}

RenderStyle RenderStyle::clone(const RenderStyle& style)
{
    return RenderStyle(style, Clone);
}

RenderStyle RenderStyle::cloneIncludingPseudoElements(const RenderStyle& style)
{
    auto newStyle = RenderStyle(style, Clone);
    newStyle.copyPseudoElementsFrom(style);
    return newStyle;
}

std::unique_ptr<RenderStyle> RenderStyle::clonePtr(const RenderStyle& style)
{
    return makeUnique<RenderStyle>(style, Clone);
}

RenderStyle RenderStyle::createAnonymousStyleWithDisplay(const RenderStyle& parentStyle, DisplayType display)
{
    auto newStyle = create();
    newStyle.inheritFrom(parentStyle);
    newStyle.inheritUnicodeBidiFrom(&parentStyle);
    newStyle.setDisplay(display);
    return newStyle;
}

RenderStyle RenderStyle::createStyleInheritingFromPseudoStyle(const RenderStyle& pseudoStyle)
{
    ASSERT(pseudoStyle.pseudoElementType() == PseudoId::Before || pseudoStyle.pseudoElementType() == PseudoId::After);

    auto style = create();
    style.inheritFrom(pseudoStyle);
    return style;
}

RenderStyle::RenderStyle(RenderStyle&&) = default;
RenderStyle& RenderStyle::operator=(RenderStyle&&) = default;

RenderStyle::RenderStyle(CreateDefaultStyleTag)
    : m_nonInheritedData(StyleNonInheritedData::create())
    , m_rareInheritedData(StyleRareInheritedData::create())
    , m_inheritedData(StyleInheritedData::create())
    , m_svgStyle(SVGRenderStyle::create())
{
    m_inheritedFlags.emptyCells = static_cast<unsigned>(initialEmptyCells());
    m_inheritedFlags.captionSide = static_cast<unsigned>(initialCaptionSide());
    m_inheritedFlags.listStylePosition = static_cast<unsigned>(initialListStylePosition());
    m_inheritedFlags.visibility = static_cast<unsigned>(initialVisibility());
    m_inheritedFlags.textAlign = static_cast<unsigned>(initialTextAlign());
    m_inheritedFlags.textTransform = initialTextTransform().toRaw();
    m_inheritedFlags.textDecorationLines = initialTextDecorationLine().toRaw();
    m_inheritedFlags.cursor = static_cast<unsigned>(initialCursor());
#if ENABLE(CURSOR_VISIBILITY)
    m_inheritedFlags.cursorVisibility = static_cast<unsigned>(initialCursorVisibility());
#endif
    m_inheritedFlags.direction = static_cast<unsigned>(initialDirection());
    m_inheritedFlags.whiteSpaceCollapse = static_cast<unsigned>(initialWhiteSpaceCollapse());
    m_inheritedFlags.textWrapMode = static_cast<unsigned>(initialTextWrapMode());
    m_inheritedFlags.textWrapStyle = static_cast<unsigned>(initialTextWrapStyle());
    m_inheritedFlags.borderCollapse = static_cast<unsigned>(initialBorderCollapse());
    m_inheritedFlags.rtlOrdering = static_cast<unsigned>(initialRTLOrdering());
    m_inheritedFlags.boxDirection = static_cast<unsigned>(initialBoxDirection());
    m_inheritedFlags.printColorAdjust = static_cast<unsigned>(initialPrintColorAdjust());
    m_inheritedFlags.pointerEvents = static_cast<unsigned>(initialPointerEvents());
    m_inheritedFlags.insideLink = static_cast<unsigned>(InsideLink::NotInside);
    m_inheritedFlags.insideDefaultButton = false;
    m_inheritedFlags.writingMode = static_cast<unsigned>(initialWritingMode());
#if ENABLE(TEXT_AUTOSIZING)
    m_inheritedFlags.autosizeStatus = 0;
#endif

    m_nonInheritedFlags.effectiveDisplay = static_cast<unsigned>(initialDisplay());
    m_nonInheritedFlags.originalDisplay = static_cast<unsigned>(initialDisplay());
    m_nonInheritedFlags.overflowX = static_cast<unsigned>(initialOverflowX());
    m_nonInheritedFlags.overflowY = static_cast<unsigned>(initialOverflowY());
    m_nonInheritedFlags.clear = static_cast<unsigned>(initialClear());
    m_nonInheritedFlags.position = static_cast<unsigned>(initialPosition());
    m_nonInheritedFlags.unicodeBidi = static_cast<unsigned>(initialUnicodeBidi());
    m_nonInheritedFlags.floating = static_cast<unsigned>(initialFloating());
    m_nonInheritedFlags.textDecorationLine = initialTextDecorationLine().toRaw();
    m_nonInheritedFlags.usesViewportUnits = false;
    m_nonInheritedFlags.usesContainerUnits = false;
    m_nonInheritedFlags.hasExplicitlyInheritedProperties = false;
    m_nonInheritedFlags.disallowsFastPathInheritance = false;
    m_nonInheritedFlags.hasContentNone = false;
    m_nonInheritedFlags.isUnique = false;
    m_nonInheritedFlags.emptyState = false;
    m_nonInheritedFlags.firstChildState = false;
    m_nonInheritedFlags.lastChildState = false;
    m_nonInheritedFlags.isLink = false;
    m_nonInheritedFlags.pseudoElementType = static_cast<unsigned>(PseudoId::None);
    m_nonInheritedFlags.pseudoBits = static_cast<unsigned>(PseudoId::None);

    static_assert((sizeof(InheritedFlags) <= 8), "InheritedFlags does not grow");
    static_assert((sizeof(NonInheritedFlags) <= 8), "NonInheritedFlags does not grow");
}

inline RenderStyle::RenderStyle(const RenderStyle& other, CloneTag)
    : m_nonInheritedData(other.m_nonInheritedData)
    , m_nonInheritedFlags(other.m_nonInheritedFlags)
    , m_rareInheritedData(other.m_rareInheritedData)
    , m_inheritedData(other.m_inheritedData)
    , m_inheritedFlags(other.m_inheritedFlags)
    , m_svgStyle(other.m_svgStyle)
{
}

inline RenderStyle::RenderStyle(RenderStyle& a, RenderStyle&& b)
    : m_nonInheritedData(a.m_nonInheritedData.replace(WTFMove(b.m_nonInheritedData)))
    , m_nonInheritedFlags(std::exchange(a.m_nonInheritedFlags, b.m_nonInheritedFlags))
    , m_rareInheritedData(a.m_rareInheritedData.replace(WTFMove(b.m_rareInheritedData)))
    , m_inheritedData(a.m_inheritedData.replace(WTFMove(b.m_inheritedData)))
    , m_inheritedFlags(std::exchange(a.m_inheritedFlags, b.m_inheritedFlags))
    , m_cachedPseudoStyles(std::exchange(a.m_cachedPseudoStyles, WTFMove(b.m_cachedPseudoStyles)))
    , m_svgStyle(a.m_svgStyle.replace(WTFMove(b.m_svgStyle)))
{
}

RenderStyle::~RenderStyle()
{
#if ASSERT_ENABLED || ENABLE(SECURITY_ASSERTIONS)
    ASSERT_WITH_SECURITY_IMPLICATION(!m_deletionHasBegun);
    m_deletionHasBegun = true;
#endif
}

RenderStyle RenderStyle::replace(RenderStyle&& newStyle)
{
    return RenderStyle { *this, WTFMove(newStyle) };
}

static StyleSelfAlignmentData resolvedSelfAlignment(const StyleSelfAlignmentData& value, ItemPosition normalValueBehavior)
{
    if (value.position() == ItemPosition::Legacy || value.position() == ItemPosition::Normal || value.position() == ItemPosition::Auto)
        return { normalValueBehavior, OverflowAlignment::Default };
    return value;
}

StyleSelfAlignmentData RenderStyle::resolvedAlignItems(ItemPosition normalValueBehaviour) const
{
    return resolvedSelfAlignment(alignItems(), normalValueBehaviour);
}

StyleSelfAlignmentData RenderStyle::resolvedAlignSelf(const RenderStyle* parentStyle, ItemPosition normalValueBehaviour) const
{
    // The auto keyword computes to the parent's align-items computed value.
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    if (!parentStyle || alignSelf().position() != ItemPosition::Auto)
        return resolvedSelfAlignment(alignSelf(), normalValueBehaviour);
    return parentStyle->resolvedAlignItems(normalValueBehaviour);
}

StyleSelfAlignmentData RenderStyle::resolvedJustifyItems(ItemPosition normalValueBehaviour) const
{
    return resolvedSelfAlignment(justifyItems(), normalValueBehaviour);
}

StyleSelfAlignmentData RenderStyle::resolvedJustifySelf(const RenderStyle* parentStyle, ItemPosition normalValueBehaviour) const
{
    // The auto keyword computes to the parent's justify-items computed value.
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    if (!parentStyle || justifySelf().position() != ItemPosition::Auto)
        return resolvedSelfAlignment(justifySelf(), normalValueBehaviour);
    return parentStyle->resolvedJustifyItems(normalValueBehaviour);
}

static inline StyleContentAlignmentData resolvedContentAlignment(const StyleContentAlignmentData& value, const StyleContentAlignmentData& normalValueBehavior)
{
    return (value.position() == ContentPosition::Normal && value.distribution() == ContentDistribution::Default) ? normalValueBehavior : value;
}

StyleContentAlignmentData RenderStyle::resolvedAlignContent(const StyleContentAlignmentData& normalValueBehavior) const
{
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    return resolvedContentAlignment(alignContent(), normalValueBehavior);
}

StyleContentAlignmentData RenderStyle::resolvedJustifyContent(const StyleContentAlignmentData& normalValueBehavior) const
{
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    return resolvedContentAlignment(justifyContent(), normalValueBehavior);
}

static inline ContentPosition resolvedContentAlignmentPosition(const StyleContentAlignmentData& value, const StyleContentAlignmentData& normalValueBehavior)
{
    return (value.position() == ContentPosition::Normal && value.distribution() == ContentDistribution::Default) ? normalValueBehavior.position() : value.position();
}

static inline ContentDistribution resolvedContentAlignmentDistribution(const StyleContentAlignmentData& value, const StyleContentAlignmentData& normalValueBehavior)
{
    return (value.position() == ContentPosition::Normal && value.distribution() == ContentDistribution::Default) ? normalValueBehavior.distribution() : value.distribution();
}

ContentPosition RenderStyle::resolvedJustifyContentPosition(const StyleContentAlignmentData& normalValueBehavior) const
{
    return resolvedContentAlignmentPosition(justifyContent(), normalValueBehavior);
}

ContentDistribution RenderStyle::resolvedJustifyContentDistribution(const StyleContentAlignmentData& normalValueBehavior) const
{
    return resolvedContentAlignmentDistribution(justifyContent(), normalValueBehavior);
}

ContentPosition RenderStyle::resolvedAlignContentPosition(const StyleContentAlignmentData& normalValueBehavior) const
{
    return resolvedContentAlignmentPosition(alignContent(), normalValueBehavior);
}

ContentDistribution RenderStyle::resolvedAlignContentDistribution(const StyleContentAlignmentData& normalValueBehavior) const
{
    return resolvedContentAlignmentDistribution(alignContent(), normalValueBehavior);
}

void RenderStyle::inheritFrom(const RenderStyle& inheritParent)
{
    m_rareInheritedData = inheritParent.m_rareInheritedData;
    m_inheritedData = inheritParent.m_inheritedData;
    m_inheritedFlags = inheritParent.m_inheritedFlags;

    if (m_svgStyle != inheritParent.m_svgStyle)
        m_svgStyle.access().inheritFrom(inheritParent.m_svgStyle.get());
}

void RenderStyle::inheritIgnoringCustomPropertiesFrom(const RenderStyle& inheritParent)
{
    auto oldCustomProperties = m_rareInheritedData->customProperties;
    inheritFrom(inheritParent);
    if (oldCustomProperties != m_rareInheritedData->customProperties)
        m_rareInheritedData.access().customProperties = oldCustomProperties;
}

void RenderStyle::fastPathInheritFrom(const RenderStyle& inheritParent)
{
    ASSERT(!disallowsFastPathInheritance());

    // FIXME: Use this mechanism for other properties too, like variables.
    m_inheritedFlags.visibility = inheritParent.m_inheritedFlags.visibility;

    if (m_inheritedData.ptr() != inheritParent.m_inheritedData.ptr()) {
        if (m_inheritedData->nonFastPathInheritedEqual(*inheritParent.m_inheritedData)) {
            m_inheritedData = inheritParent.m_inheritedData;
            return;
        }
        m_inheritedData.access().fastPathInheritFrom(*inheritParent.m_inheritedData);
    }
}

inline void RenderStyle::NonInheritedFlags::copyNonInheritedFrom(const NonInheritedFlags& other)
{
    // Only some flags are copied because NonInheritedFlags contains things that are not actually style data.
    effectiveDisplay = other.effectiveDisplay;
    originalDisplay = other.originalDisplay;
    overflowX = other.overflowX;
    overflowY = other.overflowY;
    clear = other.clear;
    position = other.position;
    unicodeBidi = other.unicodeBidi;
    floating = other.floating;
    textDecorationLine = other.textDecorationLine;
    usesViewportUnits = other.usesViewportUnits;
    usesContainerUnits = other.usesContainerUnits;
    hasExplicitlyInheritedProperties = other.hasExplicitlyInheritedProperties;
    disallowsFastPathInheritance = other.disallowsFastPathInheritance;
    hasContentNone = other.hasContentNone;
    isUnique = other.isUnique;
}

void RenderStyle::copyNonInheritedFrom(const RenderStyle& other)
{
    m_nonInheritedData = other.m_nonInheritedData;
    m_nonInheritedFlags.copyNonInheritedFrom(other.m_nonInheritedFlags);

    if (m_svgStyle != other.m_svgStyle)
        m_svgStyle.access().copyNonInheritedFrom(other.m_svgStyle.get());

    ASSERT(zoom() == initialZoom());
}

void RenderStyle::copyContentFrom(const RenderStyle& other)
{
    if (!other.m_nonInheritedData->miscData->content)
        return;
    m_nonInheritedData.access().miscData.access().content = other.m_nonInheritedData->miscData->content->clone();
}

void RenderStyle::copyPseudoElementsFrom(const RenderStyle& other)
{
    if (!other.m_cachedPseudoStyles)
        return;

    for (auto& pseudoElementStyle : other.m_cachedPseudoStyles->styles)
        addCachedPseudoStyle(makeUnique<RenderStyle>(cloneIncludingPseudoElements(*pseudoElementStyle)));
}

void RenderStyle::copyPseudoElementBitsFrom(const RenderStyle& other)
{
    m_nonInheritedFlags.pseudoBits = other.m_nonInheritedFlags.pseudoBits;
}

bool RenderStyle::operator==(const RenderStyle& other) const
{
    // compare everything except the pseudoStyle pointer
    return m_inheritedFlags == other.m_inheritedFlags
        && m_nonInheritedFlags == other.m_nonInheritedFlags
        && m_nonInheritedData == other.m_nonInheritedData
        && m_rareInheritedData == other.m_rareInheritedData
        && m_inheritedData == other.m_inheritedData
        && m_svgStyle == other.m_svgStyle;
}

bool RenderStyle::hasUniquePseudoStyle() const
{
    if (!m_cachedPseudoStyles || pseudoElementType() != PseudoId::None)
        return false;

    for (auto& pseudoStyle : m_cachedPseudoStyles->styles) {
        if (pseudoStyle->unique())
            return true;
    }

    return false;
}

RenderStyle* RenderStyle::getCachedPseudoStyle(const Style::PseudoElementIdentifier& pseudoElementIdentifier) const
{
    if (!m_cachedPseudoStyles)
        return nullptr;

    for (auto& pseudoStyle : m_cachedPseudoStyles->styles) {
        if (pseudoStyle->pseudoElementType() == pseudoElementIdentifier.pseudoId && pseudoStyle->pseudoElementNameArgument() == pseudoElementIdentifier.nameArgument)
            return pseudoStyle.get();
    }

    return nullptr;
}

RenderStyle* RenderStyle::addCachedPseudoStyle(std::unique_ptr<RenderStyle> pseudo)
{
    if (!pseudo)
        return nullptr;

    ASSERT(pseudo->pseudoElementType() > PseudoId::None);

    RenderStyle* result = pseudo.get();

    if (!m_cachedPseudoStyles)
        m_cachedPseudoStyles = makeUnique<PseudoStyleCache>();

    m_cachedPseudoStyles->styles.append(WTFMove(pseudo));

    return result;
}

bool RenderStyle::inheritedEqual(const RenderStyle& other) const
{
    return m_inheritedFlags == other.m_inheritedFlags
        && m_inheritedData == other.m_inheritedData
        && (m_svgStyle.ptr() == other.m_svgStyle.ptr() || m_svgStyle->inheritedEqual(other.m_svgStyle))
        && m_rareInheritedData == other.m_rareInheritedData;
}


bool RenderStyle::fastPathInheritedEqual(const RenderStyle& other) const
{
    if (m_inheritedFlags.visibility != other.m_inheritedFlags.visibility)
        return false;
    if (m_inheritedData.ptr() == other.m_inheritedData.ptr())
        return true;
    return m_inheritedData->fastPathInheritedEqual(*other.m_inheritedData);
}

bool RenderStyle::nonFastPathInheritedEqual(const RenderStyle& other) const
{
    auto withoutFastPathFlags = [](auto flags) {
        flags.visibility = 0;
        return flags;
    };
    if (withoutFastPathFlags(m_inheritedFlags) != withoutFastPathFlags(other.m_inheritedFlags))
        return false;
    if (m_inheritedData.ptr() != other.m_inheritedData.ptr() && !m_inheritedData->nonFastPathInheritedEqual(*other.m_inheritedData))
        return false;
    if (m_rareInheritedData != other.m_rareInheritedData)
        return false;
    if (m_svgStyle.ptr() != other.m_svgStyle.ptr() && !m_svgStyle->inheritedEqual(other.m_svgStyle))
        return false;
    return true;
}

bool RenderStyle::descendantAffectingNonInheritedPropertiesEqual(const RenderStyle& other) const
{
    if (m_nonInheritedData.ptr() == other.m_nonInheritedData.ptr()
        || m_nonInheritedData->miscData.ptr() == other.m_nonInheritedData->miscData.ptr())
        return true;

    return m_nonInheritedData->miscData->alignItems == other.m_nonInheritedData->miscData->alignItems
        && m_nonInheritedData->miscData->justifyItems == other.m_nonInheritedData->miscData->justifyItems;
}

bool RenderStyle::borderAndBackgroundEqual(const RenderStyle& other) const
{
    return border() == other.border()
        && backgroundLayers() == other.backgroundLayers()
        && backgroundColor() == other.backgroundColor();
}

#if ENABLE(TEXT_AUTOSIZING)

static inline unsigned computeFontHash(const FontCascade& font)
{
    // FIXME: Would be better to hash the family name rather than hashing a hash of the family name. Also, should this use FontCascadeDescription::familyNameHash?
    return computeHash(ASCIICaseInsensitiveHash::hash(font.fontDescription().firstFamily()), font.fontDescription().specifiedSize());
}

unsigned RenderStyle::hashForTextAutosizing() const
{
    // FIXME: Not a very smart hash. Could be improved upon. See <https://bugs.webkit.org/show_bug.cgi?id=121131>.
    unsigned hash = m_nonInheritedData->miscData->usedAppearance;
    hash ^= m_nonInheritedData->rareData->lineClamp.value();
    hash ^= m_rareInheritedData->overflowWrap;
    hash ^= m_rareInheritedData->nbspMode;
    hash ^= m_rareInheritedData->lineBreak;
    hash ^= WTF::FloatHash<float>::hash(m_inheritedData->specifiedLineHeight.value());
    hash ^= computeFontHash(m_inheritedData->fontCascade);
    hash ^= WTF::FloatHash<float>::hash(m_inheritedData->horizontalBorderSpacing);
    hash ^= WTF::FloatHash<float>::hash(m_inheritedData->verticalBorderSpacing);
    hash ^= m_inheritedFlags.boxDirection;
    hash ^= m_inheritedFlags.rtlOrdering;
    hash ^= m_nonInheritedFlags.position;
    hash ^= m_nonInheritedFlags.floating;
    hash ^= m_nonInheritedData->miscData->textOverflow;
    hash ^= m_rareInheritedData->textSecurity;
    return hash;
}

bool RenderStyle::equalForTextAutosizing(const RenderStyle& other) const
{
    return m_nonInheritedData->miscData->usedAppearance == other.m_nonInheritedData->miscData->usedAppearance
        && m_nonInheritedData->rareData->lineClamp == other.m_nonInheritedData->rareData->lineClamp
        && m_rareInheritedData->textSizeAdjust == other.m_rareInheritedData->textSizeAdjust
        && m_rareInheritedData->overflowWrap == other.m_rareInheritedData->overflowWrap
        && m_rareInheritedData->nbspMode == other.m_rareInheritedData->nbspMode
        && m_rareInheritedData->lineBreak == other.m_rareInheritedData->lineBreak
        && m_rareInheritedData->textSecurity == other.m_rareInheritedData->textSecurity
        && m_inheritedData->specifiedLineHeight == other.m_inheritedData->specifiedLineHeight
        && m_inheritedData->fontCascade.equalForTextAutoSizing(other.m_inheritedData->fontCascade)
        && m_inheritedData->horizontalBorderSpacing == other.m_inheritedData->horizontalBorderSpacing
        && m_inheritedData->verticalBorderSpacing == other.m_inheritedData->verticalBorderSpacing
        && m_inheritedFlags.boxDirection == other.m_inheritedFlags.boxDirection
        && m_inheritedFlags.rtlOrdering == other.m_inheritedFlags.rtlOrdering
        && m_nonInheritedFlags.position == other.m_nonInheritedFlags.position
        && m_nonInheritedFlags.floating == other.m_nonInheritedFlags.floating
        && m_nonInheritedData->miscData->textOverflow == other.m_nonInheritedData->miscData->textOverflow;
}

bool RenderStyle::isIdempotentTextAutosizingCandidate() const
{
    return isIdempotentTextAutosizingCandidate(OptionSet<AutosizeStatus::Fields>::fromRaw(m_inheritedFlags.autosizeStatus));
}

bool RenderStyle::isIdempotentTextAutosizingCandidate(AutosizeStatus status) const
{
    // Refer to <rdar://problem/51826266> for more information regarding how this function was generated.
    auto fields = status.fields();

    if (fields.contains(AutosizeStatus::Fields::AvoidSubtree))
        return false;

    constexpr float smallMinimumDifferenceThresholdBetweenLineHeightAndSpecifiedFontSizeForBoostingText = 5;
    constexpr float largeMinimumDifferenceThresholdBetweenLineHeightAndSpecifiedFontSizeForBoostingText = 25;

    if (fields.contains(AutosizeStatus::Fields::FixedHeight)) {
        if (fields.contains(AutosizeStatus::Fields::FixedWidth)) {
            if (whiteSpace() == WhiteSpace::NoWrap) {
                if (width().isFixed())
                    return false;
                if (height().isFixed() && specifiedLineHeight().isFixed()) {
                    float specifiedSize = specifiedFontSize();
                    if (height().value() == specifiedSize && specifiedLineHeight().value() == specifiedSize)
                        return false;
                }
                return true;
            }
            if (fields.contains(AutosizeStatus::Fields::Floating)) {
                if (specifiedLineHeight().isFixed() && height().isFixed()) {
                    float specifiedSize = specifiedFontSize();
                    if (specifiedLineHeight().value() - specifiedSize > smallMinimumDifferenceThresholdBetweenLineHeightAndSpecifiedFontSizeForBoostingText
                        && height().value() - specifiedSize > smallMinimumDifferenceThresholdBetweenLineHeightAndSpecifiedFontSizeForBoostingText) {
                        return true;
                    }
                }
                return false;
            }
            if (fields.contains(AutosizeStatus::Fields::OverflowXHidden))
                return false;
            return true;
        }
        if (fields.contains(AutosizeStatus::Fields::OverflowXHidden)) {
            if (fields.contains(AutosizeStatus::Fields::Floating))
                return false;
            return true;
        }
        return true;
    }

    if (width().isFixed()) {
        if (breakWords())
            return true;
        return false;
    }

    if (textSizeAdjust().isPercentage() && textSizeAdjust().percentage() == 100) {
        if (fields.contains(AutosizeStatus::Fields::Floating))
            return true;
        if (fields.contains(AutosizeStatus::Fields::FixedWidth))
            return true;
        if (specifiedLineHeight().isFixed() && specifiedLineHeight().value() - specifiedFontSize() > largeMinimumDifferenceThresholdBetweenLineHeightAndSpecifiedFontSizeForBoostingText)
            return true;
        return false;
    }

    if (hasBackgroundImage() && backgroundRepeat() == FillRepeatXY { FillRepeat::NoRepeat, FillRepeat::NoRepeat })
        return false;

    return true;
}

AutosizeStatus RenderStyle::autosizeStatus() const
{
    return OptionSet<AutosizeStatus::Fields>::fromRaw(m_inheritedFlags.autosizeStatus);
}

void RenderStyle::setAutosizeStatus(AutosizeStatus autosizeStatus)
{
    m_inheritedFlags.autosizeStatus = autosizeStatus.fields().toRaw();
}

#endif // ENABLE(TEXT_AUTOSIZING)

static bool positionChangeIsMovementOnly(const LengthBox& a, const LengthBox& b, const Length& width)
{
    // If any unit types are different, then we can't guarantee
    // that this was just a movement.
    if (a.left().type() != b.left().type()
        || a.right().type() != b.right().type()
        || a.top().type() != b.top().type()
        || a.bottom().type() != b.bottom().type())
        return false;

    // Only one unit can be non-auto in the horizontal direction and
    // in the vertical direction.  Otherwise the adjustment of values
    // is changing the size of the box.
    if (!a.left().isIntrinsicOrAuto() && !a.right().isIntrinsicOrAuto())
        return false;
    if (!a.top().isIntrinsicOrAuto() && !a.bottom().isIntrinsicOrAuto())
        return false;
    // If our width is auto and left or right is specified then this 
    // is not just a movement - we need to resize to our container.
    if ((!a.left().isIntrinsicOrAuto() || !a.right().isIntrinsicOrAuto()) && width.isIntrinsicOrAuto())
        return false;

    // One of the units is fixed or percent in both directions and stayed
    // that way in the new style.  Therefore all we are doing is moving.
    return true;
}

inline bool RenderStyle::changeAffectsVisualOverflow(const RenderStyle& other) const
{
    if (m_nonInheritedData->miscData.ptr() != other.m_nonInheritedData->miscData.ptr()
        && !arePointingToEqualData(m_nonInheritedData->miscData->boxShadow, other.m_nonInheritedData->miscData->boxShadow))
        return true;

    if (m_rareInheritedData.ptr() != other.m_rareInheritedData.ptr()
        && !arePointingToEqualData(m_rareInheritedData->textShadow, other.m_rareInheritedData->textShadow))
        return true;

    if (m_inheritedFlags.textDecorationLines != other.m_inheritedFlags.textDecorationLines
        || m_nonInheritedData->rareData->textDecorationStyle != other.m_nonInheritedData->rareData->textDecorationStyle
        || m_nonInheritedData->rareData->textDecorationThickness != other.m_nonInheritedData->rareData->textDecorationThickness
        || m_rareInheritedData->textUnderlineOffset != other.m_rareInheritedData->textUnderlineOffset
        || m_rareInheritedData->textUnderlinePosition != other.m_rareInheritedData->textUnderlinePosition) {
        // Underlines are always drawn outside of their textbox bounds when text-underline-position: under;
        // is specified. We can take an early out here.
        if (isAlignedForUnder(*this) || isAlignedForUnder(other))
            return true;
        return visualOverflowForDecorations(*this) != visualOverflowForDecorations(other);
    }

    auto hasOutlineInVisualOverflow = this->hasOutlineInVisualOverflow();
    auto otherHasOutlineInVisualOverflow = other.hasOutlineInVisualOverflow();
    if (hasOutlineInVisualOverflow != otherHasOutlineInVisualOverflow
        || (hasOutlineInVisualOverflow && otherHasOutlineInVisualOverflow && outlineSize() != other.outlineSize()))
        return true;

    return false;
}

static bool miscDataChangeRequiresLayout(const StyleMiscNonInheritedData& first, const StyleMiscNonInheritedData& second, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties)
{
    ASSERT(&first != &second);

    if (first.usedAppearance != second.usedAppearance
        || first.textOverflow != second.textOverflow)
        return true;

    if (first.deprecatedFlexibleBox != second.deprecatedFlexibleBox)
        return true;

    if (first.flexibleBox != second.flexibleBox)
        return true;

    if (first.order != second.order
        || first.alignContent != second.alignContent
        || first.alignItems != second.alignItems
        || first.alignSelf != second.alignSelf
        || first.justifyContent != second.justifyContent
        || first.justifyItems != second.justifyItems
        || first.justifySelf != second.justifySelf)
        return true;

    if (first.multiCol != second.multiCol)
        return true;

    if (first.transform.ptr() != second.transform.ptr()) {
        if (first.transform->hasTransform() != second.transform->hasTransform())
            return true;
        if (*first.transform != *second.transform) {
            changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::Transform);
            // Don't return; keep looking for another change
        }
    }

    if (first.hasOpacity() != second.hasOpacity()) {
        // FIXME: We would like to use SimplifiedLayout here, but we can't quite do that yet.
        // We need to make sure SimplifiedLayout can operate correctly on RenderInlines (we will need
        // to add a selfNeedsSimplifiedLayout bit in order to not get confused and taint every line).
        // In addition we need to solve the floating object issue when layers come and go. Right now
        // a full layout is necessary to keep floating object lists sane.
        return true;
    }

    if (first.hasFilters() != second.hasFilters())
        return true;

    if (first.aspectRatioType != second.aspectRatioType
        || first.aspectRatioWidth != second.aspectRatioWidth
        || first.aspectRatioHeight != second.aspectRatioHeight) {
        return true;
    }

    return false;
}

static bool rareDataChangeRequiresLayout(const StyleRareNonInheritedData& first, const StyleRareNonInheritedData& second, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties)
{
    ASSERT(&first != &second);

    if (first.lineClamp != second.lineClamp
        || first.initialLetter != second.initialLetter)
        return true;

    if (first.shapeMargin != second.shapeMargin)
        return true;

    if (first.columnGap != second.columnGap || first.rowGap != second.rowGap)
        return true;

    if (!arePointingToEqualData(first.boxReflect, second.boxReflect))
        return true;

    // If the counter directives change, trigger a relayout to re-calculate counter values and rebuild the counter node tree.
    if (first.counterDirectives.map != second.counterDirectives.map)
        return true;

    if (!arePointingToEqualData(first.scale, second.scale)
        || !arePointingToEqualData(first.rotate, second.rotate)
        || !arePointingToEqualData(first.translate, second.translate))
        changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::Transform);

    if (!arePointingToEqualData(first.offsetPath, second.offsetPath)
        || first.offsetPosition != second.offsetPosition
        || first.offsetDistance != second.offsetDistance
        || first.offsetAnchor != second.offsetAnchor
        || first.offsetRotate != second.offsetRotate)
        changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::Transform);

    if (first.grid != second.grid
        || first.gridItem != second.gridItem)
        return true;

    if (!arePointingToEqualData(first.willChange, second.willChange)) {
        changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::WillChange);
        // Don't return; keep looking for another change
    }

    if (first.breakBefore != second.breakBefore
        || first.breakAfter != second.breakAfter
        || first.breakInside != second.breakInside)
        return true;

    if (first.isolation != second.isolation) {
        // Ideally this would trigger a cheaper layout that just updates layer z-order trees (webkit.org/b/190088).
        return true;
    }

    if (first.hasBackdropFilters() != second.hasBackdropFilters())
        return true;

    if (first.inputSecurity != second.inputSecurity)
        return true;

    if (first.usedContain().contains(Containment::Size) != second.usedContain().contains(Containment::Size)
        || first.usedContain().contains(Containment::InlineSize) != second.usedContain().contains(Containment::InlineSize))
        return true;

    // content-visibiliy:hidden turns on contain:size which requires relayout.
    if ((static_cast<ContentVisibility>(first.contentVisibility) == ContentVisibility::Hidden) != (static_cast<ContentVisibility>(second.contentVisibility) == ContentVisibility::Hidden))
        return true;

    if (first.scrollPadding != second.scrollPadding)
        return true;

    if (first.scrollSnapType != second.scrollSnapType)
        return true;

    if (first.containIntrinsicWidth != second.containIntrinsicWidth || first.containIntrinsicHeight != second.containIntrinsicHeight)
        return true;

    if (first.marginTrim != second.marginTrim)
        return true;

    if (first.scrollbarGutter != second.scrollbarGutter)
        return true;

    if (first.scrollbarWidth != second.scrollbarWidth)
        return true;

    if (first.textBoxTrim != second.textBoxTrim)
        return true;

    if (first.textBoxEdge != second.textBoxEdge)
        return true;

    if (first.maxLines != second.maxLines)
        return true;

    if (first.overflowContinue != second.overflowContinue)
        return true;

    return false;
}

static bool rareInheritedDataChangeRequiresLayout(const StyleRareInheritedData& first, const StyleRareInheritedData& second)
{
    ASSERT(&first != &second);

    if (first.indent != second.indent
        || first.textAlignLast != second.textAlignLast
        || first.textJustify != second.textJustify
        || first.textIndentLine != second.textIndentLine
        || first.lineFitEdge != second.lineFitEdge
        || first.usedZoom != second.usedZoom
        || first.textZoom != second.textZoom
#if ENABLE(TEXT_AUTOSIZING)
        || first.textSizeAdjust != second.textSizeAdjust
#endif
        || first.wordBreak != second.wordBreak
        || first.overflowWrap != second.overflowWrap
        || first.nbspMode != second.nbspMode
        || first.lineBreak != second.lineBreak
        || first.textSecurity != second.textSecurity
        || first.hyphens != second.hyphens
        || first.hyphenationLimitBefore != second.hyphenationLimitBefore
        || first.hyphenationLimitAfter != second.hyphenationLimitAfter
        || first.hyphenationString != second.hyphenationString
        || first.rubyPosition != second.rubyPosition
        || first.rubyAlign != second.rubyAlign
        || first.textCombine != second.textCombine
        || first.textEmphasisMark != second.textEmphasisMark
        || first.textEmphasisPosition != second.textEmphasisPosition
        || first.textEmphasisCustomMark != second.textEmphasisCustomMark
        || first.textOrientation != second.textOrientation
        || first.tabSize != second.tabSize
        || first.lineBoxContain != second.lineBoxContain
        || first.lineGrid != second.lineGrid
        || first.imageOrientation != second.imageOrientation
        || first.lineSnap != second.lineSnap
        || first.lineAlign != second.lineAlign
        || first.hangingPunctuation != second.hangingPunctuation
        || first.usedContentVisibility != second.usedContentVisibility
#if ENABLE(OVERFLOW_SCROLLING_TOUCH)
        || first.useTouchOverflowScrolling != second.useTouchOverflowScrolling
#endif
        || first.listStyleType != second.listStyleType
        || first.listStyleImage != second.listStyleImage
        || first.blockEllipsis != second.blockEllipsis)
        return true;

    if (first.textStrokeWidth != second.textStrokeWidth)
        return true;

    // These properties affect the cached stroke bounding box rects.
    if (first.capStyle != second.capStyle
        || first.joinStyle != second.joinStyle
        || first.strokeWidth != second.strokeWidth
        || first.miterLimit != second.miterLimit)
        return true;

    if (!arePointingToEqualData(first.quotes, second.quotes))
        return true;

    return false;
}

bool RenderStyle::changeRequiresLayout(const RenderStyle& other, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties) const
{
    if (m_svgStyle.ptr() != other.m_svgStyle.ptr() && m_svgStyle->changeRequiresLayout(other.m_svgStyle))
        return true;

    if (m_nonInheritedData.ptr() != other.m_nonInheritedData.ptr()) {
        if (m_nonInheritedData->boxData.ptr() != other.m_nonInheritedData->boxData.ptr()) {
            if (m_nonInheritedData->boxData->width() != other.m_nonInheritedData->boxData->width()
                || m_nonInheritedData->boxData->minWidth() != other.m_nonInheritedData->boxData->minWidth()
                || m_nonInheritedData->boxData->maxWidth() != other.m_nonInheritedData->boxData->maxWidth()
                || m_nonInheritedData->boxData->height() != other.m_nonInheritedData->boxData->height()
                || m_nonInheritedData->boxData->minHeight() != other.m_nonInheritedData->boxData->minHeight()
                || m_nonInheritedData->boxData->maxHeight() != other.m_nonInheritedData->boxData->maxHeight())
                return true;

            if (m_nonInheritedData->boxData->verticalAlign() != other.m_nonInheritedData->boxData->verticalAlign()
                || m_nonInheritedData->boxData->verticalAlignLength() != other.m_nonInheritedData->boxData->verticalAlignLength())
                return true;

            if (m_nonInheritedData->boxData->boxSizing() != other.m_nonInheritedData->boxData->boxSizing())
                return true;

            if (m_nonInheritedData->boxData->hasAutoUsedZIndex() != other.m_nonInheritedData->boxData->hasAutoUsedZIndex())
                return true;
        }

        if (m_nonInheritedData->surroundData.ptr() != other.m_nonInheritedData->surroundData.ptr()) {
            if (m_nonInheritedData->surroundData->margin != other.m_nonInheritedData->surroundData->margin)
                return true;

            if (m_nonInheritedData->surroundData->padding != other.m_nonInheritedData->surroundData->padding)
                return true;

            // If our border widths change, then we need to layout. Other changes to borders only necessitate a repaint.
            if (borderLeftWidth() != other.borderLeftWidth()
                || borderTopWidth() != other.borderTopWidth()
                || borderBottomWidth() != other.borderBottomWidth()
                || borderRightWidth() != other.borderRightWidth())
                return true;

            if (position() != PositionType::Static) {
                if (m_nonInheritedData->surroundData->offset != other.m_nonInheritedData->surroundData->offset) {
                    // FIXME: We would like to use SimplifiedLayout for relative positioning, but we can't quite do that yet.
                    // We need to make sure SimplifiedLayout can operate correctly on RenderInlines (we will need
                    // to add a selfNeedsSimplifiedLayout bit in order to not get confused and taint every line).
                    if (position() != PositionType::Absolute)
                        return true;

                    // Optimize for the case where a positioned layer is moving but not changing size.
                    if (!positionChangeIsMovementOnly(m_nonInheritedData->surroundData->offset, other.m_nonInheritedData->surroundData->offset, m_nonInheritedData->boxData->width()))
                        return true;
                }
            }
        }
    }

    // FIXME: We should add an optimized form of layout that just recomputes visual overflow.
    if (changeAffectsVisualOverflow(other))
        return true;

    if (m_nonInheritedData.ptr() != other.m_nonInheritedData.ptr()) {
        if (m_nonInheritedData->miscData.ptr() != other.m_nonInheritedData->miscData.ptr()
            && miscDataChangeRequiresLayout(*m_nonInheritedData->miscData, *other.m_nonInheritedData->miscData, changedContextSensitiveProperties))
            return true;

        if (m_nonInheritedData->rareData.ptr() != other.m_nonInheritedData->rareData.ptr()
            && rareDataChangeRequiresLayout(*m_nonInheritedData->rareData, *other.m_nonInheritedData->rareData, changedContextSensitiveProperties))
            return true;
    }

    if (m_rareInheritedData.ptr() != other.m_rareInheritedData.ptr()
        && rareInheritedDataChangeRequiresLayout(*m_rareInheritedData, *other.m_rareInheritedData))
        return true;

    if (m_inheritedData.ptr() != other.m_inheritedData.ptr()) {
        if (m_inheritedData->lineHeight != other.m_inheritedData->lineHeight
#if ENABLE(TEXT_AUTOSIZING)
            || m_inheritedData->specifiedLineHeight != other.m_inheritedData->specifiedLineHeight
#endif
            || m_inheritedData->fontCascade != other.m_inheritedData->fontCascade
            || m_inheritedData->horizontalBorderSpacing != other.m_inheritedData->horizontalBorderSpacing
            || m_inheritedData->verticalBorderSpacing != other.m_inheritedData->verticalBorderSpacing)
            return true;
    }

    if (m_inheritedFlags.boxDirection != other.m_inheritedFlags.boxDirection
        || m_inheritedFlags.rtlOrdering != other.m_inheritedFlags.rtlOrdering
        || m_nonInheritedFlags.position != other.m_nonInheritedFlags.position
        || m_nonInheritedFlags.floating != other.m_nonInheritedFlags.floating
        || m_nonInheritedFlags.originalDisplay != other.m_nonInheritedFlags.originalDisplay)
        return true;

    if (static_cast<DisplayType>(m_nonInheritedFlags.effectiveDisplay) >= DisplayType::Table) {
        if (m_inheritedFlags.borderCollapse != other.m_inheritedFlags.borderCollapse
            || m_inheritedFlags.emptyCells != other.m_inheritedFlags.emptyCells
            || m_inheritedFlags.captionSide != other.m_inheritedFlags.captionSide
            || tableLayout() != other.tableLayout())
            return true;

        // In the collapsing border model, 'hidden' suppresses other borders, while 'none'
        // does not, so these style differences can be width differences.
        if (m_inheritedFlags.borderCollapse
            && ((borderTopStyle() == BorderStyle::Hidden && other.borderTopStyle() == BorderStyle::None)
                || (borderTopStyle() == BorderStyle::None && other.borderTopStyle() == BorderStyle::Hidden)
                || (borderBottomStyle() == BorderStyle::Hidden && other.borderBottomStyle() == BorderStyle::None)
                || (borderBottomStyle() == BorderStyle::None && other.borderBottomStyle() == BorderStyle::Hidden)
                || (borderLeftStyle() == BorderStyle::Hidden && other.borderLeftStyle() == BorderStyle::None)
                || (borderLeftStyle() == BorderStyle::None && other.borderLeftStyle() == BorderStyle::Hidden)
                || (borderRightStyle() == BorderStyle::Hidden && other.borderRightStyle() == BorderStyle::None)
                || (borderRightStyle() == BorderStyle::None && other.borderRightStyle() == BorderStyle::Hidden)))
            return true;
    }

    if (static_cast<DisplayType>(m_nonInheritedFlags.effectiveDisplay) == DisplayType::ListItem) {
        if (m_inheritedFlags.listStylePosition != other.m_inheritedFlags.listStylePosition || m_rareInheritedData->listStyleType != other.m_rareInheritedData->listStyleType)
            return true;
    }

    if (m_inheritedFlags.textAlign != other.m_inheritedFlags.textAlign
        || m_inheritedFlags.textTransform != other.m_inheritedFlags.textTransform
        || m_inheritedFlags.direction != other.m_inheritedFlags.direction
        || m_inheritedFlags.whiteSpaceCollapse != other.m_inheritedFlags.whiteSpaceCollapse
        || m_inheritedFlags.textWrapMode != other.m_inheritedFlags.textWrapMode
        || m_inheritedFlags.textWrapStyle != other.m_inheritedFlags.textWrapStyle
        || m_nonInheritedFlags.clear != other.m_nonInheritedFlags.clear
        || m_nonInheritedFlags.unicodeBidi != other.m_nonInheritedFlags.unicodeBidi)
        return true;

    // Check block flow direction.
    if (m_inheritedFlags.writingMode != other.m_inheritedFlags.writingMode)
        return true;

    // Overflow returns a layout hint.
    if (m_nonInheritedFlags.overflowX != other.m_nonInheritedFlags.overflowX
        || m_nonInheritedFlags.overflowY != other.m_nonInheritedFlags.overflowY)
        return true;

    if ((usedVisibility() == Visibility::Collapse) != (other.usedVisibility() == Visibility::Collapse))
        return true;

    bool hasFirstLineStyle = hasPseudoStyle(PseudoId::FirstLine);
    if (hasFirstLineStyle != other.hasPseudoStyle(PseudoId::FirstLine))
        return true;

    if (hasFirstLineStyle) {
        auto* firstLineStyle = getCachedPseudoStyle({ PseudoId::FirstLine });
        if (!firstLineStyle)
            return true;
        auto* otherFirstLineStyle = other.getCachedPseudoStyle({ PseudoId::FirstLine });
        if (!otherFirstLineStyle)
            return true;
        // FIXME: Not all first line style changes actually need layout.
        if (*firstLineStyle != *otherFirstLineStyle)
            return true;
    }

    return false;
}

bool RenderStyle::changeRequiresPositionedLayoutOnly(const RenderStyle& other, OptionSet<StyleDifferenceContextSensitiveProperty>&) const
{
    if (position() == PositionType::Static)
        return false;

    if (m_nonInheritedData->surroundData->offset != other.m_nonInheritedData->surroundData->offset) {
        // Optimize for the case where a positioned layer is moving but not changing size.
        if (position() == PositionType::Absolute && positionChangeIsMovementOnly(m_nonInheritedData->surroundData->offset, other.m_nonInheritedData->surroundData->offset, m_nonInheritedData->boxData->width()))
            return true;
    }
    
    return false;
}

static bool miscDataChangeRequiresLayerRepaint(const StyleMiscNonInheritedData& first, const StyleMiscNonInheritedData& second, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties)
{
    if (first.opacity != second.opacity) {
        changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::Opacity);
        // Don't return true; keep looking for another change.
    }

    if (first.filter != second.filter) {
        changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::Filter);
        // Don't return true; keep looking for another change.
    }

    // FIXME: In SVG this needs to trigger a layout.
    if (first.mask != second.mask)
        return true;

    return false;
}

static bool rareDataChangeRequiresLayerRepaint(const StyleRareNonInheritedData& first, const StyleRareNonInheritedData& second, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties)
{
    if (first.effectiveBlendMode != second.effectiveBlendMode)
        return true;

    if (first.backdropFilter != second.backdropFilter) {
        changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::Filter);
        // Don't return true; keep looking for another change.
    }

    // FIXME: In SVG this needs to trigger a layout.
    if (first.maskBorder != second.maskBorder)
        return true;

    return false;
}

bool RenderStyle::changeRequiresLayerRepaint(const RenderStyle& other, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties) const
{
    // Style::Resolver has ensured that zIndex is non-auto only if it's applicable.

    if (m_nonInheritedData.ptr() != other.m_nonInheritedData.ptr()) {
        if (m_nonInheritedData->boxData.ptr() != other.m_nonInheritedData->boxData.ptr()) {
            if (m_nonInheritedData->boxData->usedZIndex() != other.m_nonInheritedData->boxData->usedZIndex() || m_nonInheritedData->boxData->hasAutoUsedZIndex() != other.m_nonInheritedData->boxData->hasAutoUsedZIndex())
                return true;
        }

        if (position() != PositionType::Static) {
            if (m_nonInheritedData->rareData.ptr() != other.m_nonInheritedData->rareData.ptr()) {
                if (m_nonInheritedData->rareData->clip != other.m_nonInheritedData->rareData->clip || m_nonInheritedData->rareData->hasClip != other.m_nonInheritedData->rareData->hasClip) {
                    changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::ClipRect);
                    return true;
                }
            }
        }

        if (m_nonInheritedData->miscData.ptr() != other.m_nonInheritedData->miscData.ptr()
            && miscDataChangeRequiresLayerRepaint(*m_nonInheritedData->miscData, *other.m_nonInheritedData->miscData, changedContextSensitiveProperties))
            return true;

        if (m_nonInheritedData->rareData.ptr() != other.m_nonInheritedData->rareData.ptr()
            && rareDataChangeRequiresLayerRepaint(*m_nonInheritedData->rareData, *other.m_nonInheritedData->rareData, changedContextSensitiveProperties))
            return true;
    }

    return false;
}

static bool requiresPainting(const RenderStyle& style)
{
    if (style.usedVisibility() == Visibility::Hidden)
        return false;
    if (!style.opacity())
        return false;
    return true;
}

static bool miscDataChangeRequiresRepaint(const StyleMiscNonInheritedData& first, const StyleMiscNonInheritedData& second, OptionSet<StyleDifferenceContextSensitiveProperty>&)
{
    if (first.userDrag != second.userDrag
        || first.objectFit != second.objectFit
        || first.objectPosition != second.objectPosition)
        return true;

    return false;
}

static bool rareDataChangeRequiresRepaint(const StyleRareNonInheritedData& first, const StyleRareNonInheritedData& second, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties)
{
    if (first.shapeOutside != second.shapeOutside)
        return true;

    // FIXME: this should probably be moved to changeRequiresLayerRepaint().
    if (first.clipPath != second.clipPath) {
        changedContextSensitiveProperties.add(StyleDifferenceContextSensitiveProperty::ClipPath);
        // Don't return true; keep looking for another change.
    }

    return false;
}

static bool rareInheritedDataChangeRequiresRepaint(const StyleRareInheritedData& first, const StyleRareInheritedData& second)
{
    return first.effectiveInert != second.effectiveInert
        || first.userModify != second.userModify
        || first.userSelect != second.userSelect
        || first.appleColorFilter != second.appleColorFilter
        || first.imageRendering != second.imageRendering
        || first.accentColor != second.accentColor
#if ENABLE(DARK_MODE_CSS)
        || first.colorScheme != second.colorScheme
#endif
    ;
}

void RenderStyle::addCustomPaintWatchProperty(const AtomString& name)
{
    auto& data = m_nonInheritedData.access().rareData.access();
    data.customPaintWatchedProperties.add(name);
}

inline static bool changedCustomPaintWatchedProperty(const RenderStyle& a, const StyleRareNonInheritedData& aData, const RenderStyle& b, const StyleRareNonInheritedData& bData)
{
    auto& propertiesA = aData.customPaintWatchedProperties;
    auto& propertiesB = bData.customPaintWatchedProperties;

    if (UNLIKELY(!propertiesA.isEmpty() || !propertiesB.isEmpty())) {
        // FIXME: We should not need to use ComputedStyleExtractor here.
        ComputedStyleExtractor extractor((Element*) nullptr);

        for (auto& watchPropertiesMap : { propertiesA, propertiesB }) {
            for (auto& name : watchPropertiesMap) {
                RefPtr<const CSSValue> valueA;
                RefPtr<const CSSValue> valueB;
                if (isCustomPropertyName(name)) {
                    valueA = a.customPropertyValue(name);
                    valueB = b.customPropertyValue(name);
                } else {
                    CSSPropertyID propertyID = cssPropertyID(name);
                    if (!propertyID)
                        continue;
                    valueA = extractor.valueForPropertyInStyle(a, propertyID);
                    valueB = extractor.valueForPropertyInStyle(b, propertyID);
                }

                if ((valueA && !valueB) || (!valueA && valueB))
                    return true;

                if (!valueA)
                    continue;

                if (!(*valueA == *valueB))
                    return true;
            }
        }
    }

    return false;
}

bool RenderStyle::changeRequiresRepaint(const RenderStyle& other, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties) const
{
    bool currentColorDiffers = m_inheritedData->color != other.m_inheritedData->color;

    if (currentColorDiffers || m_svgStyle.ptr() != other.m_svgStyle.ptr()) {
        if (m_svgStyle->changeRequiresRepaint(other.m_svgStyle, currentColorDiffers))
            return true;
    }

    if (!requiresPainting(*this) && !requiresPainting(other))
        return false;

    if (m_inheritedFlags.visibility != other.m_inheritedFlags.visibility
        || m_inheritedFlags.printColorAdjust != other.m_inheritedFlags.printColorAdjust
        || m_inheritedFlags.insideLink != other.m_inheritedFlags.insideLink
        || m_inheritedFlags.insideDefaultButton != other.m_inheritedFlags.insideDefaultButton)
        return true;


    if (currentColorDiffers || m_nonInheritedData.ptr() != other.m_nonInheritedData.ptr()) {
        if (currentColorDiffers || m_nonInheritedData->backgroundData.ptr() != other.m_nonInheritedData->backgroundData.ptr()) {
            if (!m_nonInheritedData->backgroundData->isEquivalentForPainting(*other.m_nonInheritedData->backgroundData, currentColorDiffers))
                return true;
        }

        if (currentColorDiffers || m_nonInheritedData->surroundData.ptr() != other.m_nonInheritedData->surroundData.ptr()) {
            if (!m_nonInheritedData->surroundData->border.isEquivalentForPainting(other.m_nonInheritedData->surroundData->border, currentColorDiffers))
                return true;
        }
    }

    if (m_nonInheritedData.ptr() != other.m_nonInheritedData.ptr()) {
        if (m_nonInheritedData->miscData.ptr() != other.m_nonInheritedData->miscData.ptr()
            && miscDataChangeRequiresRepaint(*m_nonInheritedData->miscData, *other.m_nonInheritedData->miscData, changedContextSensitiveProperties))
            return true;

        if (m_nonInheritedData->rareData.ptr() != other.m_nonInheritedData->rareData.ptr()
            && rareDataChangeRequiresRepaint(*m_nonInheritedData->rareData, *other.m_nonInheritedData->rareData, changedContextSensitiveProperties))
            return true;
    }

    if (m_rareInheritedData.ptr() != other.m_rareInheritedData.ptr()
        && rareInheritedDataChangeRequiresRepaint(*m_rareInheritedData, *other.m_rareInheritedData))
        return true;

    if (changedCustomPaintWatchedProperty(*this, *m_nonInheritedData->rareData, other, *other.m_nonInheritedData->rareData))
        return true;

    return false;
}

bool RenderStyle::changeRequiresRepaintIfText(const RenderStyle& other, OptionSet<StyleDifferenceContextSensitiveProperty>&) const
{
    // FIXME: Does this code need to consider currentColorDiffers? webkit.org/b/266833
    if (m_inheritedData->color != other.m_inheritedData->color)
        return true;

    if (m_inheritedFlags.textDecorationLines != other.m_inheritedFlags.textDecorationLines
        || m_nonInheritedFlags.textDecorationLine != other.m_nonInheritedFlags.textDecorationLine)
        return true;

    if (m_nonInheritedData->rareData.ptr() != other.m_nonInheritedData->rareData.ptr()) {
        if (m_nonInheritedData->rareData->textDecorationStyle != other.m_nonInheritedData->rareData->textDecorationStyle
            || m_nonInheritedData->rareData->textDecorationColor != other.m_nonInheritedData->rareData->textDecorationColor
            || m_nonInheritedData->rareData->textDecorationThickness != other.m_nonInheritedData->rareData->textDecorationThickness)
            return true;
    }

    if (m_rareInheritedData.ptr() != other.m_rareInheritedData.ptr()) {
        if (m_rareInheritedData->textDecorationSkipInk != other.m_rareInheritedData->textDecorationSkipInk
            || m_rareInheritedData->textFillColor != other.m_rareInheritedData->textFillColor
            || m_rareInheritedData->textStrokeColor != other.m_rareInheritedData->textStrokeColor
            || m_rareInheritedData->textEmphasisColor != other.m_rareInheritedData->textEmphasisColor
            || m_rareInheritedData->textEmphasisFill != other.m_rareInheritedData->textEmphasisFill
            || m_rareInheritedData->strokeColor != other.m_rareInheritedData->strokeColor
            || m_rareInheritedData->caretColor != other.m_rareInheritedData->caretColor)
            return true;
    }

    return false;
}

bool RenderStyle::changeRequiresRecompositeLayer(const RenderStyle& other, OptionSet<StyleDifferenceContextSensitiveProperty>&) const
{
    if (m_inheritedFlags.pointerEvents != other.m_inheritedFlags.pointerEvents)
        return true;

    if (m_nonInheritedData.ptr() != other.m_nonInheritedData.ptr() && m_nonInheritedData->rareData.ptr() != other.m_nonInheritedData->rareData.ptr()) {
        if (usedTransformStyle3D() != other.usedTransformStyle3D()
            || m_nonInheritedData->rareData->backfaceVisibility != other.m_nonInheritedData->rareData->backfaceVisibility
            || m_nonInheritedData->rareData->perspective != other.m_nonInheritedData->rareData->perspective
            || m_nonInheritedData->rareData->perspectiveOriginX != other.m_nonInheritedData->rareData->perspectiveOriginX
            || m_nonInheritedData->rareData->perspectiveOriginY != other.m_nonInheritedData->rareData->perspectiveOriginY
            || m_nonInheritedData->rareData->overscrollBehaviorX != other.m_nonInheritedData->rareData->overscrollBehaviorX
            || m_nonInheritedData->rareData->overscrollBehaviorY != other.m_nonInheritedData->rareData->overscrollBehaviorY)
            return true;
    }

    if (m_rareInheritedData.ptr() != other.m_rareInheritedData.ptr() && m_rareInheritedData->effectiveInert != other.m_rareInheritedData->effectiveInert)
        return true;

    return false;
}

bool RenderStyle::scrollAnchoringSuppressionStyleDidChange(const RenderStyle* other) const
{
    // https://drafts.csswg.org/css-scroll-anchoring/#suppression-triggers
    // Determine if there are any style changes that should result in an scroll anchoring suppression
    if (!other)
        return false;

    if (m_nonInheritedData->boxData.ptr() != other->m_nonInheritedData->boxData.ptr()) {
        if (m_nonInheritedData->boxData->width() != other->m_nonInheritedData->boxData->width()
            || m_nonInheritedData->boxData->minWidth() != other->m_nonInheritedData->boxData->minWidth()
            || m_nonInheritedData->boxData->maxWidth() != other->m_nonInheritedData->boxData->maxWidth()
            || m_nonInheritedData->boxData->height() != other->m_nonInheritedData->boxData->height()
            || m_nonInheritedData->boxData->minHeight() != other->m_nonInheritedData->boxData->minHeight()
            || m_nonInheritedData->boxData->maxHeight() != other->m_nonInheritedData->boxData->maxHeight())
            return true;
    }

    if (overflowAnchor() != other->overflowAnchor() && overflowAnchor() == OverflowAnchor::None)
        return true;

    if (position() != other->position())
        return true;

    if (m_nonInheritedData->surroundData.ptr() && other->m_nonInheritedData->surroundData.ptr() && m_nonInheritedData->surroundData != other->m_nonInheritedData->surroundData) {
        if (m_nonInheritedData->surroundData->margin != other->m_nonInheritedData->surroundData->margin)
            return true;

        if (m_nonInheritedData->surroundData->padding != other->m_nonInheritedData->surroundData->padding)
            return true;
    }

    if (position() != PositionType::Static) {
        if (m_nonInheritedData->surroundData->offset != other->m_nonInheritedData->surroundData->offset)
            return true;
    }

    if (hasTransformRelatedProperty() != other->hasTransformRelatedProperty())
        return true;

    return false;
}

bool RenderStyle::outOfFlowPositionStyleDidChange(const RenderStyle* other) const
{
    // https://drafts.csswg.org/css-scroll-anchoring/#suppression-triggers
    // Determine if there is a style change that causes an element to become or stop
    // being absolutely or fixed positioned
    return other && hasOutOfFlowPosition() != other->hasOutOfFlowPosition();
}

StyleDifference RenderStyle::diff(const RenderStyle& other, OptionSet<StyleDifferenceContextSensitiveProperty>& changedContextSensitiveProperties) const
{
    changedContextSensitiveProperties = OptionSet<StyleDifferenceContextSensitiveProperty>();

    if (changeRequiresLayout(other, changedContextSensitiveProperties))
        return StyleDifference::Layout;

    if (changeRequiresPositionedLayoutOnly(other, changedContextSensitiveProperties))
        return StyleDifference::LayoutPositionedMovementOnly;

    if (changeRequiresLayerRepaint(other, changedContextSensitiveProperties))
        return StyleDifference::RepaintLayer;

    if (changeRequiresRepaint(other, changedContextSensitiveProperties))
        return StyleDifference::Repaint;

    if (changeRequiresRepaintIfText(other, changedContextSensitiveProperties))
        return StyleDifference::RepaintIfText;

    // FIXME: RecompositeLayer should also behave as a priority bit (e.g when the style change requires layout, we know that
    // the content also needs repaint and it will eventually get repainted,
    // but a repaint type of change (e.g. color change) does not necessarily trigger recomposition). 
    if (changeRequiresRecompositeLayer(other, changedContextSensitiveProperties))
        return StyleDifference::RecompositeLayer;

    // Cursors are not checked, since they will be set appropriately in response to mouse events,
    // so they don't need to cause any repaint or layout.

    // Animations don't need to be checked either.  We always set the new style on the RenderObject, so we will get a chance to fire off
    // the resulting transition properly.
    return StyleDifference::Equal;
}

bool RenderStyle::diffRequiresLayerRepaint(const RenderStyle& style, bool isComposited) const
{
    OptionSet<StyleDifferenceContextSensitiveProperty> changedContextSensitiveProperties;

    if (changeRequiresRepaint(style, changedContextSensitiveProperties))
        return true;

    if (isComposited && changeRequiresLayerRepaint(style, changedContextSensitiveProperties))
        return changedContextSensitiveProperties.contains(StyleDifferenceContextSensitiveProperty::ClipRect);

    return false;
}

void RenderStyle::conservativelyCollectChangedAnimatableProperties(const RenderStyle& other, CSSPropertiesBitSet& changingProperties) const
{
    // FIXME: Consider auto-generating this function from CSSProperties.json.

    // This function conservatively answers what CSS properties we should visit for CSS transitions.
    // We do not need to precisely check equivalence before saying "this property needs to be visited".
    // Right now, we are designing this based on Speedometer3.0 data.

    auto conservativelyCollectChangedAnimatablePropertiesViaInheritedFlags = [&](auto& first, auto& second) {
        if (first.emptyCells != second.emptyCells)
            changingProperties.m_properties.set(CSSPropertyEmptyCells);
        if (first.captionSide != second.captionSide)
            changingProperties.m_properties.set(CSSPropertyCaptionSide);
        if (first.listStylePosition != second.listStylePosition)
            changingProperties.m_properties.set(CSSPropertyListStylePosition);
        if (first.visibility != second.visibility)
            changingProperties.m_properties.set(CSSPropertyVisibility);
        if (first.textAlign != second.textAlign)
            changingProperties.m_properties.set(CSSPropertyTextAlign);
        if (first.textTransform != second.textTransform)
            changingProperties.m_properties.set(CSSPropertyTextTransform);
        if (first.textDecorationLines != second.textDecorationLines)
            changingProperties.m_properties.set(CSSPropertyTextDecorationLine);
        if (first.cursor != second.cursor)
            changingProperties.m_properties.set(CSSPropertyCursor);
        if (first.whiteSpaceCollapse != second.whiteSpaceCollapse)
            changingProperties.m_properties.set(CSSPropertyWhiteSpaceCollapse);
        if (first.textWrapMode != second.textWrapMode)
            changingProperties.m_properties.set(CSSPropertyTextWrapMode);
        if (first.textWrapStyle != second.textWrapStyle)
            changingProperties.m_properties.set(CSSPropertyTextWrapStyle);
        if (first.borderCollapse != second.borderCollapse)
            changingProperties.m_properties.set(CSSPropertyBorderCollapse);
        if (first.printColorAdjust != second.printColorAdjust)
            changingProperties.m_properties.set(CSSPropertyPrintColorAdjust);
        if (first.pointerEvents != second.pointerEvents)
            changingProperties.m_properties.set(CSSPropertyPointerEvents);

        // direction and writingMode changes conversion of logical -> pysical properties.
        // Thus we need to list up all physical properties.
        if (first.direction != second.direction || first.writingMode != second.writingMode) {
            changingProperties.m_properties.merge(CSSProperty::physicalProperties);
            if (first.writingMode != second.writingMode)
                changingProperties.m_properties.set(CSSPropertyTextEmphasisStyle);
        }

        // insideLink changes visited / non-visited colors.
        // Thus we need to list up all color properties.
        if (first.insideLink != second.insideLink)
            changingProperties.m_properties.merge(CSSProperty::colorProperties);

        // Non animated styles are followings.
        // cursorVisibility
        // boxDirection
        // rtlOrdering
        // insideDefaultButton
        // autosizeStatus
        // hasExplicitlySetColor
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaNonInheritedFlags = [&](auto& first, auto& second) {
        if (first.overflowX != second.overflowX)
            changingProperties.m_properties.set(CSSPropertyOverflowX);
        if (first.overflowY != second.overflowY)
            changingProperties.m_properties.set(CSSPropertyOverflowY);
        if (first.clear != second.clear)
            changingProperties.m_properties.set(CSSPropertyClear);
        if (first.position != second.position)
            changingProperties.m_properties.set(CSSPropertyPosition);
        if (first.effectiveDisplay != second.effectiveDisplay)
            changingProperties.m_properties.set(CSSPropertyDisplay);
        if (first.floating != second.floating)
            changingProperties.m_properties.set(CSSPropertyFloat);
        if (first.textDecorationLine != second.textDecorationLine)
            changingProperties.m_properties.set(CSSPropertyTextDecorationLine);

        // Non animated styles are followings.
        // originalDisplay
        // unicodeBidi
        // usesViewportUnits
        // usesContainerUnits
        // hasExplicitlyInheritedProperties
        // disallowsFastPathInheritance
        // hasContentNone
        // isUnique
        // emptyState
        // firstChildState
        // lastChildState
        // isLink
        // pseudoElementType
        // pseudoBits
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaTransformData = [&](auto& first, auto& second) {
        if (first.x != second.x)
            changingProperties.m_properties.set(CSSPropertyTransformOriginX);
        if (first.y != second.y)
            changingProperties.m_properties.set(CSSPropertyTransformOriginY);
        if (first.z != second.z)
            changingProperties.m_properties.set(CSSPropertyTransformOriginZ);
        if (first.transformBox != second.transformBox)
            changingProperties.m_properties.set(CSSPropertyTransformBox);
        if (first.operations != second.operations)
            changingProperties.m_properties.set(CSSPropertyTransform);
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaNonInheritedBoxData = [&](auto& first, auto& second) {
        if (first.width() != second.width())
            changingProperties.m_properties.set(CSSPropertyWidth);
        if (first.height() != second.height())
            changingProperties.m_properties.set(CSSPropertyHeight);
        if (first.minWidth() != second.minWidth())
            changingProperties.m_properties.set(CSSPropertyMinWidth);
        if (first.maxWidth() != second.maxWidth())
            changingProperties.m_properties.set(CSSPropertyMaxWidth);
        if (first.minHeight() != second.minHeight())
            changingProperties.m_properties.set(CSSPropertyMinHeight);
        if (first.maxHeight() != second.maxHeight())
            changingProperties.m_properties.set(CSSPropertyMaxHeight);
        if (first.verticalAlign() != second.verticalAlign() || first.verticalAlignLength() != second.verticalAlignLength())
            changingProperties.m_properties.set(CSSPropertyVerticalAlign);
        if (first.specifiedZIndex() != second.specifiedZIndex() || first.hasAutoSpecifiedZIndex() != second.hasAutoSpecifiedZIndex())
            changingProperties.m_properties.set(CSSPropertyZIndex);
        if (first.boxSizing() != second.boxSizing())
            changingProperties.m_properties.set(CSSPropertyBoxSizing);
        if (first.boxDecorationBreak() != second.boxDecorationBreak())
            changingProperties.m_properties.set(CSSPropertyWebkitBoxDecorationBreak);
        // Non animated styles are followings.
        // usedZIndex
        // hasAutoUsedZIndex
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaNonInheritedBackgroundData = [&](auto& first, auto& second) {
        if (first.background != second.background) {
            changingProperties.m_properties.set(CSSPropertyBackgroundImage);
            changingProperties.m_properties.set(CSSPropertyBackgroundPositionX);
            changingProperties.m_properties.set(CSSPropertyBackgroundPositionY);
            changingProperties.m_properties.set(CSSPropertyBackgroundSize);
            changingProperties.m_properties.set(CSSPropertyBackgroundAttachment);
            changingProperties.m_properties.set(CSSPropertyBackgroundClip);
            changingProperties.m_properties.set(CSSPropertyBackgroundOrigin);
            changingProperties.m_properties.set(CSSPropertyBackgroundRepeat);
            changingProperties.m_properties.set(CSSPropertyBackgroundBlendMode);
        }
        if (first.color != second.color)
            changingProperties.m_properties.set(CSSPropertyBackgroundColor);
        if (first.outline != second.outline) {
            changingProperties.m_properties.set(CSSPropertyOutlineColor);
            changingProperties.m_properties.set(CSSPropertyOutlineStyle);
            changingProperties.m_properties.set(CSSPropertyOutlineWidth);
            changingProperties.m_properties.set(CSSPropertyOutlineOffset);
        }
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaNonInheritedSurroundData = [&](auto& first, auto& second) {
        if (first.offset.top() != second.offset.top())
            changingProperties.m_properties.set(CSSPropertyTop);
        if (first.offset.left() != second.offset.left())
            changingProperties.m_properties.set(CSSPropertyLeft);
        if (first.offset.bottom() != second.offset.bottom())
            changingProperties.m_properties.set(CSSPropertyBottom);
        if (first.offset.right() != second.offset.right())
            changingProperties.m_properties.set(CSSPropertyRight);

        if (first.margin.top() != second.margin.top())
            changingProperties.m_properties.set(CSSPropertyMarginTop);
        if (first.margin.left() != second.margin.left())
            changingProperties.m_properties.set(CSSPropertyMarginLeft);
        if (first.margin.bottom() != second.margin.bottom())
            changingProperties.m_properties.set(CSSPropertyMarginBottom);
        if (first.margin.right() != second.margin.right())
            changingProperties.m_properties.set(CSSPropertyMarginRight);

        if (first.padding.top() != second.padding.top())
            changingProperties.m_properties.set(CSSPropertyPaddingTop);
        if (first.padding.left() != second.padding.left())
            changingProperties.m_properties.set(CSSPropertyPaddingLeft);
        if (first.padding.bottom() != second.padding.bottom())
            changingProperties.m_properties.set(CSSPropertyPaddingBottom);
        if (first.padding.right() != second.padding.right())
            changingProperties.m_properties.set(CSSPropertyPaddingRight);

        if (first.border != second.border) {
            if (first.border.top() != second.border.top()) {
                changingProperties.m_properties.set(CSSPropertyBorderTopWidth);
                changingProperties.m_properties.set(CSSPropertyBorderTopColor);
                changingProperties.m_properties.set(CSSPropertyBorderTopStyle);
            }
            if (first.border.left() != second.border.left()) {
                changingProperties.m_properties.set(CSSPropertyBorderLeftWidth);
                changingProperties.m_properties.set(CSSPropertyBorderLeftColor);
                changingProperties.m_properties.set(CSSPropertyBorderLeftStyle);
            }
            if (first.border.bottom() != second.border.bottom()) {
                changingProperties.m_properties.set(CSSPropertyBorderBottomWidth);
                changingProperties.m_properties.set(CSSPropertyBorderBottomColor);
                changingProperties.m_properties.set(CSSPropertyBorderBottomStyle);
            }
            if (first.border.right() != second.border.right()) {
                changingProperties.m_properties.set(CSSPropertyBorderRightWidth);
                changingProperties.m_properties.set(CSSPropertyBorderRightColor);
                changingProperties.m_properties.set(CSSPropertyBorderRightStyle);
            }
            if (first.border.image() != second.border.image()) {
                changingProperties.m_properties.set(CSSPropertyBorderImageSlice);
                changingProperties.m_properties.set(CSSPropertyBorderImageWidth);
                changingProperties.m_properties.set(CSSPropertyBorderImageRepeat);
                changingProperties.m_properties.set(CSSPropertyBorderImageSource);
                changingProperties.m_properties.set(CSSPropertyBorderImageOutset);
            }
            if (first.border.topLeftRadius() != second.border.topLeftRadius())
                changingProperties.m_properties.set(CSSPropertyBorderTopLeftRadius);
            if (first.border.topRightRadius() != second.border.topRightRadius())
                changingProperties.m_properties.set(CSSPropertyBorderTopRightRadius);
            if (first.border.bottomLeftRadius() != second.border.bottomLeftRadius())
                changingProperties.m_properties.set(CSSPropertyBorderBottomLeftRadius);
            if (first.border.bottomRightRadius() != second.border.bottomRightRadius())
                changingProperties.m_properties.set(CSSPropertyBorderBottomRightRadius);
        }

        // Non animated styles are followings.
        // hasExplicitlySetBorderBottomLeftRadius
        // hasExplicitlySetBorderBottomRightRadius
        // hasExplicitlySetBorderTopLeftRadius
        // hasExplicitlySetBorderTopRightRadius
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaNonInheritedMiscData = [&](auto& first, auto& second) {
        if (first.opacity != second.opacity)
            changingProperties.m_properties.set(CSSPropertyOpacity);

        if (first.flexibleBox != second.flexibleBox) {
            changingProperties.m_properties.set(CSSPropertyFlexBasis);
            changingProperties.m_properties.set(CSSPropertyFlexDirection);
            changingProperties.m_properties.set(CSSPropertyFlexGrow);
            changingProperties.m_properties.set(CSSPropertyFlexShrink);
            changingProperties.m_properties.set(CSSPropertyFlexWrap);
        }

        if (first.multiCol != second.multiCol) {
            changingProperties.m_properties.set(CSSPropertyColumnCount);
            changingProperties.m_properties.set(CSSPropertyColumnFill);
            changingProperties.m_properties.set(CSSPropertyColumnSpan);
            changingProperties.m_properties.set(CSSPropertyColumnWidth);
            changingProperties.m_properties.set(CSSPropertyColumnRuleColor);
            changingProperties.m_properties.set(CSSPropertyColumnRuleStyle);
            changingProperties.m_properties.set(CSSPropertyColumnRuleWidth);
        }

        if (first.filter != second.filter)
            changingProperties.m_properties.set(CSSPropertyFilter);

        if (first.mask != second.mask) {
            changingProperties.m_properties.set(CSSPropertyMaskImage);
            changingProperties.m_properties.set(CSSPropertyMaskClip);
            changingProperties.m_properties.set(CSSPropertyMaskComposite);
            changingProperties.m_properties.set(CSSPropertyMaskMode);
            changingProperties.m_properties.set(CSSPropertyMaskOrigin);
            changingProperties.m_properties.set(CSSPropertyWebkitMaskPositionX);
            changingProperties.m_properties.set(CSSPropertyWebkitMaskPositionY);
            changingProperties.m_properties.set(CSSPropertyMaskSize);
            changingProperties.m_properties.set(CSSPropertyMaskRepeat);
        }

        if (first.visitedLinkColor.ptr() != second.visitedLinkColor.ptr()) {
            if (first.visitedLinkColor->background != second.visitedLinkColor->background)
                changingProperties.m_properties.set(CSSPropertyBackgroundColor);
            if (first.visitedLinkColor->borderLeft != second.visitedLinkColor->borderLeft)
                changingProperties.m_properties.set(CSSPropertyBorderLeftColor);
            if (first.visitedLinkColor->borderRight != second.visitedLinkColor->borderRight)
                changingProperties.m_properties.set(CSSPropertyBorderRightColor);
            if (first.visitedLinkColor->borderTop != second.visitedLinkColor->borderTop)
                changingProperties.m_properties.set(CSSPropertyBorderTopColor);
            if (first.visitedLinkColor->borderBottom != second.visitedLinkColor->borderBottom)
                changingProperties.m_properties.set(CSSPropertyBorderBottomColor);
            if (first.visitedLinkColor->textDecoration != second.visitedLinkColor->textDecoration)
                changingProperties.m_properties.set(CSSPropertyTextDecorationColor);
            if (first.visitedLinkColor->outline != second.visitedLinkColor->outline)
                changingProperties.m_properties.set(CSSPropertyOutlineColor);
        }

        if (first.content != second.content)
            changingProperties.m_properties.set(CSSPropertyContent);

        if (first.boxShadow != second.boxShadow) {
            changingProperties.m_properties.set(CSSPropertyBoxShadow);
            changingProperties.m_properties.set(CSSPropertyWebkitBoxShadow);
        }

        if (first.aspectRatioWidth != second.aspectRatioWidth || first.aspectRatioHeight != second.aspectRatioHeight || first.aspectRatioType != second.aspectRatioType)
            changingProperties.m_properties.set(CSSPropertyAspectRatio);

        if (first.alignContent != second.alignContent)
            changingProperties.m_properties.set(CSSPropertyAlignContent);
        if (first.justifyContent != second.justifyContent)
            changingProperties.m_properties.set(CSSPropertyJustifyContent);
        if (first.alignItems != second.alignItems)
            changingProperties.m_properties.set(CSSPropertyAlignItems);
        if (first.alignSelf != second.alignSelf)
            changingProperties.m_properties.set(CSSPropertyAlignSelf);
        if (first.justifyItems != second.justifyItems)
            changingProperties.m_properties.set(CSSPropertyJustifyItems);
        if (first.justifySelf != second.justifySelf)
            changingProperties.m_properties.set(CSSPropertyJustifySelf);
        if (first.order != second.order)
            changingProperties.m_properties.set(CSSPropertyOrder);
        if (first.objectPosition != second.objectPosition)
            changingProperties.m_properties.set(CSSPropertyObjectPosition);
        if (first.textOverflow != second.textOverflow)
            changingProperties.m_properties.set(CSSPropertyTextOverflow);
        if (first.resize != second.resize)
            changingProperties.m_properties.set(CSSPropertyResize);
        if (first.objectFit != second.objectFit)
            changingProperties.m_properties.set(CSSPropertyObjectFit);
        if (first.appearance != second.appearance)
            changingProperties.m_properties.set(CSSPropertyAppearance);
        if (first.tableLayout != second.tableLayout)
            changingProperties.m_properties.set(CSSPropertyTableLayout);

        if (first.transform.ptr() != second.transform.ptr())
            conservativelyCollectChangedAnimatablePropertiesViaTransformData(*first.transform, *second.transform);

        // Non animated styles are followings.
        // deprecatedFlexibleBox
        // hasAttrContent
        // hasExplicitlySetColorScheme
        // hasExplicitlySetDirection
        // hasExplicitlySetWritingMode
        // usedAppearance
        // userDrag
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaNonInheritedRareData = [&](auto& first, auto& second) {
        if (first.blockStepInsert != second.blockStepInsert)
            changingProperties.m_properties.set(CSSPropertyBlockStepInsert);
        if (first.blockStepSize != second.blockStepSize)
            changingProperties.m_properties.set(CSSPropertyBlockStepSize);
        if (first.containIntrinsicWidth != second.containIntrinsicWidth || first.containIntrinsicWidthType != second.containIntrinsicWidthType)
            changingProperties.m_properties.set(CSSPropertyContainIntrinsicWidth);
        if (first.containIntrinsicHeight != second.containIntrinsicHeight || first.containIntrinsicHeightType != second.containIntrinsicHeightType)
            changingProperties.m_properties.set(CSSPropertyContainIntrinsicHeight);
        if (first.perspectiveOriginX != second.perspectiveOriginX)
            changingProperties.m_properties.set(CSSPropertyPerspectiveOriginX);
        if (first.perspectiveOriginY != second.perspectiveOriginY)
            changingProperties.m_properties.set(CSSPropertyPerspectiveOriginY);
        if (first.initialLetter != second.initialLetter)
            changingProperties.m_properties.set(CSSPropertyWebkitInitialLetter);
        if (first.backdropFilter != second.backdropFilter)
            changingProperties.m_properties.set(CSSPropertyWebkitBackdropFilter);
        if (first.grid != second.grid) {
            changingProperties.m_properties.set(CSSPropertyGridAutoColumns);
            changingProperties.m_properties.set(CSSPropertyGridAutoFlow);
            changingProperties.m_properties.set(CSSPropertyGridAutoRows);
            changingProperties.m_properties.set(CSSPropertyGridTemplateColumns);
            changingProperties.m_properties.set(CSSPropertyGridTemplateRows);
            changingProperties.m_properties.set(CSSPropertyGridTemplateAreas);
        }
        if (first.gridItem != second.gridItem) {
            changingProperties.m_properties.set(CSSPropertyGridColumnStart);
            changingProperties.m_properties.set(CSSPropertyGridColumnEnd);
            changingProperties.m_properties.set(CSSPropertyGridRowStart);
            changingProperties.m_properties.set(CSSPropertyGridRowEnd);
        }
        if (first.clip != second.clip)
            changingProperties.m_properties.set(CSSPropertyClip);
        if (first.counterDirectives.map != second.counterDirectives.map) {
            changingProperties.m_properties.set(CSSPropertyCounterIncrement);
            changingProperties.m_properties.set(CSSPropertyCounterReset);
            changingProperties.m_properties.set(CSSPropertyCounterSet);
        }
        if (first.maskBorder != second.maskBorder) {
            changingProperties.m_properties.set(CSSPropertyMaskBorderSource);
            changingProperties.m_properties.set(CSSPropertyMaskBorderSlice);
            changingProperties.m_properties.set(CSSPropertyMaskBorderWidth);
            changingProperties.m_properties.set(CSSPropertyMaskBorderOutset);
            changingProperties.m_properties.set(CSSPropertyMaskBorderRepeat);
            changingProperties.m_properties.set(CSSPropertyWebkitMaskBoxImage);
        }
        if (!arePointingToEqualData(first.shapeOutside, second.shapeOutside))
            changingProperties.m_properties.set(CSSPropertyShapeOutside);
        if (first.shapeMargin != second.shapeMargin)
            changingProperties.m_properties.set(CSSPropertyShapeMargin);
        if (first.shapeImageThreshold != second.shapeImageThreshold)
            changingProperties.m_properties.set(CSSPropertyShapeImageThreshold);
        if (first.perspective != second.perspective)
            changingProperties.m_properties.set(CSSPropertyPerspective);
        if (!arePointingToEqualData(first.clipPath, second.clipPath))
            changingProperties.m_properties.set(CSSPropertyClipPath);
        if (first.textDecorationColor != second.textDecorationColor)
            changingProperties.m_properties.set(CSSPropertyTextDecorationColor);
        if (!arePointingToEqualData(first.rotate, second.rotate))
            changingProperties.m_properties.set(CSSPropertyRotate);
        if (!arePointingToEqualData(first.scale, second.scale))
            changingProperties.m_properties.set(CSSPropertyScale);
        if (!arePointingToEqualData(first.translate, second.translate))
            changingProperties.m_properties.set(CSSPropertyTranslate);
        if (!arePointingToEqualData(first.offsetPath, second.offsetPath))
            changingProperties.m_properties.set(CSSPropertyOffsetPath);
        if (first.columnGap != second.columnGap)
            changingProperties.m_properties.set(CSSPropertyColumnGap);
        if (first.rowGap != second.rowGap)
            changingProperties.m_properties.set(CSSPropertyRowGap);
        if (first.offsetDistance != second.offsetDistance)
            changingProperties.m_properties.set(CSSPropertyOffsetDistance);
        if (first.offsetPosition != second.offsetPosition)
            changingProperties.m_properties.set(CSSPropertyOffsetPosition);
        if (first.offsetAnchor != second.offsetAnchor)
            changingProperties.m_properties.set(CSSPropertyOffsetAnchor);
        if (first.offsetRotate != second.offsetRotate)
            changingProperties.m_properties.set(CSSPropertyOffsetRotate);
        if (first.textDecorationThickness != second.textDecorationThickness)
            changingProperties.m_properties.set(CSSPropertyTextDecorationThickness);
        if (first.touchActions != second.touchActions)
            changingProperties.m_properties.set(CSSPropertyTouchAction);
        if (first.marginTrim != second.marginTrim)
            changingProperties.m_properties.set(CSSPropertyMarginTrim);
        if (first.scrollbarGutter != second.scrollbarGutter)
            changingProperties.m_properties.set(CSSPropertyScrollbarGutter);
        if (first.scrollbarWidth != second.scrollbarWidth)
            changingProperties.m_properties.set(CSSPropertyScrollbarWidth);
        if (first.transformStyle3D != second.transformStyle3D)
            changingProperties.m_properties.set(CSSPropertyTransformStyle);
        if (first.backfaceVisibility != second.backfaceVisibility)
            changingProperties.m_properties.set(CSSPropertyBackfaceVisibility);
        if (first.useSmoothScrolling != second.useSmoothScrolling)
            changingProperties.m_properties.set(CSSPropertyScrollBehavior);
        if (first.textDecorationStyle != second.textDecorationStyle)
            changingProperties.m_properties.set(CSSPropertyTextDecorationStyle);
        if (first.textGroupAlign != second.textGroupAlign)
            changingProperties.m_properties.set(CSSPropertyTextGroupAlign);
        if (first.effectiveBlendMode != second.effectiveBlendMode)
            changingProperties.m_properties.set(CSSPropertyMixBlendMode);
        if (first.isolation != second.isolation)
            changingProperties.m_properties.set(CSSPropertyIsolation);
        if (first.breakAfter != second.breakAfter)
            changingProperties.m_properties.set(CSSPropertyBreakAfter);
        if (first.breakBefore != second.breakBefore)
            changingProperties.m_properties.set(CSSPropertyBreakBefore);
        if (first.breakInside != second.breakInside)
            changingProperties.m_properties.set(CSSPropertyBreakInside);
        if (first.textBoxTrim != second.textBoxTrim)
            changingProperties.m_properties.set(CSSPropertyTextBoxTrim);
        if (first.overflowAnchor != second.overflowAnchor)
            changingProperties.m_properties.set(CSSPropertyOverflowAnchor);
        if (first.hasClip != second.hasClip)
            changingProperties.m_properties.set(CSSPropertyClip);
        if (first.viewTransitionClasses != second.viewTransitionClasses)
            changingProperties.m_properties.set(CSSPropertyViewTransitionClass);
        if (first.viewTransitionName != second.viewTransitionName)
            changingProperties.m_properties.set(CSSPropertyViewTransitionName);
        if (first.contentVisibility != second.contentVisibility)
            changingProperties.m_properties.set(CSSPropertyContentVisibility);
        if (first.anchorNames != second.anchorNames)
            changingProperties.m_properties.set(CSSPropertyAnchorName);
        if (first.positionAnchor != second.positionAnchor)
            changingProperties.m_properties.set(CSSPropertyPositionAnchor);
        if (first.scrollSnapAlign != second.scrollSnapAlign)
            changingProperties.m_properties.set(CSSPropertyScrollSnapAlign);
        if (first.scrollSnapStop != second.scrollSnapStop)
            changingProperties.m_properties.set(CSSPropertyScrollSnapStop);
        if (first.scrollSnapType != second.scrollSnapType)
            changingProperties.m_properties.set(CSSPropertyScrollSnapType);
        if (first.textBoxEdge != second.textBoxEdge)
            changingProperties.m_properties.set(CSSPropertyTextBoxEdge);
        if (first.maxLines != second.maxLines)
            changingProperties.m_properties.set(CSSPropertyMaxLines);
        if (first.overflowContinue != second.overflowContinue)
            changingProperties.m_properties.set(CSSPropertyContinue);

        // Non animated styles are followings.
        // customProperties
        // customPaintWatchedProperties
        // zoom
        // contain
        // containerNames
        // scrollMargin
        // scrollPadding
        // lineClamp
        // willChange
        // marquee
        // boxReflect
        // pageSize
        // pageSizeType
        // overscrollBehaviorX
        // overscrollBehaviorY
        // applePayButtonStyle
        // applePayButtonType
        // inputSecurity
        // containerType
        // transformStyleForcedToFlat
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaInheritedData = [&](auto& first, auto& second) {
        if (first.lineHeight != second.lineHeight)
            changingProperties.m_properties.set(CSSPropertyLineHeight);

#if ENABLE(TEXT_AUTOSIZING)
        if (first.specifiedLineHeight != second.specifiedLineHeight)
            changingProperties.m_properties.set(CSSPropertyLineHeight);
#endif

        if (first.fontCascade != second.fontCascade) {
            changingProperties.m_properties.set(CSSPropertyWordSpacing);
            changingProperties.m_properties.set(CSSPropertyLetterSpacing);
            changingProperties.m_properties.set(CSSPropertyTextRendering);
            changingProperties.m_properties.set(CSSPropertyTextSpacingTrim);
            changingProperties.m_properties.set(CSSPropertyTextAutospace);
            changingProperties.m_properties.set(CSSPropertyFontStyle);
#if ENABLE(VARIATION_FONTS)
            changingProperties.m_properties.set(CSSPropertyFontOpticalSizing);
            changingProperties.m_properties.set(CSSPropertyFontVariationSettings);
#endif
            changingProperties.m_properties.set(CSSPropertyFontWeight);
            changingProperties.m_properties.set(CSSPropertyFontSizeAdjust);
            changingProperties.m_properties.set(CSSPropertyFontFamily);
            changingProperties.m_properties.set(CSSPropertyFontFeatureSettings);
            changingProperties.m_properties.set(CSSPropertyFontVariantEastAsian);
            changingProperties.m_properties.set(CSSPropertyFontVariantLigatures);
            changingProperties.m_properties.set(CSSPropertyFontVariantNumeric);
            changingProperties.m_properties.set(CSSPropertyFontSize);
            changingProperties.m_properties.set(CSSPropertyFontStretch);
            changingProperties.m_properties.set(CSSPropertyFontPalette);
            changingProperties.m_properties.set(CSSPropertyFontKerning);
            changingProperties.m_properties.set(CSSPropertyFontSynthesisWeight);
            changingProperties.m_properties.set(CSSPropertyFontSynthesisStyle);
            changingProperties.m_properties.set(CSSPropertyFontSynthesisSmallCaps);
            changingProperties.m_properties.set(CSSPropertyFontVariantAlternates);
            changingProperties.m_properties.set(CSSPropertyFontVariantPosition);
            changingProperties.m_properties.set(CSSPropertyFontVariantCaps);
            changingProperties.m_properties.set(CSSPropertyFontVariantEmoji);
        }

        if (first.horizontalBorderSpacing != second.horizontalBorderSpacing)
            changingProperties.m_properties.set(CSSPropertyWebkitBorderHorizontalSpacing);

        if (first.verticalBorderSpacing != second.verticalBorderSpacing)
            changingProperties.m_properties.set(CSSPropertyWebkitBorderVerticalSpacing);

        if (first.color != second.color || first.visitedLinkColor != second.visitedLinkColor)
            changingProperties.m_properties.set(CSSPropertyColor);
    };

    auto conservativelyCollectChangedAnimatablePropertiesViaRareInheritedData = [&](auto& first, auto& second) {
        if (first.textStrokeColor != second.textStrokeColor || first.visitedLinkTextStrokeColor != second.visitedLinkTextStrokeColor)
            changingProperties.m_properties.set(CSSPropertyWebkitTextStrokeColor);
        if (first.textFillColor != second.textFillColor || first.visitedLinkTextFillColor != second.visitedLinkTextFillColor)
            changingProperties.m_properties.set(CSSPropertyWebkitTextFillColor);
        if (first.textEmphasisColor != second.textEmphasisColor || first.visitedLinkTextEmphasisColor != second.visitedLinkTextEmphasisColor)
            changingProperties.m_properties.set(CSSPropertyTextEmphasisColor);
        if (first.caretColor != second.caretColor || first.visitedLinkCaretColor != second.visitedLinkCaretColor || first.hasAutoCaretColor != second.hasAutoCaretColor || first.hasVisitedLinkAutoCaretColor != second.hasVisitedLinkAutoCaretColor)
            changingProperties.m_properties.set(CSSPropertyCaretColor);
        if (first.accentColor != second.accentColor || first.hasAutoAccentColor != second.hasAutoAccentColor)
            changingProperties.m_properties.set(CSSPropertyAccentColor);
        if (!arePointingToEqualData(first.textShadow, second.textShadow))
            changingProperties.m_properties.set(CSSPropertyTextShadow);
        if (first.indent != second.indent || first.textIndentLine != second.textIndentLine || first.textIndentType != second.textIndentType)
            changingProperties.m_properties.set(CSSPropertyTextIndent);
        if (first.textUnderlineOffset != second.textUnderlineOffset)
            changingProperties.m_properties.set(CSSPropertyTextUnderlineOffset);
        if (first.wordSpacing != second.wordSpacing)
            changingProperties.m_properties.set(CSSPropertyWordSpacing);
        if (first.miterLimit != second.miterLimit)
            changingProperties.m_properties.set(CSSPropertyStrokeMiterlimit);
        if (first.widows != second.widows || first.hasAutoWidows != second.hasAutoWidows)
            changingProperties.m_properties.set(CSSPropertyWidows);
        if (first.orphans != second.orphans || first.hasAutoOrphans != second.hasAutoOrphans)
            changingProperties.m_properties.set(CSSPropertyOrphans);
        if (first.wordBreak != second.wordBreak)
            changingProperties.m_properties.set(CSSPropertyWordBreak);
        if (first.overflowWrap != second.overflowWrap)
            changingProperties.m_properties.set(CSSPropertyOverflowWrap);
        if (first.lineBreak != second.lineBreak)
            changingProperties.m_properties.set(CSSPropertyLineBreak);
        if (first.hangingPunctuation != second.hangingPunctuation)
            changingProperties.m_properties.set(CSSPropertyHangingPunctuation);
        if (first.hyphens != second.hyphens)
            changingProperties.m_properties.set(CSSPropertyHyphens);
        if (first.textEmphasisPosition != second.textEmphasisPosition)
            changingProperties.m_properties.set(CSSPropertyTextEmphasisPosition);
#if ENABLE(DARK_MODE_CSS)
        if (first.colorScheme != second.colorScheme)
            changingProperties.m_properties.set(CSSPropertyColorScheme);
#endif
        if (first.textEmphasisFill != second.textEmphasisFill || first.textEmphasisMark != second.textEmphasisMark)
            changingProperties.m_properties.set(CSSPropertyTextEmphasisStyle);
        if (!arePointingToEqualData(first.quotes, second.quotes))
            changingProperties.m_properties.set(CSSPropertyQuotes);
        if (first.appleColorFilter != second.appleColorFilter)
            changingProperties.m_properties.set(CSSPropertyAppleColorFilter);
        if (first.tabSize != second.tabSize)
            changingProperties.m_properties.set(CSSPropertyTabSize);
        if (first.imageOrientation != second.imageOrientation)
            changingProperties.m_properties.set(CSSPropertyImageOrientation);
        if (first.imageRendering != second.imageRendering)
            changingProperties.m_properties.set(CSSPropertyImageRendering);
        if (first.textAlignLast != second.textAlignLast)
            changingProperties.m_properties.set(CSSPropertyTextAlignLast);
        if (first.lineFitEdge != second.lineFitEdge)
            changingProperties.m_properties.set(CSSPropertyLineFitEdge);
        if (first.textJustify != second.textJustify)
            changingProperties.m_properties.set(CSSPropertyTextJustify);
        if (first.textDecorationSkipInk != second.textDecorationSkipInk)
            changingProperties.m_properties.set(CSSPropertyTextDecorationSkipInk);
        if (first.textUnderlinePosition != second.textUnderlinePosition)
            changingProperties.m_properties.set(CSSPropertyTextUnderlinePosition);
        if (first.rubyPosition != second.rubyPosition)
            changingProperties.m_properties.set(CSSPropertyRubyPosition);
        if (first.rubyAlign != second.rubyAlign)
            changingProperties.m_properties.set(CSSPropertyRubyAlign);
        if (first.rubyOverhang != second.rubyOverhang)
            changingProperties.m_properties.set(CSSPropertyRubyOverhang);
        if (first.strokeColor != second.strokeColor)
            changingProperties.m_properties.set(CSSPropertyStrokeColor);
        if (first.paintOrder != second.paintOrder)
            changingProperties.m_properties.set(CSSPropertyPaintOrder);
        if (first.capStyle != second.capStyle)
            changingProperties.m_properties.set(CSSPropertyStrokeLinecap);
        if (first.joinStyle != second.joinStyle)
            changingProperties.m_properties.set(CSSPropertyStrokeLinejoin);
        if (first.hasSetStrokeWidth != second.hasSetStrokeWidth || first.strokeWidth != second.strokeWidth)
            changingProperties.m_properties.set(CSSPropertyStrokeWidth);
        if (!arePointingToEqualData(first.listStyleImage, second.listStyleImage))
            changingProperties.m_properties.set(CSSPropertyListStyleImage);
        if (first.scrollbarColor != second.scrollbarColor)
            changingProperties.m_properties.set(CSSPropertyScrollbarColor);
        if (first.listStyleType != second.listStyleType)
            changingProperties.m_properties.set(CSSPropertyListStyleType);
        if (first.hyphenationString != second.hyphenationString)
            changingProperties.m_properties.set(CSSPropertyHyphenateCharacter);
        if (first.blockEllipsis != second.blockEllipsis)
            changingProperties.m_properties.set(CSSPropertyBlockEllipsis);

        // customProperties is handled separately.
        // Non animated styles are followings.
        //
        // textStrokeWidth
        // mathStyle
        // hyphenationLimitBefore
        // hyphenationLimitAfter
        // hyphenationLimitLines
        // tapHighlightColor
        // nbspMode
        // useTouchOverflowScrolling
        // textSizeAdjust
        // userSelect
        // isInSubtreeWithBlendMode
        // usedTouchActions
        // eventListenerRegionTypes
        // effectiveInert
        // usedContentVisibility
        // visitedLinkStrokeColor
        // hasSetStrokeColor
        // usedZoom
        // textSecurity
        // userModify
        // speakAs
        // textCombine
        // textOrientation
        // lineBoxContain
        // touchCalloutEnabled
        // lineGrid
        // textZoom
        // lineSnap
        // lineAlign
        // cursorData
        // textEmphasisCustomMark
    };

    if (m_inheritedFlags != other.m_inheritedFlags)
        conservativelyCollectChangedAnimatablePropertiesViaInheritedFlags(m_inheritedFlags, other.m_inheritedFlags);

    if (m_nonInheritedFlags != other.m_nonInheritedFlags)
        conservativelyCollectChangedAnimatablePropertiesViaNonInheritedFlags(m_nonInheritedFlags, other.m_nonInheritedFlags);

    if (m_nonInheritedData.ptr() != other.m_nonInheritedData.ptr()) {
        if (m_nonInheritedData->boxData.ptr() != other.m_nonInheritedData->boxData.ptr())
            conservativelyCollectChangedAnimatablePropertiesViaNonInheritedBoxData(*m_nonInheritedData->boxData, *other.m_nonInheritedData->boxData);

        if (m_nonInheritedData->backgroundData.ptr() != other.m_nonInheritedData->backgroundData.ptr())
            conservativelyCollectChangedAnimatablePropertiesViaNonInheritedBackgroundData(*m_nonInheritedData->backgroundData, *other.m_nonInheritedData->backgroundData);

        if (m_nonInheritedData->surroundData.ptr() != other.m_nonInheritedData->surroundData.ptr())
            conservativelyCollectChangedAnimatablePropertiesViaNonInheritedSurroundData(*m_nonInheritedData->surroundData, *other.m_nonInheritedData->surroundData);

        if (m_nonInheritedData->miscData.ptr() != other.m_nonInheritedData->miscData.ptr())
            conservativelyCollectChangedAnimatablePropertiesViaNonInheritedMiscData(*m_nonInheritedData->miscData, *other.m_nonInheritedData->miscData);

        if (m_nonInheritedData->rareData.ptr() != other.m_nonInheritedData->rareData.ptr())
            conservativelyCollectChangedAnimatablePropertiesViaNonInheritedRareData(*m_nonInheritedData->rareData, *other.m_nonInheritedData->rareData);
    }

    if (m_rareInheritedData.ptr() != other.m_rareInheritedData.ptr())
        conservativelyCollectChangedAnimatablePropertiesViaRareInheritedData(*m_rareInheritedData, *other.m_rareInheritedData);

    if (m_inheritedData.ptr() != other.m_inheritedData.ptr())
        conservativelyCollectChangedAnimatablePropertiesViaInheritedData(*m_inheritedData, *other.m_inheritedData);

    if (m_svgStyle.ptr() != other.m_svgStyle.ptr())
        m_svgStyle->conservativelyCollectChangedAnimatableProperties(*other.m_svgStyle, changingProperties);
}

void RenderStyle::setClip(Length&& top, Length&& right, Length&& bottom, Length&& left)
{
    auto& data = m_nonInheritedData.access().rareData.access();
    data.clip.top() = WTFMove(top);
    data.clip.right() = WTFMove(right);
    data.clip.bottom() = WTFMove(bottom);
    data.clip.left() = WTFMove(left);
}

void RenderStyle::addCursor(RefPtr<StyleImage>&& image, const std::optional<IntPoint>& hotSpot)
{
    auto& cursorData = m_rareInheritedData.access().cursorData;
    if (!cursorData)
        cursorData = CursorList::create();
    // Point outside the image is how we tell the cursor machinery there is no hot spot, and it should generate one (done in the Cursor class).
    // FIXME: Would it be better to extend the concept of "no hot spot" deeper, into CursorData and beyond, rather than using -1/-1 for it?
    cursorData->append(CursorData(WTFMove(image), hotSpot.value_or(IntPoint { -1, -1 })));
}

void RenderStyle::setCursorList(RefPtr<CursorList>&& list)
{
    m_rareInheritedData.access().cursorData = WTFMove(list);
}

void RenderStyle::setQuotes(RefPtr<QuotesData>&& quotes)
{
    if (arePointingToEqualData(m_rareInheritedData->quotes.get(), quotes.get()))
        return;

    m_rareInheritedData.access().quotes = WTFMove(quotes);
}

void RenderStyle::setWillChange(RefPtr<WillChangeData>&& willChangeData)
{
    if (arePointingToEqualData(m_nonInheritedData->rareData->willChange.get(), willChangeData.get()))
        return;

    m_nonInheritedData.access().rareData.access().willChange = WTFMove(willChangeData);
}

void RenderStyle::setScale(RefPtr<ScaleTransformOperation>&& t)
{
    m_nonInheritedData.access().rareData.access().scale = WTFMove(t);
}

void RenderStyle::setRotate(RefPtr<RotateTransformOperation>&& t)
{
    m_nonInheritedData.access().rareData.access().rotate = WTFMove(t);
}

void RenderStyle::setTranslate(RefPtr<TranslateTransformOperation>&& t)
{
    m_nonInheritedData.access().rareData.access().translate = WTFMove(t);
}

void RenderStyle::clearCursorList()
{
    if (m_rareInheritedData->cursorData)
        m_rareInheritedData.access().cursorData = nullptr;
}

void RenderStyle::clearContent()
{
    if (m_nonInheritedData->miscData->content)
        m_nonInheritedData.access().miscData.access().content = nullptr;
}

static inline ContentData& lastContent(ContentData& firstContent)
{
    auto* lastContent = &firstContent;
    for (auto* content = &firstContent; content; content = content->next())
        lastContent = content;
    return *lastContent;
}

void RenderStyle::setContent(std::unique_ptr<ContentData> contentData, bool add)
{
    auto& data = m_nonInheritedData.access().miscData.access();
    if (add && data.content)
        lastContent(*data.content).setNext(WTFMove(contentData));
    else {
        data.content = WTFMove(contentData);
        auto& altText = data.altText;
        if (!altText.isNull())
            data.content->setAltText(altText);
    }
}

void RenderStyle::setContent(RefPtr<StyleImage>&& image, bool add)
{
    if (!image)
        return;
    setContent(makeUnique<ImageContentData>(image.releaseNonNull()), add);
}

void RenderStyle::setContent(const String& string, bool add)
{
    auto& data = m_nonInheritedData.access().miscData.access();
    if (add && data.content)
        lastContent(*data.content).setNext(makeUnique<TextContentData>(string));
    else {
        data.content = makeUnique<TextContentData>(string);
        auto& altText = data.altText;
        if (!altText.isNull())
            data.content->setAltText(altText);
    }
}

void RenderStyle::setContent(std::unique_ptr<CounterContent> counter, bool add)
{
    if (!counter)
        return;
    setContent(makeUnique<CounterContentData>(WTFMove(counter)), add);
}

void RenderStyle::setContent(QuoteType quote, bool add)
{
    setContent(makeUnique<QuoteContentData>(quote), add);
}

void RenderStyle::setContentAltText(const String& string)
{
    auto& data = m_nonInheritedData.access().miscData.access();
    data.altText = string;
    if (data.content)
        data.content->setAltText(string);
}

const String& RenderStyle::contentAltText() const
{
    return m_nonInheritedData->miscData->altText;
}

void RenderStyle::setHasAttrContent()
{
    setUnique();
    SET_NESTED_VAR(m_nonInheritedData, miscData, hasAttrContent, true);
}

bool RenderStyle::affectedByTransformOrigin() const
{
    if (rotate() && !rotate()->isIdentity())
        return true;

    if (scale() && !scale()->isIdentity())
        return true;

    if (transform().affectedByTransformOrigin())
        return true;

    if (offsetPath())
        return true;

    return false;
}

FloatPoint RenderStyle::computePerspectiveOrigin(const FloatRect& boundingBox) const
{
    return boundingBox.location() + floatPointForLengthPoint(perspectiveOrigin(), boundingBox.size());
}

void RenderStyle::applyPerspective(TransformationMatrix& transform, const FloatPoint& originTranslate) const
{
    // https://www.w3.org/TR/css-transforms-2/#perspective
    // The perspective matrix is computed as follows:
    // 1. Start with the identity matrix.

    // 2. Translate by the computed X and Y values of perspective-origin
    transform.translate(originTranslate.x(), originTranslate.y());

    // 3. Multiply by the matrix that would be obtained from the perspective() transform function, where the length is provided by the value of the perspective property
    transform.applyPerspective(usedPerspective());

    // 4. Translate by the negated computed X and Y values of perspective-origin
    transform.translate(-originTranslate.x(), -originTranslate.y());
}

FloatPoint3D RenderStyle::computeTransformOrigin(const FloatRect& boundingBox) const
{
    FloatPoint3D originTranslate;
    originTranslate.setXY(boundingBox.location() + floatPointForLengthPoint(transformOriginXY(), boundingBox.size()));
    originTranslate.setZ(transformOriginZ());
    return originTranslate;
}

void RenderStyle::applyTransformOrigin(TransformationMatrix& transform, const FloatPoint3D& originTranslate) const
{
    if (!originTranslate.isZero())
        transform.translate3d(originTranslate.x(), originTranslate.y(), originTranslate.z());
}

void RenderStyle::unapplyTransformOrigin(TransformationMatrix& transform, const FloatPoint3D& originTranslate) const
{
    if (!originTranslate.isZero())
        transform.translate3d(-originTranslate.x(), -originTranslate.y(), -originTranslate.z());
}

void RenderStyle::applyTransform(TransformationMatrix& transform, const TransformOperationData& transformData, OptionSet<RenderStyle::TransformOperationOption> options) const
{
    if (!options.contains(RenderStyle::TransformOperationOption::TransformOrigin) || !affectedByTransformOrigin()) {
        applyCSSTransform(transform, transformData, options);
        return;
    }

    auto originTranslate = computeTransformOrigin(transformData.boundingBox);
    applyTransformOrigin(transform, originTranslate);
    applyCSSTransform(transform, transformData, options);
    unapplyTransformOrigin(transform, originTranslate);
}

void RenderStyle::applyTransform(TransformationMatrix& transform, const TransformOperationData& transformData) const
{
    applyTransform(transform, transformData, allTransformOperations());
}

void RenderStyle::applyCSSTransform(TransformationMatrix& transform, const TransformOperationData& operationData, OptionSet<RenderStyle::TransformOperationOption> options) const
{
    // https://www.w3.org/TR/css-transforms-2/#ctm
    // The transformation matrix is computed from the transform, transform-origin, translate, rotate, scale, and offset properties as follows:
    // 1. Start with the identity matrix.

    // 2. Translate by the computed X, Y, and Z values of transform-origin.
    // (implemented in applyTransformOrigin)
    auto& boundingBox = operationData.boundingBox;

    // 3. Translate by the computed X, Y, and Z values of translate.
    if (options.contains(RenderStyle::TransformOperationOption::Translate)) {
        if (auto* translate = this->translate())
            translate->apply(transform, boundingBox.size());
    }

    // 4. Rotate by the computed <angle> about the specified axis of rotate.
    if (options.contains(RenderStyle::TransformOperationOption::Rotate)) {
        if (auto* rotate = this->rotate())
            rotate->apply(transform, boundingBox.size());
    }

    // 5. Scale by the computed X, Y, and Z values of scale.
    if (options.contains(RenderStyle::TransformOperationOption::Scale)) {
        if (auto* scale = this->scale())
            scale->apply(transform, boundingBox.size());
    }

    // 6. Translate and rotate by the transform specified by offset.
    if (options.contains(RenderStyle::TransformOperationOption::Offset))
        MotionPath::applyMotionPathTransform(*this, operationData, transform);

    // 7. Multiply by each of the transform functions in transform from left to right.
    this->transform().apply(transform, boundingBox.size());

    // 8. Translate by the negated computed X, Y and Z values of transform-origin.
    // (implemented in unapplyTransformOrigin)
}

void RenderStyle::setPageScaleTransform(float scale)
{
    if (scale == 1)
        return;

    setTransform(TransformOperations { ScaleTransformOperation::create(scale, scale, TransformOperation::Type::Scale) });
    setTransformOriginX(Length(0, LengthType::Fixed));
    setTransformOriginY(Length(0, LengthType::Fixed));
}

void RenderStyle::setTextShadow(std::unique_ptr<ShadowData> shadowData, bool add)
{
    ASSERT(!shadowData || (shadowData->spread().isZero() && shadowData->style() == ShadowStyle::Normal));

    auto& rareData = m_rareInheritedData.access();
    if (!add) {
        rareData.textShadow = WTFMove(shadowData);
        return;
    }

    shadowData->setNext(WTFMove(rareData.textShadow));
    rareData.textShadow = WTFMove(shadowData);
}

void RenderStyle::setBoxShadow(std::unique_ptr<ShadowData> shadowData, bool add)
{
    auto& rareData = m_nonInheritedData.access().miscData.access();
    if (!add) {
        rareData.boxShadow = WTFMove(shadowData);
        return;
    }

    shadowData->setNext(WTFMove(rareData.boxShadow));
    rareData.boxShadow = WTFMove(shadowData);
}

static RoundedRect::Radii calcRadiiFor(const BorderData::Radii& radii, const LayoutSize& size)
{
    return {
        sizeForLengthSize(radii.topLeft, size),
        sizeForLengthSize(radii.topRight, size),
        sizeForLengthSize(radii.bottomLeft, size),
        sizeForLengthSize(radii.bottomRight, size)
    };
}

StyleImage* RenderStyle::listStyleImage() const
{
    return m_rareInheritedData->listStyleImage.get();
}

void RenderStyle::setListStyleImage(RefPtr<StyleImage>&& v)
{
    if (m_rareInheritedData->listStyleImage != v)
        m_rareInheritedData.access().listStyleImage = WTFMove(v);
}

const Color& RenderStyle::color() const
{
    return m_inheritedData->color;
}

const Color& RenderStyle::visitedLinkColor() const
{
    return m_inheritedData->visitedLinkColor;
}

void RenderStyle::setColor(const Color& v)
{
    SET_VAR(m_inheritedData, color, v);
}

void RenderStyle::setVisitedLinkColor(const Color& v)
{
    SET_VAR(m_inheritedData, visitedLinkColor, v);
}

float RenderStyle::horizontalBorderSpacing() const
{
    return m_inheritedData->horizontalBorderSpacing;
}

float RenderStyle::verticalBorderSpacing() const
{
    return m_inheritedData->verticalBorderSpacing;
}

void RenderStyle::setHorizontalBorderSpacing(float v)
{
    SET_VAR(m_inheritedData, horizontalBorderSpacing, v);
}

void RenderStyle::setVerticalBorderSpacing(float v)
{
    SET_VAR(m_inheritedData, verticalBorderSpacing, v);
}

RoundedRect RenderStyle::getRoundedInnerBorderFor(const LayoutRect& borderRect, bool includeLogicalLeftEdge, bool includeLogicalRightEdge) const
{
    bool horizontal = isHorizontalWritingMode();
    LayoutUnit leftWidth { (!horizontal || includeLogicalLeftEdge) ? borderLeftWidth() : 0 };
    LayoutUnit rightWidth { (!horizontal || includeLogicalRightEdge) ? borderRightWidth() : 0 };
    LayoutUnit topWidth { (horizontal || includeLogicalLeftEdge) ? borderTopWidth() : 0 };
    LayoutUnit bottomWidth { (horizontal || includeLogicalRightEdge) ? borderBottomWidth() : 0 };
    return getRoundedInnerBorderFor(borderRect, topWidth, bottomWidth, leftWidth, rightWidth, includeLogicalLeftEdge, includeLogicalRightEdge);
}

RoundedRect RenderStyle::getRoundedInnerBorderFor(const LayoutRect& borderRect, LayoutUnit topWidth, LayoutUnit bottomWidth,
    LayoutUnit leftWidth, LayoutUnit rightWidth, bool includeLogicalLeftEdge, bool includeLogicalRightEdge) const
{
    auto radii = hasBorderRadius() ? std::make_optional(m_nonInheritedData->surroundData->border.m_radii) : std::nullopt;
    return getRoundedInnerBorderFor(borderRect, topWidth, bottomWidth, leftWidth, rightWidth, radii, isHorizontalWritingMode(), includeLogicalLeftEdge, includeLogicalRightEdge);
}

RoundedRect RenderStyle::getRoundedInnerBorderFor(const LayoutRect& borderRect, LayoutUnit topWidth, LayoutUnit bottomWidth,
    LayoutUnit leftWidth, LayoutUnit rightWidth, std::optional<BorderData::Radii> radii, bool isHorizontalWritingMode, bool includeLogicalLeftEdge, bool includeLogicalRightEdge)
{
    auto width = std::max(0_lu, borderRect.width() - leftWidth - rightWidth);
    auto height = std::max(0_lu, borderRect.height() - topWidth - bottomWidth);
    auto roundedRect = RoundedRect {
        borderRect.x() + leftWidth,
        borderRect.y() + topWidth,
        width,
        height
    };
    if (radii) {
        auto adjustedRadii = calcRadiiFor(*radii, borderRect.size());
        adjustedRadii.scale(calcBorderRadiiConstraintScaleFor(borderRect, adjustedRadii));
        adjustedRadii.shrink(topWidth, bottomWidth, leftWidth, rightWidth);
        roundedRect.includeLogicalEdges(adjustedRadii, isHorizontalWritingMode, includeLogicalLeftEdge, includeLogicalRightEdge);
    }
    if (!roundedRect.isRenderable())
        roundedRect.adjustRadii();
    return roundedRect;
}

static bool allLayersAreFixed(const FillLayer& layers)
{
    for (auto* layer = &layers; layer; layer = layer->next()) {
        if (!(layer->image() && layer->attachment() == FillAttachment::FixedBackground))
            return false;
    }
    return true;
}

bool RenderStyle::hasEntirelyFixedBackground() const
{
    return allLayersAreFixed(backgroundLayers());
}

const CounterDirectiveMap& RenderStyle::counterDirectives() const
{
    return m_nonInheritedData->rareData->counterDirectives;
}

CounterDirectiveMap& RenderStyle::accessCounterDirectives()
{
    return m_nonInheritedData.access().rareData.access().counterDirectives;
}

const AtomString& RenderStyle::hyphenString() const
{
    ASSERT(hyphens() != Hyphens::None);

    auto& hyphenationString = m_rareInheritedData->hyphenationString;
    if (!hyphenationString.isNull())
        return hyphenationString;

    // FIXME: This should depend on locale.
    static MainThreadNeverDestroyed<const AtomString> hyphenMinusString(span(hyphenMinus));
    static MainThreadNeverDestroyed<const AtomString> hyphenString(span(hyphen));
    return fontCascade().primaryFont().glyphForCharacter(hyphen) ? hyphenString : hyphenMinusString;
}

const AtomString& RenderStyle::textEmphasisMarkString() const
{
    switch (textEmphasisMark()) {
    case TextEmphasisMark::None:
        return nullAtom();
    case TextEmphasisMark::Custom:
        return textEmphasisCustomMark();
    case TextEmphasisMark::Dot: {
        static MainThreadNeverDestroyed<const AtomString> filledDotString(span(bullet));
        static MainThreadNeverDestroyed<const AtomString> openDotString(span(whiteBullet));
        return textEmphasisFill() == TextEmphasisFill::Filled ? filledDotString : openDotString;
    }
    case TextEmphasisMark::Circle: {
        static MainThreadNeverDestroyed<const AtomString> filledCircleString(span(blackCircle));
        static MainThreadNeverDestroyed<const AtomString> openCircleString(span(whiteCircle));
        return textEmphasisFill() == TextEmphasisFill::Filled ? filledCircleString : openCircleString;
    }
    case TextEmphasisMark::DoubleCircle: {
        static MainThreadNeverDestroyed<const AtomString> filledDoubleCircleString(span(fisheye));
        static MainThreadNeverDestroyed<const AtomString> openDoubleCircleString(span(bullseye));
        return textEmphasisFill() == TextEmphasisFill::Filled ? filledDoubleCircleString : openDoubleCircleString;
    }
    case TextEmphasisMark::Triangle: {
        static MainThreadNeverDestroyed<const AtomString> filledTriangleString(span(blackUpPointingTriangle));
        static MainThreadNeverDestroyed<const AtomString> openTriangleString(span(whiteUpPointingTriangle));
        return textEmphasisFill() == TextEmphasisFill::Filled ? filledTriangleString : openTriangleString;
    }
    case TextEmphasisMark::Sesame: {
        static MainThreadNeverDestroyed<const AtomString> filledSesameString(span(sesameDot));
        static MainThreadNeverDestroyed<const AtomString> openSesameString(span(whiteSesameDot));
        return textEmphasisFill() == TextEmphasisFill::Filled ? filledSesameString : openSesameString;
    }
    case TextEmphasisMark::Auto:
        ASSERT_NOT_REACHED();
        return nullAtom();
    }

    ASSERT_NOT_REACHED();
    return nullAtom();
}

void RenderStyle::adjustAnimations()
{
    auto* animationList = m_nonInheritedData->miscData->animations.get();
    if (!animationList)
        return;

    // Get rid of empty animations and anything beyond them
    for (size_t i = 0, size = animationList->size(); i < size; ++i) {
        if (animationList->animation(i).isEmpty()) {
            animationList->resize(i);
            break;
        }
    }

    if (animationList->isEmpty()) {
        clearAnimations();
        return;
    }

    // Repeat patterns into layers that don't have some properties set.
    animationList->fillUnsetProperties();
}

void RenderStyle::adjustTransitions()
{
    auto* transitionList = m_nonInheritedData->miscData->transitions.get();
    if (!transitionList)
        return;

    // Get rid of empty transitions and anything beyond them
    for (size_t i = 0, size = transitionList->size(); i < size; ++i) {
        if (transitionList->animation(i).isEmpty()) {
            transitionList->resize(i);
            break;
        }
    }

    if (transitionList->isEmpty()) {
        clearTransitions();
        return;
    }

    // Repeat patterns into layers that don't have some properties set.
    transitionList->fillUnsetProperties();
}

AnimationList& RenderStyle::ensureAnimations()
{
    auto& animations = m_nonInheritedData.access().miscData.access().animations;
    if (!animations)
        animations = AnimationList::create();
    return *animations;
}

AnimationList& RenderStyle::ensureTransitions()
{
    auto& transitions = m_nonInheritedData.access().miscData.access().transitions;
    if (!transitions)
        transitions = AnimationList::create();
    return *transitions;
}

const FontCascade& RenderStyle::fontCascade() const
{
    return m_inheritedData->fontCascade;
}

const FontMetrics& RenderStyle::metricsOfPrimaryFont() const
{
    return m_inheritedData->fontCascade.metricsOfPrimaryFont();
}

const FontCascadeDescription& RenderStyle::fontDescription() const
{
    return m_inheritedData->fontCascade.fontDescription();
}

float RenderStyle::specifiedFontSize() const
{
    return fontDescription().specifiedSize();
}

float RenderStyle::computedFontSize() const
{
    return fontDescription().computedSize();
}

const Length& RenderStyle::computedLetterSpacing() const
{
    return fontCascade().computedLetterSpacing();
}

const Length& RenderStyle::computedWordSpacing() const
{
    return fontCascade().computedWordSpacing();
}

TextSpacingTrim RenderStyle::textSpacingTrim() const
{
    return fontDescription().textSpacingTrim();
}

TextAutospace RenderStyle::textAutospace() const
{
    return fontDescription().textAutospace();
}

bool RenderStyle::setFontDescription(FontCascadeDescription&& description)
{
    if (fontDescription() == description)
        return false;
    auto& cascade = m_inheritedData.access().fontCascade;
    cascade = { WTFMove(description), cascade };
    return true;
}

const Length& RenderStyle::specifiedLineHeight() const
{
#if ENABLE(TEXT_AUTOSIZING)
    return m_inheritedData->specifiedLineHeight;
#else
    return m_inheritedData->lineHeight;
#endif
}

#if ENABLE(TEXT_AUTOSIZING)

void RenderStyle::setSpecifiedLineHeight(Length&& height)
{
    SET_VAR(m_inheritedData, specifiedLineHeight, WTFMove(height));
}

#endif

const Length& RenderStyle::lineHeight() const
{
    return m_inheritedData->lineHeight;
}

void RenderStyle::setLineHeight(Length&& height)
{
    SET_VAR(m_inheritedData, lineHeight, WTFMove(height));
}

float RenderStyle::computedLineHeight() const
{
    return computeLineHeight(lineHeight());
}

float RenderStyle::computeLineHeight(const Length& lineHeightLength) const
{
    if (lineHeightLength.isNormal())
        return metricsOfPrimaryFont().lineSpacing();

    if (lineHeightLength.isPercentOrCalculated())
        return minimumValueForLength(lineHeightLength, computedFontSize()).toFloat();

    return lineHeightLength.value();
}

// FIXME: Remove this after all old calls to whiteSpace() are replaced with appropriate
// calls to whiteSpaceCollapse() and textWrapMode().
WhiteSpace RenderStyle::whiteSpace() const
{
    auto whiteSpaceCollapse = static_cast<WhiteSpaceCollapse>(m_inheritedFlags.whiteSpaceCollapse);
    auto textWrapMode = static_cast<TextWrapMode>(m_inheritedFlags.textWrapMode);
    if (whiteSpaceCollapse == WhiteSpaceCollapse::BreakSpaces && textWrapMode == TextWrapMode::Wrap)
        return WhiteSpace::BreakSpaces;
    if (whiteSpaceCollapse == WhiteSpaceCollapse::Collapse && textWrapMode == TextWrapMode::Wrap)
        return WhiteSpace::Normal;
    if (whiteSpaceCollapse == WhiteSpaceCollapse::Collapse && textWrapMode == TextWrapMode::NoWrap)
        return WhiteSpace::NoWrap;
    if (whiteSpaceCollapse == WhiteSpaceCollapse::Preserve && textWrapMode == TextWrapMode::NoWrap)
        return WhiteSpace::Pre;
    if (whiteSpaceCollapse == WhiteSpaceCollapse::PreserveBreaks && textWrapMode == TextWrapMode::Wrap)
        return WhiteSpace::PreLine;
    if (whiteSpaceCollapse == WhiteSpaceCollapse::Preserve && textWrapMode == TextWrapMode::Wrap)
        return WhiteSpace::PreWrap;

    // Reachable for combinations that can't be represented with the white-space syntax.
    // Do nothing for now since this is a temporary function.
    return WhiteSpace::Normal;
}

void RenderStyle::setLetterSpacing(Length&& spacing)
{
    if (fontCascade().computedLetterSpacing() == spacing)
        return;

    bool oldShouldDisableLigatures = fontDescription().shouldDisableLigaturesForSpacing();
    m_inheritedData.access().fontCascade.setLetterSpacing(WTFMove(spacing));

    // Switching letter-spacing between zero and non-zero requires updating fonts (to enable/disable ligatures)
    bool shouldDisableLigatures = fontCascade().letterSpacing();
    if (oldShouldDisableLigatures != shouldDisableLigatures) {
        auto* selector = fontCascade().fontSelector();
        auto description = fontDescription();
        description.setShouldDisableLigaturesForSpacing(fontCascade().letterSpacing());
        setFontDescription(WTFMove(description));
        fontCascade().update(selector);
    }
}

void RenderStyle::setWordSpacing(Length&& spacing)
{
    ASSERT(LengthType::Normal != spacing); // should have converted to 0 already
    if (fontCascade().computedWordSpacing() == spacing)
        return;

    m_inheritedData.access().fontCascade.setWordSpacing(WTFMove(spacing));
}

void RenderStyle::setTextSpacingTrim(TextSpacingTrim value)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setTextSpacingTrim(value);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setTextAutospace(TextAutospace value)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setTextAutospace(value);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontSize(float size)
{
    // size must be specifiedSize if Text Autosizing is enabled, but computedSize if text
    // zoom is enabled (if neither is enabled it's irrelevant as they're probably the same).

    ASSERT(std::isfinite(size));
    if (!std::isfinite(size) || size < 0)
        size = 0;
    else
        size = std::min(maximumAllowedFontSize, size);

    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setSpecifiedSize(size);
    description.setComputedSize(size);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontSizeAdjust(FontSizeAdjust sizeAdjust)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setFontSizeAdjust(sizeAdjust);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontOpticalSizing(FontOpticalSizing opticalSizing)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setOpticalSizing(opticalSizing);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontVariationSettings(FontVariationSettings settings)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setVariationSettings(WTFMove(settings));

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontWeight(FontSelectionValue value)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setWeight(value);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontStretch(FontSelectionValue value)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setStretch(value);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontItalic(std::optional<FontSelectionValue> value)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setItalic(value);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::setFontPalette(const FontPalette& value)
{
    auto selector = fontCascade().fontSelector();
    auto description = fontDescription();
    description.setFontPalette(value);

    setFontDescription(WTFMove(description));
    fontCascade().update(selector);
}

void RenderStyle::getShadowHorizontalExtent(const ShadowData* shadow, LayoutUnit &left, LayoutUnit &right)
{
    left = 0;
    right = 0;

    for ( ; shadow; shadow = shadow->next()) {
        if (shadow->style() == ShadowStyle::Inset)
            continue;

        auto extentAndSpread = shadow->paintingExtent() + LayoutUnit(shadow->spread().value());
        left = std::min<LayoutUnit>(left, LayoutUnit(shadow->x().value()) - extentAndSpread);
        right = std::max<LayoutUnit>(right, LayoutUnit(shadow->x().value()) + extentAndSpread);
    }
}

void RenderStyle::getShadowVerticalExtent(const ShadowData* shadow, LayoutUnit &top, LayoutUnit &bottom)
{
    top = 0;
    bottom = 0;

    for ( ; shadow; shadow = shadow->next()) {
        if (shadow->style() == ShadowStyle::Inset)
            continue;

        auto extentAndSpread = shadow->paintingExtent() + LayoutUnit(shadow->spread().value());
        top = std::min<LayoutUnit>(top, LayoutUnit(shadow->y().intValue()) - extentAndSpread);
        bottom = std::max<LayoutUnit>(bottom, LayoutUnit(shadow->y().intValue()) + extentAndSpread);
    }
}

StyleColor RenderStyle::unresolvedColorForProperty(CSSPropertyID colorProperty, bool visitedLink) const
{
    switch (colorProperty) {
    case CSSPropertyAccentColor:
        return accentColor();
    case CSSPropertyColor:
        return visitedLink ? visitedLinkColor() : color();
    case CSSPropertyBackgroundColor:
        return visitedLink ? visitedLinkBackgroundColor() : backgroundColor();
    case CSSPropertyBorderBottomColor:
        return visitedLink ? visitedLinkBorderBottomColor() : borderBottomColor();
    case CSSPropertyBorderLeftColor:
        return visitedLink ? visitedLinkBorderLeftColor() : borderLeftColor();
    case CSSPropertyBorderRightColor:
        return visitedLink ? visitedLinkBorderRightColor() : borderRightColor();
    case CSSPropertyBorderTopColor:
        return visitedLink ? visitedLinkBorderTopColor() : borderTopColor();
    case CSSPropertyFill:
        return fillPaintColor();
    case CSSPropertyFloodColor:
        return floodColor();
    case CSSPropertyLightingColor:
        return lightingColor();
    case CSSPropertyOutlineColor:
        return visitedLink ? visitedLinkOutlineColor() : outlineColor();
    case CSSPropertyStopColor:
        return stopColor();
    case CSSPropertyStroke:
        return strokePaintColor();
    case CSSPropertyStrokeColor:
        return visitedLink ? visitedLinkStrokeColor() : strokeColor();
    case CSSPropertyBorderBlockEndColor:
    case CSSPropertyBorderBlockStartColor:
    case CSSPropertyBorderInlineEndColor:
    case CSSPropertyBorderInlineStartColor:
        return unresolvedColorForProperty(CSSProperty::resolveDirectionAwareProperty(colorProperty, direction(), writingMode()));
    case CSSPropertyColumnRuleColor:
        return visitedLink ? visitedLinkColumnRuleColor() : columnRuleColor();
    case CSSPropertyTextEmphasisColor:
        return visitedLink ? visitedLinkTextEmphasisColor() : textEmphasisColor();
    case CSSPropertyWebkitTextFillColor:
        return visitedLink ? visitedLinkTextFillColor() : textFillColor();
    case CSSPropertyWebkitTextStrokeColor:
        return visitedLink ? visitedLinkTextStrokeColor() : textStrokeColor();
    case CSSPropertyTextDecorationColor:
        return visitedLink ? visitedLinkTextDecorationColor() : textDecorationColor();
    case CSSPropertyCaretColor:
        return visitedLink ? visitedLinkCaretColor() : caretColor();
    default:
        ASSERT_NOT_REACHED();
        break;
    }

    return { };
}

Color RenderStyle::colorResolvingCurrentColor(CSSPropertyID colorProperty, bool visitedLink) const
{
    auto result = unresolvedColorForProperty(colorProperty, visitedLink);

    if (result.isCurrentColor()) {
        if (colorProperty == CSSPropertyTextDecorationColor) {
            if (hasPositiveStrokeWidth()) {
                // Prefer stroke color if possible but not if it's fully transparent.
                auto strokeColor = colorResolvingCurrentColor(usedStrokeColorProperty(), visitedLink);
                if (strokeColor.isVisible())
                    return strokeColor;
            }

            return colorResolvingCurrentColor(CSSPropertyWebkitTextFillColor, visitedLink);
        }

        return visitedLink ? visitedLinkColor() : color();
    }

    return colorResolvingCurrentColor(result, visitedLink);
}

Color RenderStyle::colorResolvingCurrentColor(const StyleColor& color, bool visitedLink) const
{
    return color.resolveColor(visitedLink ? visitedLinkColor() : this->color());
}

Color RenderStyle::visitedDependentColor(CSSPropertyID colorProperty, OptionSet<PaintBehavior> paintBehavior) const
{
    Color unvisitedColor = colorResolvingCurrentColor(colorProperty, false);
    if (insideLink() != InsideLink::InsideVisited)
        return unvisitedColor;

    if (paintBehavior.contains(PaintBehavior::DontShowVisitedLinks))
        return unvisitedColor;

    if (isInSubtreeWithBlendMode())
        return unvisitedColor;

    Color visitedColor = colorResolvingCurrentColor(colorProperty, true);

    // FIXME: Technically someone could explicitly specify the color transparent, but for now we'll just
    // assume that if the background color is transparent that it wasn't set. Note that it's weird that
    // we're returning unvisited info for a visited link, but given our restriction that the alpha values
    // have to match, it makes more sense to return the unvisited background color if specified than it
    // does to return black. This behavior matches what Firefox 4 does as well.
    if (colorProperty == CSSPropertyBackgroundColor && visitedColor == Color::transparentBlack)
        return unvisitedColor;

    // Take the alpha from the unvisited color, but get the RGB values from the visited color.
    return visitedColor.colorWithAlpha(unvisitedColor.alphaAsFloat());
}

Color RenderStyle::visitedDependentColorWithColorFilter(CSSPropertyID colorProperty, OptionSet<PaintBehavior> paintBehavior) const
{
    if (!hasAppleColorFilter())
        return visitedDependentColor(colorProperty, paintBehavior);

    return colorByApplyingColorFilter(visitedDependentColor(colorProperty, paintBehavior));
}

Color RenderStyle::colorByApplyingColorFilter(const Color& color) const
{
    Color transformedColor = color;
    appleColorFilter().transformColor(transformedColor);
    return transformedColor;
}

Color RenderStyle::colorWithColorFilter(const StyleColor& color) const
{
    return colorByApplyingColorFilter(colorResolvingCurrentColor(color));
}

Color RenderStyle::usedAccentColor(OptionSet<StyleColorOptions> styleColorOptions) const
{
    if (hasAutoAccentColor())
        return { };

    auto resolvedAccentColor = colorResolvingCurrentColor(accentColor());

    if (!resolvedAccentColor.isOpaque()) {
        auto computedCanvasColor = RenderTheme::singleton().systemColor(CSSValueCanvas, styleColorOptions);
        resolvedAccentColor = blendSourceOver(computedCanvasColor, resolvedAccentColor);
    }

    if (hasAppleColorFilter())
        return colorByApplyingColorFilter(resolvedAccentColor);

    return resolvedAccentColor;
}

Color RenderStyle::usedScrollbarThumbColor() const
{
    if (!scrollbarColor().has_value())
        return { };

    if (hasAppleColorFilter())
        return colorByApplyingColorFilter(colorResolvingCurrentColor(scrollbarColor().value().thumbColor));

    return colorResolvingCurrentColor(scrollbarColor().value().thumbColor);
}

Color RenderStyle::usedScrollbarTrackColor() const
{
    if (!scrollbarColor().has_value())
        return { };

    if (hasAppleColorFilter())
        return colorByApplyingColorFilter(colorResolvingCurrentColor(scrollbarColor().value().trackColor));

    return colorResolvingCurrentColor(scrollbarColor().value().trackColor);
}

const BorderValue& RenderStyle::borderBefore(const RenderStyle& styleForFlow) const
{
    switch (styleForFlow.blockFlowDirection()) {
    case FlowDirection::TopToBottom:
        return borderTop();
    case FlowDirection::BottomToTop:
        return borderBottom();
    case FlowDirection::LeftToRight:
        return borderLeft();
    case FlowDirection::RightToLeft:
        return borderRight();
    }
    ASSERT_NOT_REACHED();
    return borderTop();
}

const BorderValue& RenderStyle::borderAfter(const RenderStyle& styleForFlow) const
{
    switch (styleForFlow.blockFlowDirection()) {
    case FlowDirection::TopToBottom:
        return borderBottom();
    case FlowDirection::BottomToTop:
        return borderTop();
    case FlowDirection::LeftToRight:
        return borderRight();
    case FlowDirection::RightToLeft:
        return borderLeft();
    }
    ASSERT_NOT_REACHED();
    return borderBottom();
}

const BorderValue& RenderStyle::borderStart(const RenderStyle& styleForFlow) const
{
    if (styleForFlow.isHorizontalWritingMode())
        return styleForFlow.isLeftToRightDirection() ? borderLeft() : borderRight();
    return styleForFlow.isLeftToRightDirection() ? borderTop() : borderBottom();
}

const BorderValue& RenderStyle::borderEnd(const RenderStyle& styleForFlow) const
{
    if (styleForFlow.isHorizontalWritingMode())
        return styleForFlow.isLeftToRightDirection() ? borderRight() : borderLeft();
    return styleForFlow.isLeftToRightDirection() ? borderBottom() : borderTop();
}

float RenderStyle::borderBeforeWidth() const
{
    switch (blockFlowDirection()) {
    case FlowDirection::TopToBottom:
        return borderTopWidth();
    case FlowDirection::BottomToTop:
        return borderBottomWidth();
    case FlowDirection::LeftToRight:
        return borderLeftWidth();
    case FlowDirection::RightToLeft:
        return borderRightWidth();
    }
    ASSERT_NOT_REACHED();
    return borderTopWidth();
}

float RenderStyle::borderAfterWidth() const
{
    switch (blockFlowDirection()) {
    case FlowDirection::TopToBottom:
        return borderBottomWidth();
    case FlowDirection::BottomToTop:
        return borderTopWidth();
    case FlowDirection::LeftToRight:
        return borderRightWidth();
    case FlowDirection::RightToLeft:
        return borderLeftWidth();
    }
    ASSERT_NOT_REACHED();
    return borderBottomWidth();
}

float RenderStyle::borderStartWidth() const
{
    if (isHorizontalWritingMode())
        return isLeftToRightDirection() ? borderLeftWidth() : borderRightWidth();
    return isLeftToRightDirection() ? borderTopWidth() : borderBottomWidth();
}

float RenderStyle::borderEndWidth() const
{
    if (isHorizontalWritingMode())
        return isLeftToRightDirection() ? borderRightWidth() : borderLeftWidth();
    return isLeftToRightDirection() ? borderBottomWidth() : borderTopWidth();
}

void RenderStyle::setMarginStart(Length&& margin)
{
    if (isHorizontalWritingMode()) {
        if (isLeftToRightDirection())
            setMarginLeft(WTFMove(margin));
        else
            setMarginRight(WTFMove(margin));
    } else {
        if (isLeftToRightDirection())
            setMarginTop(WTFMove(margin));
        else
            setMarginBottom(WTFMove(margin));
    }
}

void RenderStyle::setMarginEnd(Length&& margin)
{
    if (isHorizontalWritingMode()) {
        if (isLeftToRightDirection())
            setMarginRight(WTFMove(margin));
        else
            setMarginLeft(WTFMove(margin));
    } else {
        if (isLeftToRightDirection())
            setMarginBottom(WTFMove(margin));
        else
            setMarginTop(WTFMove(margin));
    }
}

void RenderStyle::setMarginBefore(Length&& margin)
{
    if (isHorizontalWritingMode()) {
        if (isFlippedBlocksWritingMode())
            setMarginBottom(WTFMove(margin));
        else
            setMarginTop(WTFMove(margin));
    } else {
        if (isFlippedBlocksWritingMode())
            setMarginRight(WTFMove(margin));
        else
            setMarginLeft(WTFMove(margin));
    }
}

void RenderStyle::setMarginAfter(Length&& margin)
{
    if (isHorizontalWritingMode()) {
        if (isFlippedBlocksWritingMode())
            setMarginTop(WTFMove(margin));
        else
            setMarginBottom(WTFMove(margin));
    } else {
        if (isFlippedBlocksWritingMode())
            setMarginLeft(WTFMove(margin));
        else
            setMarginRight(WTFMove(margin));
    }
}

TextEmphasisMark RenderStyle::textEmphasisMark() const
{
    auto mark = static_cast<TextEmphasisMark>(m_rareInheritedData->textEmphasisMark);
    if (mark != TextEmphasisMark::Auto)
        return mark;
    if (isHorizontalWritingMode())
        return TextEmphasisMark::Dot;
    return TextEmphasisMark::Sesame;
}

#if ENABLE(TOUCH_EVENTS)

StyleColor RenderStyle::initialTapHighlightColor()
{
    return RenderTheme::tapHighlightColor();
}

#endif

LayoutBoxExtent RenderStyle::imageOutsets(const NinePieceImage& image) const
{
    return {
        NinePieceImage::computeOutset(image.outset().top(), LayoutUnit(borderTopWidth())),
        NinePieceImage::computeOutset(image.outset().right(), LayoutUnit(borderRightWidth())),
        NinePieceImage::computeOutset(image.outset().bottom(), LayoutUnit(borderBottomWidth())),
        NinePieceImage::computeOutset(image.outset().left(), LayoutUnit(borderLeftWidth()))
    };
}

std::pair<FontOrientation, NonCJKGlyphOrientation> RenderStyle::fontAndGlyphOrientation()
{
    // FIXME: TextOrientationSideways should map to sideways-left in vertical-lr, which is not supported yet.

    if (typographicMode() == TypographicMode::Horizontal)
        return { FontOrientation::Horizontal, NonCJKGlyphOrientation::Mixed };

    switch (textOrientation()) {
    case TextOrientation::Mixed:
        return { FontOrientation::Vertical, NonCJKGlyphOrientation::Mixed };
    case TextOrientation::Upright:
        return { FontOrientation::Vertical, NonCJKGlyphOrientation::Upright };
    case TextOrientation::Sideways:
        return { FontOrientation::Horizontal, NonCJKGlyphOrientation::Mixed };
    default:
        ASSERT_NOT_REACHED();
        return { FontOrientation::Horizontal, NonCJKGlyphOrientation::Mixed };
    }
}

void RenderStyle::setBorderImageSource(RefPtr<StyleImage>&& image)
{
    if (m_nonInheritedData->surroundData->border.m_image.image() == image.get())
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setImage(WTFMove(image));
}

void RenderStyle::setBorderImageSliceFill(bool fill)
{
    if (m_nonInheritedData->surroundData->border.m_image.fill() == fill)
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setFill(fill);
}

void RenderStyle::setBorderImageSlices(LengthBox&& slices)
{
    if (m_nonInheritedData->surroundData->border.m_image.imageSlices() == slices)
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setImageSlices(WTFMove(slices));
}

void RenderStyle::setBorderImageWidth(LengthBox&& slices)
{
    if (m_nonInheritedData->surroundData->border.m_image.borderSlices() == slices)
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setBorderSlices(WTFMove(slices));
}

void RenderStyle::setBorderImageWidthOverridesBorderWidths(bool overridesBorderWidths)
{
    if (m_nonInheritedData->surroundData->border.m_image.overridesBorderWidths() == overridesBorderWidths)
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setOverridesBorderWidths(overridesBorderWidths);
}

void RenderStyle::setBorderImageOutset(LengthBox&& outset)
{
    if (m_nonInheritedData->surroundData->border.m_image.outset() == outset)
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setOutset(WTFMove(outset));
}

void RenderStyle::setBorderImageHorizontalRule(NinePieceImageRule rule)
{
    if (m_nonInheritedData->surroundData->border.m_image.horizontalRule() == rule)
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setHorizontalRule(rule);
}

void RenderStyle::setBorderImageVerticalRule(NinePieceImageRule rule)
{
    if (m_nonInheritedData->surroundData->border.m_image.verticalRule() == rule)
        return;
    m_nonInheritedData.access().surroundData.access().border.m_image.setVerticalRule(rule);
}

void RenderStyle::setMaskBorderSource(RefPtr<StyleImage>&& image)
{
    if (m_nonInheritedData.access().rareData.access().maskBorder.image() == image.get())
        return;
    m_nonInheritedData.access().rareData.access().maskBorder.setImage(WTFMove(image));
}

void RenderStyle::setMaskBorderSliceFill(bool fill)
{
    if (m_nonInheritedData->rareData->maskBorder.fill() == fill)
        return;
    m_nonInheritedData.access().rareData.access().maskBorder.setFill(fill);
}

void RenderStyle::setMaskBorderSlices(LengthBox&& slices)
{
    if (m_nonInheritedData->rareData->maskBorder.imageSlices() == slices)
        return;
    m_nonInheritedData.access().rareData.access().maskBorder.setImageSlices(WTFMove(slices));
}

void RenderStyle::setMaskBorderWidth(LengthBox&& slices)
{
    if (m_nonInheritedData->rareData->maskBorder.borderSlices() == slices)
        return;
    m_nonInheritedData.access().rareData.access().maskBorder.setBorderSlices(WTFMove(slices));
}

void RenderStyle::setMaskBorderOutset(LengthBox&& outset)
{
    if (m_nonInheritedData->rareData->maskBorder.outset() == outset)
        return;
    m_nonInheritedData.access().rareData.access().maskBorder.setOutset(WTFMove(outset));
}

void RenderStyle::setMaskBorderHorizontalRule(NinePieceImageRule rule)
{
    if (m_nonInheritedData->rareData->maskBorder.horizontalRule() == rule)
        return;
    m_nonInheritedData.access().rareData.access().maskBorder.setHorizontalRule(rule);
}

void RenderStyle::setMaskBorderVerticalRule(NinePieceImageRule rule)
{
    if (m_nonInheritedData->rareData->maskBorder.verticalRule() == rule)
        return;
    m_nonInheritedData.access().rareData.access().maskBorder.setVerticalRule(rule);
}

void RenderStyle::setColumnStylesFromPaginationMode(PaginationMode paginationMode)
{
    if (paginationMode == Pagination::Mode::Unpaginated)
        return;
    
    setColumnFill(ColumnFill::Auto);
    
    switch (paginationMode) {
    case Pagination::Mode::LeftToRightPaginated:
        setColumnAxis(ColumnAxis::Horizontal);
        if (isHorizontalWritingMode())
            setColumnProgression(isLeftToRightDirection() ? ColumnProgression::Normal : ColumnProgression::Reverse);
        else
            setColumnProgression(isFlippedBlocksWritingMode() ? ColumnProgression::Reverse : ColumnProgression::Normal);
        break;
    case Pagination::Mode::RightToLeftPaginated:
        setColumnAxis(ColumnAxis::Horizontal);
        if (isHorizontalWritingMode())
            setColumnProgression(isLeftToRightDirection() ? ColumnProgression::Reverse : ColumnProgression::Normal);
        else
            setColumnProgression(isFlippedBlocksWritingMode() ? ColumnProgression::Normal : ColumnProgression::Reverse);
        break;
    case Pagination::Mode::TopToBottomPaginated:
        setColumnAxis(ColumnAxis::Vertical);
        if (isHorizontalWritingMode())
            setColumnProgression(isFlippedBlocksWritingMode() ? ColumnProgression::Reverse : ColumnProgression::Normal);
        else
            setColumnProgression(isLeftToRightDirection() ? ColumnProgression::Normal : ColumnProgression::Reverse);
        break;
    case Pagination::Mode::BottomToTopPaginated:
        setColumnAxis(ColumnAxis::Vertical);
        if (isHorizontalWritingMode())
            setColumnProgression(isFlippedBlocksWritingMode() ? ColumnProgression::Normal : ColumnProgression::Reverse);
        else
            setColumnProgression(isLeftToRightDirection() ? ColumnProgression::Reverse : ColumnProgression::Normal);
        break;
    case Pagination::Mode::Unpaginated:
        ASSERT_NOT_REACHED();
        break;
    }
}

void RenderStyle::deduplicateCustomProperties(const RenderStyle& other)
{
    auto deduplicate = [&] <typename T> (const DataRef<T>& data, const DataRef<T>& otherData) {
        auto& properties = const_cast<DataRef<StyleCustomPropertyData>&>(data->customProperties);
        auto& otherProperties = otherData->customProperties;
        if (properties.ptr() == otherProperties.ptr() || *properties != *otherProperties)
            return;
        properties = otherProperties;
    };

    deduplicate(m_rareInheritedData, other.m_rareInheritedData);
    deduplicate(m_nonInheritedData->rareData, other.m_nonInheritedData->rareData);
}

void RenderStyle::setCustomPropertyValue(Ref<const CSSCustomPropertyValue>&& value, bool isInherited)
{
    auto& name = value->name();
    if (isInherited) {
        if (auto* existingValue = m_rareInheritedData->customProperties->get(name); !existingValue || !existingValue->equals(value.get()))
            m_rareInheritedData.access().customProperties.access().set(name, WTFMove(value));
    } else {
        if (auto* existingValue = m_nonInheritedData->rareData->customProperties->get(name); !existingValue || !existingValue->equals(value.get()))
            m_nonInheritedData.access().rareData.access().customProperties.access().set(name, WTFMove(value));
    }
}

const CSSCustomPropertyValue* RenderStyle::customPropertyValue(const AtomString& name) const
{
    for (auto* map : { &nonInheritedCustomProperties(), &inheritedCustomProperties() }) {
        if (auto* value = map->get(name))
            return value;
    }
    return nullptr;
}

bool RenderStyle::customPropertyValueEqual(const RenderStyle& other, const AtomString& name) const
{
    if (&nonInheritedCustomProperties() == &other.nonInheritedCustomProperties() && &inheritedCustomProperties() == &other.inheritedCustomProperties())
        return true;

    auto* value = customPropertyValue(name);
    auto* otherValue = other.customPropertyValue(name);
    if (value == otherValue)
        return true;
    if (!value || !otherValue)
        return false;
    return *value == *otherValue;
}

bool RenderStyle::customPropertiesEqual(const RenderStyle& other) const
{
    return m_nonInheritedData->rareData->customProperties == other.m_nonInheritedData->rareData->customProperties
        && m_rareInheritedData->customProperties == other.m_rareInheritedData->customProperties;
}

FieldSizing RenderStyle::fieldSizing() const
{
    return m_nonInheritedData->rareData->fieldSizing;
}

FieldSizing RenderStyle::initialFieldSizing()
{
    return FieldSizing::Fixed;
}

void RenderStyle::setFieldSizing(const FieldSizing sizing)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, fieldSizing, sizing);
}

const LengthBox& RenderStyle::scrollMargin() const
{
    return m_nonInheritedData->rareData->scrollMargin;
}

const Length& RenderStyle::scrollMarginTop() const
{
    return scrollMargin().top();
}

const Length& RenderStyle::scrollMarginBottom() const
{
    return scrollMargin().bottom();
}

const Length& RenderStyle::scrollMarginLeft() const
{
    return scrollMargin().left();
}

const Length& RenderStyle::scrollMarginRight() const
{
    return scrollMargin().right();
}

void RenderStyle::setScrollMarginTop(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollMargin.top(), WTFMove(length));
}

void RenderStyle::setScrollMarginBottom(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollMargin.bottom(), WTFMove(length));
}

void RenderStyle::setScrollMarginLeft(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollMargin.left(), WTFMove(length));
}

void RenderStyle::setScrollMarginRight(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollMargin.right(), WTFMove(length));
}

const LengthBox& RenderStyle::scrollPadding() const
{
    return m_nonInheritedData->rareData->scrollPadding;
}

const Length& RenderStyle::scrollPaddingTop() const
{
    return scrollPadding().top();
}

const Length& RenderStyle::scrollPaddingBottom() const
{
    return scrollPadding().bottom();
}

const Length& RenderStyle::scrollPaddingLeft() const
{
    return scrollPadding().left();
}

const Length& RenderStyle::scrollPaddingRight() const
{
    return scrollPadding().right();
}

void RenderStyle::setScrollPaddingTop(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollPadding.top(), WTFMove(length));
}

void RenderStyle::setScrollPaddingBottom(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollPadding.bottom(), WTFMove(length));
}

void RenderStyle::setScrollPaddingLeft(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollPadding.left(), WTFMove(length));
}

void RenderStyle::setScrollPaddingRight(Length&& length)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollPadding.right(), WTFMove(length));
}

ScrollSnapType RenderStyle::initialScrollSnapType()
{
    return { };
}

ScrollSnapAlign RenderStyle::initialScrollSnapAlign()
{
    return { };
}

ScrollSnapStop RenderStyle::initialScrollSnapStop()
{
    return ScrollSnapStop::Normal;
}

ScrollbarGutter RenderStyle::initialScrollbarGutter()
{
    return { };
}

ScrollbarWidth RenderStyle::initialScrollbarWidth()
{
    return ScrollbarWidth::Auto;
}

ScrollSnapType RenderStyle::scrollSnapType() const
{
    return m_nonInheritedData->rareData->scrollSnapType;
}

const ScrollSnapAlign& RenderStyle::scrollSnapAlign() const
{
    return m_nonInheritedData->rareData->scrollSnapAlign;
}

ScrollSnapStop RenderStyle::scrollSnapStop() const
{
    return m_nonInheritedData->rareData->scrollSnapStop;
}

ScrollbarGutter RenderStyle::scrollbarGutter() const
{
    return m_nonInheritedData->rareData->scrollbarGutter;
}

ScrollbarWidth RenderStyle::scrollbarWidth() const
{
    return m_nonInheritedData->rareData->scrollbarWidth;
}

void RenderStyle::setScrollSnapType(ScrollSnapType type)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollSnapType, type);
}

void RenderStyle::setScrollSnapAlign(const ScrollSnapAlign& alignment)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollSnapAlign, alignment);
}

void RenderStyle::setScrollSnapStop(ScrollSnapStop stop)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollSnapStop, stop);
}

void RenderStyle::setScrollbarGutter(const ScrollbarGutter gutter)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollbarGutter, gutter);
}

void RenderStyle::setScrollbarWidth(const ScrollbarWidth width)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, scrollbarWidth, width);
}

bool RenderStyle::hasSnapPosition() const
{
    const ScrollSnapAlign& alignment = this->scrollSnapAlign();
    return alignment.blockAlign != ScrollSnapAxisAlignType::None || alignment.inlineAlign != ScrollSnapAxisAlignType::None;
}

TextEdge RenderStyle::textBoxEdge() const
{
    return m_nonInheritedData->rareData->textBoxEdge;
}

void RenderStyle::setTextBoxEdge(TextEdge textBoxEdgeValue)
{
    SET_NESTED_VAR(m_nonInheritedData, rareData, textBoxEdge, textBoxEdgeValue);
}

TextEdge RenderStyle::initialTextBoxEdge()
{
    return { TextEdgeType::Auto, TextEdgeType::Auto };
}

TextEdge RenderStyle::lineFitEdge() const
{
    return m_rareInheritedData->lineFitEdge;
}

void RenderStyle::setLineFitEdge(TextEdge lineFitEdgeValue)
{
    SET_VAR(m_rareInheritedData, lineFitEdge, lineFitEdgeValue);
}

TextEdge RenderStyle::initialLineFitEdge()
{
    return { TextEdgeType::Leading, TextEdgeType::Leading };
}

bool RenderStyle::hasReferenceFilterOnly() const
{
    if (!hasFilter())
        return false;
    auto& filterOperations = m_nonInheritedData->miscData->filter->operations;
    return filterOperations.size() == 1 && filterOperations.at(0)->type() == FilterOperation::Type::Reference;
}

float RenderStyle::outlineWidth() const
{
    auto& outline = m_nonInheritedData->backgroundData->outline;
    if (outline.style() == BorderStyle::None)
        return 0;
    if (outlineStyleIsAuto() == OutlineIsAuto::On)
        return std::max(outline.width(), RenderTheme::platformFocusRingWidth());
    return outline.width();
}

float RenderStyle::outlineOffset() const
{
    auto& outline = m_nonInheritedData->backgroundData->outline;
    if (outlineStyleIsAuto() == OutlineIsAuto::On)
        return (outline.offset() + RenderTheme::platformFocusRingOffset(outlineWidth()));
    return outline.offset();
}

bool RenderStyle::shouldPlaceVerticalScrollbarOnLeft() const
{
    return (!isLeftToRightDirection() && isHorizontalWritingMode()) || blockFlowDirection() == FlowDirection::RightToLeft;
}

std::span<const PaintType, 3> RenderStyle::paintTypesForPaintOrder(PaintOrder order)
{
    static constexpr std::array fill { PaintType::Fill, PaintType::Stroke, PaintType::Markers };
    static constexpr std::array fillMarkers { PaintType::Fill, PaintType::Markers, PaintType::Stroke };
    static constexpr std::array stroke { PaintType::Stroke, PaintType::Fill, PaintType::Markers };
    static constexpr std::array strokeMarkers { PaintType::Stroke, PaintType::Markers, PaintType::Fill };
    static constexpr std::array markers { PaintType::Markers, PaintType::Fill, PaintType::Stroke };
    static constexpr std::array markersStroke { PaintType::Markers, PaintType::Stroke, PaintType::Fill };
    switch (order) {
    case PaintOrder::Normal:
    case PaintOrder::Fill:
        return fill;
    case PaintOrder::FillMarkers:
        return fillMarkers;
    case PaintOrder::Stroke:
        return stroke;
    case PaintOrder::StrokeMarkers:
        return strokeMarkers;
    case PaintOrder::Markers:
        return markers;
    case PaintOrder::MarkersStroke:
        return markersStroke;
    };
    ASSERT_NOT_REACHED();
    return fill;
}

float RenderStyle::computedStrokeWidth(const IntSize& viewportSize) const
{
    // Use the stroke-width and stroke-color value combination only if stroke-color has been explicitly specified.
    // Since there will be no visible stroke when stroke-color is not specified (transparent by default), we fall
    // back to the legacy Webkit text stroke combination in that case.
    if (!hasExplicitlySetStrokeColor())
        return textStrokeWidth();
    
    const Length& length = strokeWidth();

    if (length.isPercent()) {
        // According to the spec, https://drafts.fxtf.org/paint/#stroke-width, the percentage is relative to the scaled viewport size.
        // The scaled viewport size is the geometric mean of the viewport width and height.
        ExceptionOr<float> result = length.value() * (viewportSize.width() + viewportSize.height()) / 200.0f;
        if (result.hasException())
            return 0;
        return result.releaseReturnValue();
    }
    
    if (length.isAuto() || !length.isSpecified())
        return 0;
    
    return floatValueForLength(length, viewportSize.width());
}

bool RenderStyle::hasPositiveStrokeWidth() const
{
    if (!hasExplicitlySetStrokeWidth())
        return textStrokeWidth() > 0;

    return strokeWidth().isPositive();
}

Color RenderStyle::computedStrokeColor() const
{
    return visitedDependentColor(usedStrokeColorProperty());
}

UsedClear RenderStyle::usedClear(const RenderObject& renderer)
{
    auto computedValue = renderer.style().clear();
    switch (computedValue) {
    case Clear::None:
        return UsedClear::None;
    case Clear::Left:
        return UsedClear::Left;
    case Clear::Right:
        return UsedClear::Right;
    case Clear::Both:
        return UsedClear::Both;
    case Clear::InlineStart:
    case Clear::InlineEnd:
        auto containingBlockDirection = renderer.containingBlock()->style().direction();
        if (containingBlockDirection == TextDirection::RTL)
            return computedValue == Clear::InlineStart ? UsedClear::Right : UsedClear::Left;
        return computedValue == Clear::InlineStart ? UsedClear::Left : UsedClear::Right;
    }

    RELEASE_ASSERT_NOT_REACHED();
}

UsedFloat RenderStyle::usedFloat(const RenderObject& renderer)
{
    auto computedValue = renderer.style().floating();
    switch (computedValue) {
    case Float::None:
        return UsedFloat::None;
    case Float::Left:
        return UsedFloat::Left;
    case Float::Right:
        return UsedFloat::Right;
    case Float::InlineStart:
    case Float::InlineEnd:
        auto containingBlockDirection = renderer.containingBlock()->style().direction();
        if (containingBlockDirection == TextDirection::RTL)
            return computedValue == Float::InlineStart ? UsedFloat::Right : UsedFloat::Left;
        return computedValue == Float::InlineStart ? UsedFloat::Left : UsedFloat::Right;
    }

    RELEASE_ASSERT_NOT_REACHED();
}

UserSelect RenderStyle::usedUserSelect() const
{
    if (effectiveInert())
        return UserSelect::None;

    auto value = userSelect();
    if (userModify() != UserModify::ReadOnly && userDrag() != UserDrag::Element)
        return value == UserSelect::None ? UserSelect::Text : value;

    return value;
}

void RenderStyle::adjustScrollTimelines()
{
    auto& names = scrollTimelineNames();
    if (!names.size() && !scrollTimelines().size())
        return;

    auto& timelines = m_nonInheritedData.access().rareData.access().scrollTimelines;
    timelines.clear();

    auto& axes = scrollTimelineAxes();
    auto numberOfAxes = axes.size();

    for (size_t i = 0; i < names.size(); ++i) {
        auto axis = numberOfAxes ? axes[i % numberOfAxes] : ScrollAxis::Block;
        timelines.append(ScrollTimeline::create(names[i], axis));
    }
}

void RenderStyle::adjustViewTimelines()
{
    auto& names = viewTimelineNames();
    if (!names.size() && !viewTimelines().size())
        return;

    auto& timelines = m_nonInheritedData.access().rareData.access().viewTimelines;
    timelines.clear();

    auto& axes = viewTimelineAxes();
    auto numberOfAxes = axes.size();

    auto& insets = viewTimelineInsets();
    auto numberOfInsets = insets.size();

    for (size_t i = 0; i < names.size(); ++i) {
        auto axis = numberOfAxes ? axes[i % numberOfAxes] : ScrollAxis::Block;
        auto inset = numberOfInsets ? insets[i % numberOfInsets] : ViewTimelineInsets();
        timelines.append(ViewTimeline::create(names[i], axis, WTFMove(inset)));
    }
}

struct RenderStyleInheritedFlagsRaw {
    uint8_t writingMode;
    uint8_t direction;
    uint8_t whiteSpaceCollapse;
    uint8_t textWrapMode;
    uint8_t textAlign;
    uint8_t textWrapStyle;
    uint8_t textTransform;
    uint8_t textDecorationLines;
    uint8_t pointerEvents;
    uint8_t visibility;
    uint8_t cursor;
    uint8_t cursorVisibility;
    uint8_t listStylePosition;
    uint8_t emptyCells;
    uint8_t borderCollapse;
    uint8_t captionSide;
    uint8_t boxDirection;
    uint8_t rtlOrdering;
    bool hasExplicitlySetColor;
    uint8_t printColorAdjust;
    uint8_t insideLink;
    bool insideDefaultButton;
};

extern "C" WEBCORE_EXPORT RenderStyleInheritedFlagsRaw RenderStyle_inheritedFlags(const void* p)
{
    auto& style = *static_cast<const WebCore::RenderStyle*>(p);
    return {
        static_cast<uint8_t>(style.writingMode()),
        static_cast<uint8_t>(style.direction()),
        static_cast<uint8_t>(style.whiteSpaceCollapse()),
        static_cast<uint8_t>(style.textWrapMode()),
        static_cast<uint8_t>(style.textAlign()),
        static_cast<uint8_t>(style.textWrapStyle()),
        style.textTransform().toRaw(),
        style.textDecorationsInEffect().toRaw(),
        static_cast<uint8_t>(style.pointerEvents()),
        static_cast<uint8_t>(style.visibility()),
        static_cast<uint8_t>(style.cursor()),
        static_cast<uint8_t>(style.cursorVisibility()),
        static_cast<uint8_t>(style.listStylePosition()),
        static_cast<uint8_t>(style.emptyCells()),
        static_cast<uint8_t>(style.borderCollapse()),
        static_cast<uint8_t>(style.captionSide()),
        static_cast<uint8_t>(style.boxDirection()),
        static_cast<uint8_t>(style.rtlOrdering()),
        style.hasExplicitlySetColor(),
        static_cast<uint8_t>(style.printColorAdjust()),
        static_cast<uint8_t>(style.insideLink()),
        style.insideDefaultButton(),
    };
}

struct RenderStyleNonInheritedFlagsRaw {
    uint8_t effectiveDisplay;
    uint8_t overflowX;
    uint8_t overflowY;
    uint8_t clear;
    uint8_t position;
    uint8_t unicodeBidi;
    uint8_t floating;
    bool usesViewportUnits;
    bool usesContainerUnits;
    bool isUnique;
    uint8_t textDecorationLine;
    bool hasExplicitlyInheritedProperties;
    bool disallowsFastPathInheritance;
    bool emptyState;
    bool firstChildState;
    bool lastChildState;
    bool isLink;
    uint32_t pseudoElementType;
};

extern "C" WEBCORE_EXPORT RenderStyleNonInheritedFlagsRaw RenderStyle_nonInheritedFlags(const void* p)
{
    auto& style = *static_cast<const WebCore::RenderStyle*>(p);
    return {
        static_cast<uint8_t>(style.display()),
        static_cast<uint8_t>(style.overflowX()),
        static_cast<uint8_t>(style.overflowY()),
        static_cast<uint8_t>(style.clear()),
        static_cast<uint8_t>(style.position()),
        static_cast<uint8_t>(style.unicodeBidi()),
        static_cast<uint8_t>(style.floating()),
        style.usesViewportUnits(),
        style.usesContainerUnits(),
        style.unique(),
        style.textDecorationLine().toRaw(),
        style.hasExplicitlyInheritedProperties(),
        style.disallowsFastPathInheritance(),
        style.emptyState(),
        style.firstChildState(),
        style.lastChildState(),
        style.isLink(),
        static_cast<uint32_t>(style.pseudoElementType()),
    };
}

struct StyleSurroundDataRaw {
    bool hasExplicitlySetBorderBottomLeftRadius;
    bool hasExplicitlySetBorderBottomRightRadius;
    bool hasExplicitlySetBorderTopLeftRadius;
    bool hasExplicitlySetBorderTopRightRadius;
};

extern "C" WEBCORE_EXPORT StyleSurroundDataRaw RenderStyle_surroundData(const void* p)
{
    auto& style = *static_cast<const WebCore::RenderStyle*>(p);
    return {
        style.hasExplicitlySetBorderBottomLeftRadius(),
        style.hasExplicitlySetBorderBottomRightRadius(),
        style.hasExplicitlySetBorderTopLeftRadius(),
        style.hasExplicitlySetBorderTopRightRadius(),
    };
}

struct StyleMiscNonInheritedDataRaw {
    float opacity;
    double aspectRatioWidth;
    double aspectRatioHeight;
    int32_t order;
    bool hasAttrContent;
    bool hasDisplayAffectedByAnimations;
    bool hasExplicitlySetColorScheme;
    bool hasExplicitlySetDirection;
    bool hasExplicitlySetWritingMode;
    uint8_t tableLayout;
    uint8_t aspectRatioType;
    uint8_t appearance;
    uint8_t usedAppearance;
    uint8_t textOverflow;
    uint8_t userDrag;
    uint8_t objectFit;
    uint8_t resize;
};

extern "C" WEBCORE_EXPORT StyleMiscNonInheritedDataRaw RenderStyle_miscNonInheritedData(const void* p)
{
    auto& style = *static_cast<const WebCore::RenderStyle*>(p);
    return {
        static_cast<float>(style.opacity()),
        static_cast<double>(style.aspectRatioWidth()),
        static_cast<double>(style.aspectRatioHeight()),
        static_cast<int32_t>(style.order()),
        style.hasAttrContent(),
        style.hasDisplayAffectedByAnimations(),
        style.hasExplicitlySetColorScheme(),
        style.hasExplicitlySetDirection(),
        style.hasExplicitlySetWritingMode(),
        static_cast<uint8_t>(style.tableLayout()),
        static_cast<uint8_t>(style.aspectRatioType()),
        static_cast<uint8_t>(style.appearance()),
        static_cast<uint8_t>(style.usedAppearance()),
        static_cast<uint8_t>(style.textOverflow()),
        static_cast<uint8_t>(style.userDrag()),
        static_cast<uint8_t>(style.objectFit()),
        static_cast<uint8_t>(style.resize()),
    };
}

struct StyleRareNonInheritedDataRaw {
    uint64_t maxLines;
    uint8_t overflowContinue;
    float shapeImageThreshold;
    float perspective;
    uint8_t marginTrim;
    uint8_t contain;
    uint8_t scrollSnapStop;
    uint8_t scrollbarWidth;
    float zoom;
    uint8_t blockStepInsert;
    uint8_t overscrollBehaviorX;
    uint8_t overscrollBehaviorY;
    uint8_t pageSizeType;
    uint8_t transformStyle3D;
    uint8_t backfaceVisibility;
    bool useSmoothScrolling;
    uint8_t textDecorationStyle;
    uint8_t textGroupAlign;
    uint8_t contentVisibility;
    uint8_t effectiveBlendMode;
    uint8_t isolation;
    uint8_t breakBefore;
    uint8_t breakAfter;
    uint8_t breakInside;
    uint8_t inputSecurity;
    uint8_t containIntrinsicWidthType;
    uint8_t containIntrinsicHeightType;
    uint8_t containerType;
    uint8_t textBoxTrim;
    uint8_t overflowAnchor;
    bool hasClip;
    uint8_t fieldSizing;
};

extern "C" WEBCORE_EXPORT StyleRareNonInheritedDataRaw RenderStyle_rareNonInheritedData(const void* p)
{
    auto& style = *static_cast<const WebCore::RenderStyle*>(p);
    return {
        static_cast<uint64_t>(style.maxLines()),
        static_cast<uint8_t>(style.overflowContinue()),
        static_cast<float>(style.shapeImageThreshold()),
        static_cast<float>(style.perspective()),
        style.marginTrim().toRaw(),
        style.contain().toRaw(),
        static_cast<uint8_t>(style.scrollSnapStop()),
        static_cast<uint8_t>(style.scrollbarWidth()),
        static_cast<float>(style.zoom()),
        static_cast<uint8_t>(style.blockStepInsert()),
        static_cast<uint8_t>(style.overscrollBehaviorX()),
        static_cast<uint8_t>(style.overscrollBehaviorY()),
        static_cast<uint8_t>(style.pageSizeType()),
        static_cast<uint8_t>(style.transformStyle3D()),
        static_cast<uint8_t>(style.backfaceVisibility()),
        style.useSmoothScrolling(),
        static_cast<uint8_t>(style.textDecorationStyle()),
        static_cast<uint8_t>(style.textGroupAlign()),
        static_cast<uint8_t>(style.contentVisibility()),
        static_cast<uint8_t>(style.blendMode()),
        static_cast<uint8_t>(style.isolation()),
        static_cast<uint8_t>(style.breakBefore()),
        static_cast<uint8_t>(style.breakAfter()),
        static_cast<uint8_t>(style.breakInside()),
        static_cast<uint8_t>(style.inputSecurity()),
        static_cast<uint8_t>(style.containIntrinsicWidthType()),
        static_cast<uint8_t>(style.containIntrinsicHeightType()),
        static_cast<uint8_t>(style.containerType()),
        static_cast<uint8_t>(style.textBoxTrim()),
        static_cast<uint8_t>(style.overflowAnchor()),
        style.hasClip(),
        static_cast<uint8_t>(style.fieldSizing()),
    };
}

struct StyleRareInheritedDataRaw {
    float textStrokeWidth;
    float usedZoom;
    float miterLimit;
    uint16_t widows;
    uint16_t orphans;
    bool hasAutoWidows;
    bool hasAutoOrphans;
    uint8_t textSecurity;
    uint8_t userModify;
    uint8_t wordBreak;
    uint8_t overflowWrap;
    uint8_t nbspMode;
    uint8_t lineBreak;
    uint8_t userSelect;
    uint8_t hyphens;
    uint8_t textCombine;
    uint8_t textEmphasisFill;
    uint8_t textEmphasisPosition;
    uint8_t textOrientation;
    uint8_t textIndentLine;
    uint8_t textIndentType;
    uint8_t textUnderlinePosition;
    uint8_t lineBoxContain;
    uint8_t imageRendering;
    uint8_t lineSnap;
    uint8_t lineAlign;
    uint8_t textAlignLast;
    uint8_t textJustify;
    uint8_t textDecorationSkipInk;
    uint8_t rubyPosition;
    uint8_t rubyAlign;
    uint8_t rubyOverhang;
    uint8_t textZoom;
    uint8_t hangingPunctuation;
    uint8_t paintOrder;
    uint8_t capStyle;
    uint8_t joinStyle;
    bool hasSetStrokeWidth;
    bool hasSetStrokeColor;
    uint8_t mathStyle;
    bool hasAutoCaretColor;
    bool hasVisitedLinkAutoCaretColor;
    bool hasAutoAccentColor;
    bool effectiveInert;
    bool isInSubtreeWithBlendMode;
    bool isInVisibilityAdjustmentSubtree;
    uint8_t usedContentVisibility;
    uint8_t eventListenerRegionTypes;
    int16_t hyphenationLimitBefore;
    int16_t hyphenationLimitAfter;
    int16_t hyphenationLimitLines;
};

extern "C" WEBCORE_EXPORT StyleRareInheritedDataRaw RenderStyle_rareInheritedData(const void* p)
{
    auto& style = *static_cast<const WebCore::RenderStyle*>(p);
    return {
        static_cast<float>(style.textStrokeWidth()),
        static_cast<float>(style.usedZoom()),
        static_cast<float>(style.strokeMiterLimit()),
        static_cast<uint16_t>(style.widows()),
        static_cast<uint16_t>(style.orphans()),
        style.hasAutoWidows(),
        style.hasAutoOrphans(),
        static_cast<uint8_t>(style.textSecurity()),
        static_cast<uint8_t>(style.userModify()),
        static_cast<uint8_t>(style.wordBreak()),
        static_cast<uint8_t>(style.overflowWrap()),
        static_cast<uint8_t>(style.nbspMode()),
        static_cast<uint8_t>(style.lineBreak()),
        static_cast<uint8_t>(style.userSelect()),
        static_cast<uint8_t>(style.hyphens()),
        static_cast<uint8_t>(style.textCombine()),
        static_cast<uint8_t>(style.textEmphasisFill()),
        style.textEmphasisPosition().toRaw(),
        static_cast<uint8_t>(style.textOrientation()),
        static_cast<uint8_t>(style.textIndentLine()),
        static_cast<uint8_t>(style.textIndentType()),
        style.textUnderlinePosition().toRaw(),
        style.lineBoxContain().toRaw(),
        static_cast<uint8_t>(style.imageRendering()),
        static_cast<uint8_t>(style.lineSnap()),
        static_cast<uint8_t>(style.lineAlign()),
        static_cast<uint8_t>(style.textAlignLast()),
        static_cast<uint8_t>(style.textJustify()),
        static_cast<uint8_t>(style.textDecorationSkipInk()),
        static_cast<uint8_t>(style.rubyPosition()),
        static_cast<uint8_t>(style.rubyAlign()),
        static_cast<uint8_t>(style.rubyOverhang()),
        static_cast<uint8_t>(style.textZoom()),
        style.hangingPunctuation().toRaw(),
        static_cast<uint8_t>(style.paintOrder()),
        static_cast<uint8_t>(style.capStyle()),
        static_cast<uint8_t>(style.joinStyle()),
        style.hasExplicitlySetStrokeWidth(),
        style.hasExplicitlySetStrokeColor(),
        static_cast<uint8_t>(style.mathStyle()),
        style.hasAutoCaretColor(),
        style.hasVisitedLinkAutoCaretColor(),
        style.hasAutoAccentColor(),
        style.effectiveInert(),
        style.isInSubtreeWithBlendMode(),
        style.isInVisibilityAdjustmentSubtree(),
        static_cast<uint8_t>(style.usedContentVisibility()),
        style.eventListenerRegionTypes().toRaw(),
        static_cast<int16_t>(style.hyphenationLimitBefore()),
        static_cast<int16_t>(style.hyphenationLimitAfter()),
        static_cast<int16_t>(style.hyphenationLimitLines()),
    };
}

struct StyleInheritedDataRaw {
    float horizontalBorderSpacing;
    float verticalBorderSpacing;
};

extern "C" WEBCORE_EXPORT StyleInheritedDataRaw RenderStyle_inheritedData(const void* p)
{
    auto& style = *static_cast<const WebCore::RenderStyle*>(p);
    return {
        static_cast<float>(style.horizontalBorderSpacing()),
        static_cast<float>(style.verticalBorderSpacing()),
    };
}

} // namespace WebCore

#undef SET_VAR
#undef SET_NESTED_VAR
