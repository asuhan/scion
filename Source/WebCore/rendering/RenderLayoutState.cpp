/*
 * Copyright (C) 2007, 2013 Apple Inc.  All rights reserved.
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

#include "config.h"
#include "RenderLayoutState.h"

#include "RenderBoxModelObjectInlines.h"
#include "RenderFragmentedFlow.h"
#include "RenderInline.h"
#include "RenderLayer.h"
#include "RenderMultiColumnFlow.h"
#include "RenderObjectInlines.h"
#include "RenderStyleInlines.h"
#include "RenderView.h"
#include <wtf/TZoneMallocInlines.h>
#include <wtf/WeakPtr.h>

extern "C" WEBCORE_EXPORT bool RenderLayoutState_isPaginated(const void* p)
{
    return static_cast<const WebCore::RenderLayoutState*>(p)->isPaginated();
}

extern "C" WEBCORE_EXPORT int32_t RenderLayoutState_pageLogicalOffset(const void* p, void* childRaw, int32_t childLogicalOffsetRaw)
{
    const auto layout_state = static_cast<const WebCore::RenderLayoutState*>(p);
    auto child = static_cast<WebCore::RenderBox*>(childRaw);
    const auto childLogicalOffset = WebCore::LayoutUnit::fromRawValue(childLogicalOffsetRaw);
    const auto off = layout_state->pageLogicalOffset(child, childLogicalOffset);
    return off.rawValue();
}

extern "C" WEBCORE_EXPORT int32_t RenderLayoutState_pageLogicalHeight(const void* p)
{
    return static_cast<const WebCore::RenderLayoutState*>(p)->pageLogicalHeight().rawValue();
}

extern "C" WEBCORE_EXPORT bool RenderLayoutState_pageLogicalHeightChanged(const void* p)
{
    return static_cast<const WebCore::RenderLayoutState*>(p)->pageLogicalHeightChanged();
}

extern "C" WEBCORE_EXPORT void* RenderLayoutState_lineGrid(const void* p)
{
    return static_cast<const WebCore::RenderLayoutState*>(p)->lineGrid();
}

struct LayoutSizeRaw {
    int32_t width;
    int32_t height;
};

extern "C" WEBCORE_EXPORT LayoutSizeRaw RenderLayoutState_lineGridOffset(const void* p)
{
    const auto offset = static_cast<const WebCore::RenderLayoutState*>(p)->lineGridOffset();
    return { offset.width().rawValue(), offset.height().rawValue() };
}

extern "C" WEBCORE_EXPORT LayoutSizeRaw RenderLayoutState_lineGridPaginationOrigin(const void* p)
{
    const auto origin = static_cast<const WebCore::RenderLayoutState*>(p)->lineGridPaginationOrigin();
    return { origin.width().rawValue(), origin.height().rawValue() };
}

extern "C" WEBCORE_EXPORT LayoutSizeRaw RenderLayoutState_paintOffset(const void* p)
{
    const auto offset = static_cast<const WebCore::RenderLayoutState*>(p)->paintOffset();
    return { offset.width().rawValue(), offset.height().rawValue() };
}

extern "C" WEBCORE_EXPORT LayoutSizeRaw RenderLayoutState_layoutOffset(const void* p)
{
    const auto offset = static_cast<const WebCore::RenderLayoutState*>(p)->layoutOffset();
    return { offset.width().rawValue(), offset.height().rawValue() };
}

extern "C" WEBCORE_EXPORT LayoutSizeRaw RenderLayoutState_pageOffset(const void* p)
{
    const auto offset = static_cast<const WebCore::RenderLayoutState*>(p)->pageOffset();
    return { offset.width().rawValue(), offset.height().rawValue() };
}

extern "C" WEBCORE_EXPORT bool RenderLayoutState_needsBlockDirectionLocationSetBeforeLayout(const void* p)
{
    return static_cast<const WebCore::RenderLayoutState*>(p)->needsBlockDirectionLocationSetBeforeLayout();
}

struct LayoutRectRaw {
    int32_t x;
    int32_t y;
    int32_t width;
    int32_t height;
};

namespace {

LayoutRectRaw convertLayoutRect(const WebCore::LayoutRect& r)
{
    return { r.x().rawValue(), r.y().rawValue(), r.width().rawValue(), r.height().rawValue() };
}

} // namespace

extern "C" WEBCORE_EXPORT LayoutRectRaw RenderLayoutState_clipRect(const void* p)
{
    const auto rect = static_cast<const WebCore::RenderLayoutState*>(p)->clipRect();
    return convertLayoutRect(rect);
}

extern "C" WEBCORE_EXPORT bool RenderLayoutState_isClipped(const void* p)
{
    return static_cast<const WebCore::RenderLayoutState*>(p)->isClipped();
}

struct OptionalLineClampRaw {
    uint64_t maximumLines;
    bool shouldDiscardOverflow;
    bool isValid;
};

extern "C" WEBCORE_EXPORT void RenderLayoutState_setLineClamp(void* p, OptionalLineClampRaw lineClamp)
{
    if (lineClamp.isValid) {
        static_cast<WebCore::RenderLayoutState*>(p)->setLineClamp(WebCore::RenderLayoutState::LineClamp { lineClamp.maximumLines, lineClamp.shouldDiscardOverflow });
    } else {
        static_cast<WebCore::RenderLayoutState*>(p)->setLineClamp({});
    }
}

extern "C" WEBCORE_EXPORT OptionalLineClampRaw RenderLayoutState_lineClamp(const void* p)
{
    auto lineClamp = static_cast<const WebCore::RenderLayoutState*>(p)->lineClamp();
    if (!lineClamp) {
        return { 0, false, false };
    }
    return { lineClamp->maximumLines, lineClamp->shouldDiscardOverflow, true };
}

struct OptionalLegacyLineClampRaw {
    uint64_t maximumLineCount;
    uint64_t currentLineCount;
    int32_t clampedContentLogicalHeight;
    bool hasClampedContentLogicalHeight;
    const void* clampedRenderer;
    bool isValid;
};

extern "C" WEBCORE_EXPORT void RenderLayoutState_setLegacyLineClamp(void* p, OptionalLegacyLineClampRaw raw)
{
    std::optional<WebCore::RenderLayoutState::LegacyLineClamp> legacyLineClamp;
    if (raw.isValid) {
        legacyLineClamp = WebCore::RenderLayoutState::LegacyLineClamp {
            raw.maximumLineCount,
            raw.currentLineCount,
            raw.hasClampedContentLogicalHeight ? std::make_optional(WebCore::LayoutUnit::fromRawValue(raw.clampedContentLogicalHeight)) : std::nullopt,
            static_cast<const WebCore::RenderBlockFlow*>(raw.clampedRenderer)
        };
    }
    static_cast<WebCore::RenderLayoutState*>(p)->setLegacyLineClamp(legacyLineClamp);
}

extern "C" WEBCORE_EXPORT OptionalLegacyLineClampRaw RenderLayoutState_legacyLineClamp(const void* p)
{
    auto legacyLineClamp = static_cast<const WebCore::RenderLayoutState*>(p)->legacyLineClamp();
    if (!legacyLineClamp) {
        return { 0, 0, 0, false, nullptr, false };
    }
    const auto clampedContentLogicalHeight = legacyLineClamp->clampedContentLogicalHeight;
    return {
        legacyLineClamp->maximumLineCount,
        legacyLineClamp->currentLineCount,
        clampedContentLogicalHeight ? clampedContentLogicalHeight->rawValue() : 0,
        !!clampedContentLogicalHeight,
        legacyLineClamp->clampedRenderer.get(),
        true
    };
}

struct TextEdgeRaw {
    uint8_t over;
    uint8_t under;
};

struct OptionalTextBoxTrimRaw {
    bool trimFirstFormattedLine;
    struct TextEdgeRaw propagatedTextBoxEdge;
    bool isValid;
};

extern "C" WEBCORE_EXPORT OptionalTextBoxTrimRaw RenderLayoutState_textBoxTrim(const void* p)
{
    auto textBoxTrim = static_cast<const WebCore::RenderLayoutState*>(p)->textBoxTrim();
    if (!textBoxTrim) {
        return { false, { 0, 0 }, false };
    }
    return { textBoxTrim->trimFirstFormattedLine, { static_cast<uint8_t>(textBoxTrim->propagatedTextBoxEdge.over), static_cast<uint8_t>(textBoxTrim->propagatedTextBoxEdge.under) }, true };
}

extern "C" WEBCORE_EXPORT void RenderLayoutState_setTextBoxTrim(void* p, OptionalTextBoxTrimRaw text_box_trim_raw)
{
    const auto render_layout_state = static_cast<WebCore::RenderLayoutState*>(p);
    if (text_box_trim_raw.isValid) {
        // TODO(asuhan): handle case when lastFormattedLineRoot is not null.
        render_layout_state->setTextBoxTrim(WebCore::RenderLayoutState::TextBoxTrim {
            text_box_trim_raw.trimFirstFormattedLine,
            { static_cast<WebCore::TextEdgeType>(text_box_trim_raw.propagatedTextBoxEdge.over),
                static_cast<WebCore::TextEdgeType>(text_box_trim_raw.propagatedTextBoxEdge.under) },
            nullptr });
        return;
    }
    render_layout_state->setTextBoxTrim(std::nullopt);
}

extern "C" WEBCORE_EXPORT bool RenderLayoutState_hasTextBoxTrimStart(const void* p)
{
    return static_cast<const WebCore::RenderLayoutState*>(p)->hasTextBoxTrimStart();
}

extern "C" WEBCORE_EXPORT bool RenderLayoutState_hasTextBoxTrimEnd(const void* p, const void* candidate_raw)
{
    const auto& candidate = *static_cast<const WebCore::RenderBlockFlow*>(candidate_raw);
    return static_cast<const WebCore::RenderLayoutState*>(p)->hasTextBoxTrimEnd(candidate);
}

extern "C" WEBCORE_EXPORT void RenderLayoutState_pushBlockStartTrimming(void* p, bool blockStartTrimming)
{
    static_cast<WebCore::RenderLayoutState*>(p)->pushBlockStartTrimming(blockStartTrimming);
}

struct OptionalBool {
    bool value;
    bool is_valid;
};

extern "C" WEBCORE_EXPORT OptionalBool RenderLayoutState_blockStartTrimming(const void* p)
{
    const auto maybeTrimming = static_cast<const WebCore::RenderLayoutState*>(p)->blockStartTrimming();
    return { maybeTrimming.value_or(false), maybeTrimming.has_value() };
}

extern "C" WEBCORE_EXPORT void RenderLayoutState_popBlockStartTrimming(void* p)
{
    static_cast<WebCore::RenderLayoutState*>(p)->popBlockStartTrimming();
}

namespace WebCore {

WTF_MAKE_TZONE_ALLOCATED_IMPL(RenderLayoutState);

RenderLayoutState::RenderLayoutState(RenderElement& renderer)
    : m_clipped(false)
    , m_isPaginated(false)
    , m_pageLogicalHeightChanged(false)
#if ASSERT_ENABLED
    , m_layoutDeltaXSaturated(false)
    , m_layoutDeltaYSaturated(false)
    , m_blockStartTrimming(Vector<bool>(0))
    , m_renderer(&renderer)
#endif
{
    if (RenderElement* container = renderer.container()) {
        FloatPoint absContentPoint = container->localToAbsolute(FloatPoint(), UseTransforms);
        m_paintOffset = LayoutSize(absContentPoint.x(), absContentPoint.y());

        if (container->hasNonVisibleOverflow()) {
            m_clipped = true;
            auto& containerBox = downcast<RenderBox>(*container);
            m_clipRect = LayoutRect(toLayoutPoint(m_paintOffset), containerBox.cachedSizeForOverflowClip());
            m_paintOffset -= toLayoutSize(containerBox.scrollPosition());
        }
    }
    if (m_isPaginated) {
        // This is just a flag for known page height (see RenderBlockFlow::checkForPaginationLogicalHeightChange).
        m_pageLogicalHeight = 1;
    }
}

RenderLayoutState::RenderLayoutState(const LocalFrameViewLayoutContext::LayoutStateStack& layoutStateStack, RenderBox& renderer, const LayoutSize& offset, LayoutUnit pageLogicalHeight, bool pageLogicalHeightChanged, std::optional<LineClamp> lineClamp, std::optional<LegacyLineClamp> legacyLineClamp, std::optional<TextBoxTrim> textBoxTrim)
    : m_clipped(false)
    , m_isPaginated(false)
    , m_pageLogicalHeightChanged(false)
#if ASSERT_ENABLED
    , m_layoutDeltaXSaturated(false)
    , m_layoutDeltaYSaturated(false)
#endif
    , m_blockStartTrimming(Vector<bool>(0))
    , m_lineClamp(lineClamp)
    , m_legacyLineClamp(legacyLineClamp)
    , m_textBoxTrim(textBoxTrim)
#if ASSERT_ENABLED
    , m_renderer(&renderer)
#endif
{
    if (!layoutStateStack.isEmpty()) {
        auto& ancestor = *layoutStateStack.last().get();
        computeOffsets(ancestor, renderer, offset);
        computeClipRect(ancestor, renderer);
    }
    computePaginationInformation(layoutStateStack, renderer, pageLogicalHeight, pageLogicalHeightChanged);
}

void RenderLayoutState::computeOffsets(const RenderLayoutState& ancestor, RenderBox& renderer, LayoutSize offset)
{
    bool fixed = renderer.isFixedPositioned();
    if (fixed) {
        FloatPoint fixedOffset = renderer.view().localToAbsolute(FloatPoint(), IsFixed);
        m_paintOffset = LayoutSize(fixedOffset.x(), fixedOffset.y()) + offset;
    } else
        m_paintOffset = ancestor.paintOffset() + offset;

    if (renderer.isOutOfFlowPositioned() && !fixed) {
        if (CheckedPtr container = dynamicDowncast<RenderInline>(renderer.container())) {
            if (container && container->isInFlowPositioned())
                m_paintOffset += container->offsetForInFlowPositionedInline(&renderer);
        }
    }

    m_layoutOffset = m_paintOffset;

    if (renderer.isInFlowPositioned() && renderer.hasLayer())
        m_paintOffset += renderer.layer()->offsetForInFlowPosition();

    if (renderer.hasNonVisibleOverflow())
        m_paintOffset -= toLayoutSize(renderer.scrollPosition());

    m_layoutDelta = ancestor.layoutDelta();
#if ASSERT_ENABLED
    m_layoutDeltaXSaturated = ancestor.m_layoutDeltaXSaturated;
    m_layoutDeltaYSaturated = ancestor.m_layoutDeltaYSaturated;
#endif
}

void RenderLayoutState::computeClipRect(const RenderLayoutState& ancestor, RenderBox& renderer)
{
    m_clipped = !renderer.isFixedPositioned() && ancestor.isClipped();
    if (m_clipped)
        m_clipRect = ancestor.clipRect();
    if (!renderer.hasNonVisibleOverflow())
        return;

    auto paintOffsetForClipRect = toLayoutPoint(m_paintOffset + toLayoutSize(renderer.scrollPosition()));
    LayoutRect clipRect(paintOffsetForClipRect + renderer.view().frameView().layoutContext().layoutDelta(), renderer.cachedSizeForOverflowClip());
    if (m_clipped)
        m_clipRect.intersect(clipRect);
    else
        m_clipRect = clipRect;
    m_clipped = true;
    // FIXME: <http://bugs.webkit.org/show_bug.cgi?id=13443> Apply control clip if present.
}

void RenderLayoutState::computePaginationInformation(const LocalFrameViewLayoutContext::LayoutStateStack& layoutStateStack, RenderBox& renderer, LayoutUnit pageLogicalHeight, bool pageLogicalHeightChanged)
{
    auto* ancestor = layoutStateStack.isEmpty() ? nullptr : layoutStateStack.last().get();
    // If we establish a new page height, then cache the offset to the top of the first page.
    // We can compare this later on to figure out what part of the page we're actually on.
    if (pageLogicalHeight || renderer.isRenderFragmentedFlow()) {
        m_pageLogicalHeight = pageLogicalHeight;
        bool isFlipped = renderer.style().isFlippedBlocksWritingMode();
        m_pageOffset = LayoutSize(m_layoutOffset.width() + (!isFlipped ? renderer.borderLeft() + renderer.paddingLeft() : renderer.borderRight() + renderer.paddingRight()), m_layoutOffset.height() + (!isFlipped ? renderer.borderTop() + renderer.paddingTop() : renderer.borderBottom() + renderer.paddingBottom()));
        m_pageLogicalHeightChanged = pageLogicalHeightChanged;
        m_isPaginated = true;
    } else if (ancestor) {
        // If we don't establish a new page height, then propagate the old page height and offset down.
        m_pageLogicalHeight = ancestor->pageLogicalHeight();
        m_pageLogicalHeightChanged = ancestor->pageLogicalHeightChanged();
        m_pageOffset = ancestor->pageOffset();

        // Disable pagination for objects we don't support. For now this includes overflow:scroll/auto, inline blocks and writing mode roots.
        if (renderer.isUnsplittableForPagination()) {
            m_pageLogicalHeight = 0;
            m_isPaginated = false;
        } else
            m_isPaginated = m_pageLogicalHeight || renderer.enclosingFragmentedFlow();
    }

    // Propagate line grid information.
    if (ancestor)
        propagateLineGridInfo(*ancestor, renderer);

    if (lineGrid() && (lineGrid()->style().writingMode() == renderer.style().writingMode())) {
        if (CheckedPtr columnFlow = dynamicDowncast<RenderMultiColumnFlow>(renderer))
            computeLineGridPaginationOrigin(*columnFlow);
    }

    // If we have a new grid to track, then add it to our set.
    if (renderer.style().lineGrid() != RenderStyle::initialLineGrid()) {
        if (CheckedPtr blockFlow = dynamicDowncast<RenderBlockFlow>(renderer))
            establishLineGrid(layoutStateStack, *blockFlow);
    }
}

LayoutUnit RenderLayoutState::pageLogicalOffset(RenderBox* child, LayoutUnit childLogicalOffset) const
{
    if (child->isHorizontalWritingMode())
        return m_layoutOffset.height() + childLogicalOffset - m_pageOffset.height();
    return m_layoutOffset.width() + childLogicalOffset - m_pageOffset.width();
}

void RenderLayoutState::computeLineGridPaginationOrigin(const RenderMultiColumnFlow& multicol)
{
    if (!isPaginated() || !pageLogicalHeight())
        return;

    if (!multicol.progressionIsInline())
        return;
    // We need to cache a line grid pagination origin so that we understand how to reset the line grid
    // at the top of each column.
    // Get the current line grid and offset.
    ASSERT(m_lineGrid);

    // Now determine our position on the grid. Our baseline needs to be adjusted to the nearest baseline multiple
    // as established by the line box.
    // FIXME: Need to handle crazy line-box-contain values that cause the root line box to not be considered. I assume
    // the grid should honor line-box-contain.
    bool isHorizontalWritingMode = m_lineGrid->isHorizontalWritingMode();
    LayoutUnit lineGridBlockOffset = isHorizontalWritingMode ? m_lineGridOffset.height() : m_lineGridOffset.width();
    LayoutUnit firstLineTop = lineGridBlockOffset + m_lineGrid->borderAndPaddingBefore();
    LayoutUnit pageLogicalTop = isHorizontalWritingMode ? m_pageOffset.height() : m_pageOffset.width();
    if (pageLogicalTop <= firstLineTop)
        return;

    // Shift to the next highest line grid multiple past the page logical top. Cache the delta
    // between this new value and the page logical top as the pagination origin.
    auto lineBoxHeight = LayoutUnit::fromFloatCeil(m_lineGrid->style().computedLineHeight());
    if (!roundToInt(lineBoxHeight))
        return;
    LayoutUnit remainder = roundToInt(pageLogicalTop - firstLineTop) % roundToInt(lineBoxHeight);
    LayoutUnit paginationDelta = lineBoxHeight - remainder;
    if (isHorizontalWritingMode)
        m_lineGridPaginationOrigin.setHeight(paginationDelta);
    else
        m_lineGridPaginationOrigin.setWidth(paginationDelta);
}

void RenderLayoutState::propagateLineGridInfo(const RenderLayoutState& ancestor, RenderBox& renderer)
{
    // Disable line grids for objects we don't support. For now this includes overflow:scroll/auto, inline blocks and
    // writing mode roots.
    if (renderer.isUnsplittableForPagination())
        return;

    m_lineGrid = ancestor.lineGrid();
    m_lineGridOffset = ancestor.lineGridOffset();
    m_lineGridPaginationOrigin = ancestor.lineGridPaginationOrigin();
}

void RenderLayoutState::establishLineGrid(const LocalFrameViewLayoutContext::LayoutStateStack& layoutStateStack, RenderBlockFlow& renderer)
{
    // First check to see if this grid has been established already.
    if (m_lineGrid) {
        if (m_lineGrid->style().lineGrid() == renderer.style().lineGrid())
            return;
        auto* currentGrid = m_lineGrid.get();
        for (int i = layoutStateStack.size() - 1; i >= 0; --i) {
            auto& currentState = *layoutStateStack[i].get();
            if (currentState.m_lineGrid == currentGrid)
                continue;
            currentGrid = currentState.lineGrid();
            if (!currentGrid)
                break;
            if (currentGrid->style().lineGrid() == renderer.style().lineGrid()) {
                m_lineGrid = currentGrid;
                m_lineGridOffset = currentState.m_lineGridOffset;
                return;
            }
        }
    }
    
    // We didn't find an already-established grid with this identifier. Our render object establishes the grid.
    m_lineGrid = renderer;
    m_lineGridOffset = m_layoutOffset;
}

void RenderLayoutState::addLayoutDelta(LayoutSize delta)
{
    m_layoutDelta += delta;
#if ASSERT_ENABLED
    m_layoutDeltaXSaturated |= m_layoutDelta.width() == LayoutUnit::max() || m_layoutDelta.width() == LayoutUnit::min();
    m_layoutDeltaYSaturated |= m_layoutDelta.height() == LayoutUnit::max() || m_layoutDelta.height() == LayoutUnit::min();
#endif
}

#if ASSERT_ENABLED
bool RenderLayoutState::layoutDeltaMatches(LayoutSize delta) const
{
    return (delta.width() == m_layoutDelta.width() || m_layoutDeltaXSaturated) && (delta.height() == m_layoutDelta.height() || m_layoutDeltaYSaturated);
}
#endif

LayoutStateMaintainer::LayoutStateMaintainer(RenderBox& root, LayoutSize offset, bool disablePaintOffsetCache, LayoutUnit pageHeight, bool pageHeightChanged)
    : m_context(root.view().frameView().layoutContext())
    , m_paintOffsetCacheIsDisabled(disablePaintOffsetCache)
{
    m_didPushLayoutState = m_context.pushLayoutState(root, offset, pageHeight, pageHeightChanged);
    if (m_didPushLayoutState && m_paintOffsetCacheIsDisabled)
        m_context.disablePaintOffsetCache();
}

LayoutStateMaintainer::~LayoutStateMaintainer()
{
    if (!m_didPushLayoutState)
        return;
    m_context.popLayoutState();
    if (m_paintOffsetCacheIsDisabled)
        m_context.enablePaintOffsetCache();
}

LayoutStateDisabler::LayoutStateDisabler(LocalFrameViewLayoutContext& context)
    : m_context(context)
{
    m_context.disablePaintOffsetCache();
}

LayoutStateDisabler::~LayoutStateDisabler()
{
    m_context.enablePaintOffsetCache();
}

static bool shouldDisablePaintOffsetCacheForSubtree(RenderElement& subtreeLayoutRoot)
{
    for (auto* renderer = &subtreeLayoutRoot; renderer; renderer = renderer->container()) {
        if (renderer->isTransformed() || renderer->hasReflection())
            return true;
    }
    return false;
}

SubtreeLayoutStateMaintainer::SubtreeLayoutStateMaintainer(RenderElement* subtreeLayoutRoot)
{
    if (subtreeLayoutRoot) {
        m_context = &subtreeLayoutRoot->view().frameView().layoutContext();
        m_context->pushLayoutState(*subtreeLayoutRoot);
        if (shouldDisablePaintOffsetCacheForSubtree(*subtreeLayoutRoot)) {
            m_context->disablePaintOffsetCache();
            m_didDisablePaintOffsetCache = true;
        }
    }
}

SubtreeLayoutStateMaintainer::~SubtreeLayoutStateMaintainer()
{
    if (m_context) {
        m_context->popLayoutState();
        if (m_didDisablePaintOffsetCache)
            m_context->enablePaintOffsetCache();
    }
}

ContentVisibilityForceLayoutScope::ContentVisibilityForceLayoutScope(RenderView& layoutRoot, const Element* context)
{
    if (context) {
        m_context = &layoutRoot.frameView().layoutContext();
        m_context->setNeedsSkippedContentLayout(true);
    }
}

ContentVisibilityForceLayoutScope::~ContentVisibilityForceLayoutScope()
{
    if (m_context)
        m_context->setNeedsSkippedContentLayout(false);
}

} // namespace WebCore

