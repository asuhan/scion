/*
 * Copyright (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 *           (C) 2004 Allan Sandfeld Jensen (kde@carewolf.com)
 * Copyright (C) 2004-2020 Apple Inc. All rights reserved.
 * Copyright (C) 2009 Google Inc. All rights reserved.
 * Copyright (C) 2009 Torch Mobile Inc. All rights reserved. (http://www.torchmobile.com/)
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
#include "RenderObject.h"

#include "AXObjectCache.h"
#include "DocumentInlines.h"
#include "Editing.h"
#include "ElementAncestorIteratorInlines.h"
#include "FloatQuad.h"
#include "FrameSelection.h"
#include "GeometryUtilities.h"
#include "GraphicsContext.h"
#include "HTMLBRElement.h"
#include "HTMLNames.h"
#include "HTMLTableCellElement.h"
#include "HTMLTableElement.h"
#include "HitTestResult.h"
#include "LayoutBox.h"
#include "LegacyRenderSVGModelObject.h"
#include "LegacyRenderSVGRoot.h"
#include "LocalFrame.h"
#include "LocalFrameView.h"
#include "LogicalSelectionOffsetCaches.h"
#include "Page.h"
#include "PseudoElement.h"
#include "ReferencedSVGResources.h"
#include "RenderChildIterator.h"
#include "RenderCounter.h"
#include "RenderElementInlines.h"
#include "RenderFragmentedFlow.h"
#include "RenderGeometryMap.h"
#include "RenderInline.h"
#include "RenderIterator.h"
#include "RenderLayer.h"
#include "RenderLayerBacking.h"
#include "RenderLayerCompositor.h"
#include "RenderLayerScrollableArea.h"
#include "RenderLineBreak.h"
#include "RenderMultiColumnFlow.h"
#include "RenderMultiColumnSet.h"
#include "RenderMultiColumnSpannerPlaceholder.h"
#include "RenderObjectsScion.h"
#include "RenderReplica.h"
#include "RenderSVGBlock.h"
#include "RenderSVGInline.h"
#include "RenderSVGModelObject.h"
#include "RenderScrollbarPart.h"
#include "RenderTableRow.h"
#include "RenderTextControl.h"
#include "RenderTheme.h"
#include "RenderTreeBuilder.h"
#include "RenderView.h"
#include "RenderWidget.h"
#include "SVGRenderSupport.h"
#include "StyleResolver.h"
#include "TransformState.h"
#include <algorithm>
#include <stdio.h>
#include <wtf/HexNumber.h>
#include <wtf/RefCountedLeakCounter.h>
#include <wtf/TZoneMallocInlines.h>
#include <wtf/text/TextStream.h>

#if PLATFORM(IOS_FAMILY)
#include "SelectionGeometry.h"
#endif

static void exportAffineTransform(const WebCore::AffineTransform& t, double* transform)
{
    transform[0] = t.a();
    transform[1] = t.b();
    transform[2] = t.c();
    transform[3] = t.d();
    transform[4] = t.e();
    transform[5] = t.f();
}

static void exportFloatRect(const WebCore::FloatRect& r, float* rect)
{
    rect[0] = r.x();
    rect[1] = r.y();
    rect[2] = r.width();
    rect[3] = r.height();
}

extern "C" WEBCORE_EXPORT void RenderObject_localTransform(const void* p, double* transform)
{
    exportAffineTransform(static_cast<const WebCore::RenderObject*>(p)->localTransform(), transform);
}

extern "C" WEBCORE_EXPORT void RenderObject_localToParentTransform(const void* p, double* transform)
{
    exportAffineTransform(static_cast<const WebCore::RenderObject*>(p)->localToParentTransform(), transform);
}

extern "C" WEBCORE_EXPORT void RenderObject_objectBoundingBox(const void* p, float* rect)
{
    exportFloatRect(static_cast<const WebCore::RenderObject*>(p)->objectBoundingBox(), rect);
}

extern "C" WEBCORE_EXPORT void RenderObject_strokeBoundingBox(const void* p, float* rect)
{
    exportFloatRect(static_cast<const WebCore::RenderObject*>(p)->strokeBoundingBox(), rect);
}

extern "C" WEBCORE_EXPORT void RenderObject_repaintRectInLocalCoordinates(const void* p, bool accurate, float* rect)
{
    exportFloatRect(static_cast<const WebCore::RenderObject*>(p)->repaintRectInLocalCoordinates(accurate ? WebCore::RepaintRectCalculation::Accurate : WebCore::RepaintRectCalculation::Fast), rect);
}

extern "C" WEBCORE_EXPORT void RenderObject_setNeedsTransformUpdate(void* p)
{
    static_cast<WebCore::RenderObject*>(p)->setNeedsTransformUpdate();
}

extern "C" WEBCORE_EXPORT void RenderObject_repaint(const void* p, bool forceRepaint)
{
    static_cast<const WebCore::RenderObject*>(p)->repaint(forceRepaint ? WebCore::RenderObject::ForceRepaint::Yes : WebCore::RenderObject::ForceRepaint::No);
}

extern "C" WEBCORE_EXPORT void* RenderObject_node(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->node();
}

extern "C" WEBCORE_EXPORT void* RenderObject_nonPseudoNode(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->nonPseudoNode();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isPseudoElement(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isPseudoElement();
}

extern "C" WEBCORE_EXPORT void* RenderObject_previousSibling(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->previousSibling();
}

extern "C" WEBCORE_EXPORT void* RenderObject_nextInPreOrder(const void* p, const void* stayWithin)
{
    return static_cast<const WebCore::RenderObject*>(p)->nextInPreOrder(static_cast<const WebCore::RenderObject*>(stayWithin));
}

extern "C" WEBCORE_EXPORT void* RenderObject_nextInPreOrderAfterChildren(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->nextInPreOrderAfterChildren();
}

extern "C" WEBCORE_EXPORT void* RenderObject_nextSibling(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->nextSibling();
}

extern "C" WEBCORE_EXPORT void* RenderObject_previousInFlowSibling(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->previousInFlowSibling();
}

extern "C" WEBCORE_EXPORT void* RenderObject_nextInFlowSibling(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->nextInFlowSibling();
}

extern "C" WEBCORE_EXPORT void* RenderObject_enclosingLayer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->enclosingLayer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_useDarkAppearance(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->useDarkAppearance();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderElement(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderElement();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTable(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTable();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTableSection(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTableSection();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTableRow(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTableRow();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTableCol(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTableCol();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTableCell(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTableCell();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderGrid(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderGrid();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderMultiColumnSet(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderMultiColumnSet();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isDocumentElementRenderer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isDocumentElementRenderer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isBody(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isBody();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isHTMLMarquee(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isHTMLMarquee();
}

extern "C" WEBCORE_EXPORT bool RenderObject_everHadLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->everHadLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_childrenInline(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->childrenInline();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isPositioned(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isPositioned();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isInFlowPositioned(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isInFlowPositioned();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isAbsolutelyPositioned(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isAbsolutelyPositioned();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRelativelyPositioned(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRelativelyPositioned();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isStickilyPositioned(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isStickilyPositioned();
}

extern "C" WEBCORE_EXPORT bool RenderObject_shouldUsePositionedClipping(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->shouldUsePositionedClipping();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasReflection(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasReflection();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasOutlineAutoAncestor(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasOutlineAutoAncestor();
}

extern "C" WEBCORE_EXPORT bool RenderObject_paintContainmentApplies(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->paintContainmentApplies();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasSVGTransform(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasSVGTransform();
}

extern "C" WEBCORE_EXPORT bool RenderObject_needsPositionedMovementLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->needsPositionedMovementLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_needsSimplifiedNormalFlowLayoutOnly(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->needsSimplifiedNormalFlowLayoutOnly();
}

extern "C" WEBCORE_EXPORT bool RenderObject_outOfFlowChildNeedsStaticPositionLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->outOfFlowChildNeedsStaticPositionLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasPotentiallyScrollableOverflow(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasPotentiallyScrollableOverflow();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isAnonymousBlock(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isAnonymousBlock();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isBlockBox(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isBlockBox();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isBlockLevelBox(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isBlockLevelBox();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isBlockContainer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isBlockContainer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isAtomicInlineLevelBox(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isAtomicInlineLevelBox();
}

extern "C" WEBCORE_EXPORT bool RenderObject_beingDestroyed(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->beingDestroyed();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isSkippedContent(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isSkippedContent();
}

extern "C" WEBCORE_EXPORT bool RenderObject_renderTreeBeingDestroyed(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->renderTreeBeingDestroyed();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRooted(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRooted();
}

extern "C" WEBCORE_EXPORT bool RenderObject_preservesNewline(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->preservesNewline();
}

extern "C" WEBCORE_EXPORT bool RenderObject_capturedInViewTransition(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->capturedInViewTransition();
}

extern "C" WEBCORE_EXPORT bool RenderObject_effectiveCapturedInViewTransition(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->effectiveCapturedInViewTransition();
}

extern "C" WEBCORE_EXPORT bool RenderObject_participatesInPreserve3D(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->participatesInPreserve3D();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isAnonymousForPercentageResolution(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isAnonymousForPercentageResolution();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasTransformRelatedProperty(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasTransformRelatedProperty();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isTransformed(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isTransformed();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasTransformOrPerspective(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasTransformOrPerspective();
}

extern "C" WEBCORE_EXPORT void* RenderObject_enclosingBox(const void* p)
{
    return &static_cast<const WebCore::RenderObject*>(p)->enclosingBox();
}

extern "C" WEBCORE_EXPORT void* RenderObject_enclosingBoxModelObject(const void* p)
{
    return &static_cast<const WebCore::RenderObject*>(p)->enclosingBoxModelObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_fragmentedFlowState(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->fragmentedFlowState() == WebCore::RenderObject::FragmentedFlowState::InsideFlow;
}

extern "C" WEBCORE_EXPORT void RenderObject_setFragmentedFlowStateIncludingDescendants(void* p, bool insideFlow, bool skipDescendentFragmentedFlow)
{
    static_cast<WebCore::RenderObject*>(p)->setFragmentedFlowStateIncludingDescendants(
        insideFlow ? WebCore::RenderObject::FragmentedFlowState::InsideFlow : WebCore::RenderObject::FragmentedFlowState::NotInsideFlow,
        skipDescendentFragmentedFlow ? WebCore::RenderObject::SkipDescendentFragmentedFlow::Yes : WebCore::RenderObject::SkipDescendentFragmentedFlow::No);
}

extern "C" WEBCORE_EXPORT bool RenderObject_isLegacyRenderSVGHiddenContainer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isLegacyRenderSVGHiddenContainer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderOrLegacyRenderSVGRoot(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderOrLegacyRenderSVGRoot();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isSVGRenderer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isSVGRenderer();
}

extern "C" WEBCORE_EXPORT void RenderObject_invalidateCachedBoundaries(void* p)
{
    static_cast<WebCore::RenderObject*>(p)->invalidateCachedBoundaries();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasIntrinsicAspectRatio(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasIntrinsicAspectRatio();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isAnonymous(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isAnonymous();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isFloating(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isFloating();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isOutOfFlowPositioned(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isOutOfFlowPositioned();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isFixedPositioned(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isFixedPositioned();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isBR(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isBR();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isLineBreakOpportunity(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isLineBreakOpportunity();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTextOrLineBreak(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTextOrLineBreak();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderView(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderView();
}

extern "C" WEBCORE_EXPORT void* RenderObject_scion(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->scion();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isInline(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isInline();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isReplacedOrInlineBlock(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isReplacedOrInlineBlock();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isHorizontalWritingMode(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isHorizontalWritingMode();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderFragmentedFlow(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderFragmentedFlow();
}

extern "C" WEBCORE_EXPORT void* RenderObject_enclosingFragmentedFlow(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->enclosingFragmentedFlow();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isExcludedFromNormalLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isExcludedFromNormalLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isExcludedAndPlacedInBorder(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isExcludedAndPlacedInBorder();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasLayer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasLayer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasVisibleBoxDecorations(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasVisibleBoxDecorations();
}

extern "C" WEBCORE_EXPORT bool RenderObject_needsLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->needsLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_selfNeedsLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->selfNeedsLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_needsPositionedMovementLayoutOnly(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->needsPositionedMovementLayoutOnly();
}

extern "C" WEBCORE_EXPORT bool RenderObject_posChildNeedsLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->posChildNeedsLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_needsSimplifiedNormalFlowLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->needsSimplifiedNormalFlowLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_normalChildNeedsLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->normalChildNeedsLayout();
}

extern "C" WEBCORE_EXPORT bool RenderObject_preferredLogicalWidthsDirty(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->preferredLogicalWidthsDirty();
}

extern "C" WEBCORE_EXPORT bool RenderObject_hasNonVisibleOverflow(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->hasNonVisibleOverflow();
}

extern "C" WEBCORE_EXPORT void* RenderObject_view(const void* p)
{
    return &static_cast<const WebCore::RenderObject*>(p)->view();
}

extern "C" WEBCORE_EXPORT void* RenderObject_document(const void* p)
{
    return &static_cast<const WebCore::RenderObject*>(p)->document();
}

extern "C" WEBCORE_EXPORT void* RenderObject_frame(const void* p)
{
    return &static_cast<const WebCore::RenderObject*>(p)->frame();
}

extern "C" WEBCORE_EXPORT void* RenderObject_page(const void* p)
{
    return &static_cast<const WebCore::RenderObject*>(p)->page();
}

extern "C" WEBCORE_EXPORT void* RenderObject_settings(const void* p)
{
    return &static_cast<const WebCore::RenderObject*>(p)->settings();
}

extern "C" WEBCORE_EXPORT void* RenderObject_container(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->container();
}

extern "C" WEBCORE_EXPORT void RenderObject_setPreferredLogicalWidthsDirty(void* p, bool shouldBeDirty, bool markParents)
{
    return static_cast<WebCore::RenderObject*>(p)->setPreferredLogicalWidthsDirty(
        shouldBeDirty, markParents ? WebCore::MarkingBehavior::MarkContainingBlockChain : WebCore::MarkingBehavior::MarkOnlyThis);
}

extern "C" WEBCORE_EXPORT bool RenderObject_isComposited(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isComposited();
}

extern "C" WEBCORE_EXPORT int32_t RenderObject_minPreferredLogicalWidth(const void* p)
{
    const auto width = static_cast<const WebCore::RenderObject*>(p)->minPreferredLogicalWidth();
    return width.rawValue();
}

extern "C" WEBCORE_EXPORT int32_t RenderObject_maxPreferredLogicalWidth(const void* p)
{
    const auto width = static_cast<const WebCore::RenderObject*>(p)->maxPreferredLogicalWidth();
    return width.rawValue();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isInFlow(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isInFlow();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderDeprecatedFlexibleBox(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderDeprecatedFlexibleBox();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isFlexibleBoxIncludingDeprecated(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isFlexibleBoxIncludingDeprecated();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isSkippedContentForLayout(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isSkippedContentForLayout();
}

extern "C" WEBCORE_EXPORT void RenderObject_mapLocalToContainer(const void* p, const void* ancestorContainer, void* transformState, uint8_t mode, bool* wasFixed)
{
    static_cast<const WebCore::RenderObject*>(p)->mapLocalToContainer(static_cast<const WebCore::RenderLayerModelObject*>(ancestorContainer), *static_cast<WebCore::TransformState*>(transformState), OptionSet<WebCore::MapCoordinatesMode>::fromRaw(mode), wasFixed);
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderWidget(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderWidget();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGTextPath(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGTextPath();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderReplaced(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderReplaced();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderBoxModelObject(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderBoxModelObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderLayerModelObject(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderLayerModelObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderQuote(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderQuote();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderCounter(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderCounter();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isLegend(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isLegend();
}

extern "C" WEBCORE_EXPORT bool RenderObject_shouldPaintSelectionGaps(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->shouldPaintSelectionGaps();
}

extern "C" WEBCORE_EXPORT void* RenderObject_previousInPreOrder(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->previousInPreOrder();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isHR(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isHR();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderDetailsMarker(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderDetailsMarker();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderEmbeddedObject(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderEmbeddedObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderFileUploadControl(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderFileUploadControl();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderMultiColumnSpannerPlaceholder(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderMultiColumnSpannerPlaceholder();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderFrame(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderFrame();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderFrameSet(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderFrameSet();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderMedia(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderMedia();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderMenuList(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderMenuList();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderMeter(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderMeter();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderButton(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderButton();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderImage(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderImage();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTextFragment(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTextFragment();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderFragmentContainer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderFragmentContainer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderViewTransitionContainer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderViewTransitionContainer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderReplica(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderReplica();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTableCaption(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTableCaption();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTextControl(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTextControl();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTextControlMultiLine(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTextControlMultiLine();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTextControlSingleLine(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTextControlSingleLine();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSearchField(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSearchField();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderVideo(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderVideo();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderTextControlInnerBlock(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderTextControlInnerBlock();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderViewTransitionCapture(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderViewTransitionCapture();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderMultiColumnFlow(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderMultiColumnFlow();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderScrollbarPart(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderScrollbarPart();
}

#if ENABLE(MATHML)
extern "C" WEBCORE_EXPORT bool RenderObject_isRenderMathMLFenced(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderMathMLFenced();
}
#endif

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGModelObject(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGModelObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGBlock(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGBlock();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGRoot(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGRoot();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGContainer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGContainer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGViewportContainer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGViewportContainer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGShape(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGShape();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGInline(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGInline();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGInlineText(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGInlineText();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGForeignObject(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGForeignObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGGradientStop(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGGradientStop();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGHiddenContainer(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGHiddenContainer();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderSVGResourceMarker(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderSVGResourceMarker();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderOrLegacyRenderSVGShape(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderOrLegacyRenderSVGShape();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderOrLegacyRenderSVGForeignObject(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderOrLegacyRenderSVGForeignObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderOrLegacyRenderSVGModelObject(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderOrLegacyRenderSVGModelObject();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isRenderCombineText(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isRenderCombineText();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isSkippedContentRoot(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isSkippedContentRoot();
}

extern "C" WEBCORE_EXPORT bool RenderObject_isDescendantOf(const void* p, const void* ancestor)
{
    return static_cast<const WebCore::RenderObject*>(p)->isDescendantOf(static_cast<const WebCore::RenderObject*>(ancestor));
}

extern "C" WEBCORE_EXPORT uint8_t RenderObject_selectionState(const void* p)
{
    return static_cast<uint8_t>(static_cast<const WebCore::RenderObject*>(p)->selectionState());
}

extern "C" WEBCORE_EXPORT void RenderObject_setSelectionState(void* p, uint8_t state)
{
    static_cast<WebCore::RenderObject*>(p)->setSelectionState(static_cast<WebCore::RenderObject::HighlightState>(state));
}

extern "C" WEBCORE_EXPORT void RenderObject_setPreviousSibling(void* p, void* previous)
{
    static_cast<WebCore::RenderObject*>(p)->setPreviousSibling(static_cast<WebCore::RenderObject*>(previous));
}

extern "C" WEBCORE_EXPORT void RenderObject_setNextSibling(void* p, void* next)
{
    static_cast<WebCore::RenderObject*>(p)->setNextSibling(static_cast<WebCore::RenderObject*>(next));
}

extern "C" WEBCORE_EXPORT void RenderObject_setParent(void* p, void* parent)
{
    static_cast<WebCore::RenderObject*>(p)->setParent(static_cast<WebCore::RenderElement*>(parent));
}

extern "C" WEBCORE_EXPORT void RenderObject_setNormalChildNeedsLayoutBit(void* p, bool b)
{
    static_cast<WebCore::RenderObject*>(p)->setNormalChildNeedsLayoutBit(b);
}

extern "C" WEBCORE_EXPORT void RenderObject_setNeedsSimplifiedNormalFlowLayoutBit(void* p, bool b)
{
    static_cast<WebCore::RenderObject*>(p)->setNeedsSimplifiedNormalFlowLayoutBit(b);
}

extern "C" WEBCORE_EXPORT bool RenderObject_isSetNeedsLayoutForbidden(const void* p)
{
    return static_cast<const WebCore::RenderObject*>(p)->isSetNeedsLayoutForbidden();
}

namespace WebCore {

using namespace HTMLNames;

WTF_MAKE_COMPACT_TZONE_OR_ISO_ALLOCATED_IMPL(RenderObject);
WTF_MAKE_TZONE_ALLOCATED_IMPL_NESTED(RenderObjectRenderObjectRareData, RenderObject::RenderObjectRareData);

#if ASSERT_ENABLED

RenderObject::SetLayoutNeededForbiddenScope::SetLayoutNeededForbiddenScope(const RenderObject& renderObject, bool isForbidden)
    : m_renderObject(renderObject)
    , m_preexistingForbidden(m_renderObject->isSetNeedsLayoutForbidden())
{
    m_renderObject->setNeedsLayoutIsForbidden(isForbidden);
}

RenderObject::SetLayoutNeededForbiddenScope::~SetLayoutNeededForbiddenScope()
{
    m_renderObject->setNeedsLayoutIsForbidden(m_preexistingForbidden);
}

#endif

struct SameSizeAsRenderObject final : public CachedImageClient, public CanMakeCheckedPtr<SameSizeAsRenderObject> {
    WTF_MAKE_STRUCT_FAST_ALLOCATED;
    WTF_STRUCT_OVERRIDE_DELETE_FOR_CHECKED_PTR(SameSizeAsRenderObject);

    virtual ~SameSizeAsRenderObject() = default; // Allocate vtable pointer.
#if ASSERT_ENABLED
    unsigned m_debugBitfields : 2;
#endif
    unsigned m_stateBitfields;
    WeakRef<Node, WeakPtrImplWithEventTargetData> node;
    SingleThreadWeakPtr<RenderObject> pointers;
    SingleThreadPackedWeakPtr<RenderObject> m_previous;
    uint16_t m_typeFlags;
    SingleThreadPackedWeakPtr<RenderObject> m_next;
    uint8_t m_type;
    uint8_t m_typeSpecificFlags;
    CheckedPtr<Layout::Box> layoutBox;
    std::unique_ptr<RenderObjectScion> m_scion;
};

#if CPU(ADDRESS64)
static_assert(sizeof(RenderObject) == sizeof(SameSizeAsRenderObject), "RenderObject should stay small");
#endif

DEFINE_DEBUG_ONLY_GLOBAL(WTF::RefCountedLeakCounter, renderObjectCounter, ("RenderObject"));

void RenderObjectDeleter::operator() (RenderObject* renderer) const
{
    renderer->destroy();
}

RenderObject::RenderObject(Type type, Node& node, OptionSet<TypeFlag> typeFlags, TypeSpecificFlags typeSpecificFlags)
    : CachedImageClient()
#if ASSERT_ENABLED
    , m_hasAXObject(false)
    , m_setNeedsLayoutForbidden(false)
#endif
    , m_node(node)
    , m_typeFlags(node.isDocumentNode() ? (typeFlags | TypeFlag::IsAnonymous) : typeFlags)
    , m_type(type)
    , m_typeSpecificFlags(typeSpecificFlags)
{
    ASSERT(!typeFlags.contains(TypeFlag::IsAnonymous));
    if (CheckedPtr renderView = node.document().renderView())
        renderView->didCreateRenderer();
#ifndef NDEBUG
    renderObjectCounter.increment();
#endif
}

RenderObject::~RenderObject()
{
    clearLayoutBox();
    checkedView()->didDestroyRenderer();
    ASSERT(!m_hasAXObject);
#ifndef NDEBUG
    renderObjectCounter.decrement();
#endif
    ASSERT(!hasRareData());
}

void RenderObject::setScionHandle(void* handle)
{
    m_scion = std::make_unique<RenderObjectScion>(handle);
}

void* RenderObject::scion() const
{
    return m_scion ? m_scion->handle() : nullptr;
}

Layout::Box* RenderObject::layoutBox()
{
    if (m_scion) { return m_scion->layoutBox(); }
    return m_layoutBox.get();
}

const Layout::Box* RenderObject::layoutBox() const
{
    if (m_scion) { return m_scion->layoutBox(); }
    return m_layoutBox.get();
}

CheckedRef<RenderView> RenderObject::checkedView() const
{
    // Not through the Swift view: ~RenderObject calls this on the render view itself, after its
    // Swift handle is gone. The document keeps its C++ render view until destruction completes.
    if (m_scion) { return *document().renderView(); }
    return view();
}

void RenderObject::setLayoutBox(Layout::Box& box)
{
    if (m_scion) {
        m_scion->setLayoutBox(box);
        return;
    }
    m_layoutBox = &box;
    m_layoutBox->setRendererForIntegration(this);
}

void RenderObject::clearLayoutBox()
{
    if (m_scion) {
        m_scion->clearLayoutBox();
        return;
    }
    if (!m_layoutBox)
        return;

    ASSERT(m_layoutBox->rendererForIntegration() == this);

    m_layoutBox->setRendererForIntegration(nullptr);
    m_layoutBox = nullptr;
}

RenderTheme& RenderObject::theme() const
{
    // TODO(asuhan): add Scion implementation check
    return RenderTheme::singleton();
}

bool RenderObject::isDescendantOf(const RenderObject* ancestor) const
{
    if (m_scion) { return m_scion->isDescendantOf(ancestor); }
    for (auto* renderer = this; renderer; renderer = renderer->parent()) {
        if (renderer == ancestor)
            return true;
    }
    return false;
}

RenderObject* RenderObject::previousSibling() const
{
    if (m_scion) { return m_scion->previousSibling(); }
    return m_previous.get();
}

RenderObject* RenderObject::nextSibling() const
{
    if (m_scion) { return m_scion->nextSibling(); }
    return m_next.get();
}

RenderObject* RenderObject::previousInFlowSibling() const
{
    if (m_scion) { return m_scion->previousInFlowSibling(); }
    auto* previousSibling = this->previousSibling();
    while (previousSibling && !previousSibling->isInFlow())
        previousSibling = previousSibling->previousSibling();
    return previousSibling;
}

RenderObject* RenderObject::nextInFlowSibling() const
{
    if (m_scion) { return m_scion->nextInFlowSibling(); }
    auto* nextSibling = this->nextSibling();
    while (nextSibling && !nextSibling->isInFlow())
        nextSibling = nextSibling->nextSibling();
    return nextSibling;
}

RenderObject* RenderObject::firstChildSlow() const
{
    if (m_scion) { return m_scion->firstChildSlow(); }
    return nullptr;
}

RenderObject* RenderObject::lastChildSlow() const
{
    if (m_scion) { return m_scion->lastChildSlow(); }
    return nullptr;
}

RenderElement* RenderObject::firstNonAnonymousAncestor() const
{
    if (m_scion) { return m_scion->firstNonAnonymousAncestor(); }
    auto* ancestor = parent();
    while (ancestor && ancestor->isAnonymous())
        ancestor = ancestor->parent();
    return ancestor;
}

bool RenderObject::isHR() const
{
    if (m_scion) { return m_scion->isHR(); }
    return node() && node()->hasTagName(HTMLNames::hrTag);
}

bool RenderObject::beingDestroyed() const
{
    if (m_scion) { return m_scion->beingDestroyed(); }
    return m_stateBitfields.hasFlag(StateFlag::BeingDestroyed);
}

bool RenderObject::hasRareData() const
{
    if (m_scion) { return m_scion->hasRareData(); }
    return m_stateBitfields.hasFlag(StateFlag::HasRareData);
}

bool RenderObject::isAnonymousForPercentageResolution() const
{
    if (m_scion) { return m_scion->isAnonymousForPercentageResolution(); }
    return isAnonymous() && !isViewTransitionPseudo();
}

bool RenderObject::isRenderTextOrLineBreak() const
{
    if (m_scion) { return m_scion->isRenderTextOrLineBreak(); }
    return isRenderText() || isRenderLineBreak();
}

void RenderObject::setIsExcludedFromNormalLayout(bool excluded)
{
    if (m_scion) {
        m_scion->setIsExcludedFromNormalLayout(excluded);
        return;
    }
    m_stateBitfields.setFlag(StateFlag::IsExcludedFromNormalLayout, excluded);
}

bool RenderObject::isLegend() const
{
    if (m_scion) { return m_scion->isLegend(); }
    return node() && node()->hasTagName(legendTag);
}

    
bool RenderObject::isFieldset() const
{
    if (m_scion) { return m_scion->isFieldset(); }
    return node() && node()->hasTagName(fieldsetTag);
}

bool RenderObject::isRenderFileUploadControl() const
{
    if (m_scion) { return m_scion->isRenderFileUploadControl(); }
    return type() == Type::FileUploadControl;
}

bool RenderObject::isRenderFrameSet() const
{
    if (m_scion) { return m_scion->isRenderFrameSet(); }
    return type() == Type::FrameSet;
}

bool RenderObject::isHTMLMarquee() const
{
    if (m_scion) { return m_scion->isHTMLMarquee(); }
    return node() && node()->renderer() == this && node()->hasTagName(marqueeTag);
}

bool RenderObject::isTablePart() const
{
    if (m_scion) { return m_scion->isTablePart(); }
    return isRenderTableCell() || isRenderTableCol() || isRenderTableCaption() || isRenderTableRow() || isRenderTableSection();
}

bool RenderObject::isBeforeContent() const
{
    if (m_scion) { return m_scion->isBeforeContent(); }
    // Text nodes don't have their own styles, so ignore the style on a text node.
    if (isRenderText())
        return false;
    if (style().pseudoElementType() != PseudoId::Before)
        return false;
    return true;
}

bool RenderObject::isBeforeOrAfterContent() const
{
    if (m_scion) { return m_scion->isBeforeOrAfterContent(); }
    return isBeforeContent() || isAfterContent();
}

bool RenderObject::isAfterContent() const
{
    if (m_scion) { return m_scion->isAfterContent(); }
    // Text nodes don't have their own styles, so ignore the style on a text node.
    if (isRenderText())
        return false;
    if (style().pseudoElementType() != PseudoId::After)
        return false;
    return true;
}

bool RenderObject::everHadLayout() const
{
    if (m_scion) { return m_scion->everHadLayout(); }
    return m_stateBitfields.hasFlag(StateFlag::EverHadLayout);
}

bool RenderObject::isBlockBox() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    // A block-level box that is also a block container.
    return isBlockLevelBox() && isBlockContainer();
}

bool RenderObject::isBlockContainer() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    auto display = style().display();
    return (display == DisplayType::Block
        || display == DisplayType::InlineBlock
        || display == DisplayType::FlowRoot
        || display == DisplayType::ListItem
        || display == DisplayType::TableCell
        || display == DisplayType::TableCaption) && !isRenderReplaced();
}

bool RenderObject::isFloating() const
{
    if (m_scion) { return m_scion->isFloating(); }
    return m_stateBitfields.hasFlag(StateFlag::Floating);
}

void RenderObject::setFragmentedFlowStateIncludingDescendants(FragmentedFlowState state, SkipDescendentFragmentedFlow skipDescendentFragmentedFlow)
{
    if (m_scion) {
        m_scion->setFragmentedFlowStateIncludingDescendants(state, skipDescendentFragmentedFlow);
        return;
    }
    setFragmentedFlowState(state);

    auto* renderElement = dynamicDowncast<RenderElement>(*this);
    if (!renderElement)
        return;

    for (CheckedRef child : childrenOfType<RenderObject>(*renderElement)) {
        // If the child is a fragmentation context it already updated the descendants flag accordingly.
        if (child->isRenderFragmentedFlow() && skipDescendentFragmentedFlow == SkipDescendentFragmentedFlow::Yes)
            continue;
        if (child->isOutOfFlowPositioned()) {
            // Fragmented status propagation stops at out-of-flow boundary.
            auto isInsideMulticolumnFlow = [&] {
                auto* containingBlock = child->containingBlock();
                if (!containingBlock) {
                    ASSERT_NOT_REACHED();
                    return false;
                }
                return containingBlock->fragmentedFlowState() == FragmentedFlowState::InsideFlow;
            };
            if (!isInsideMulticolumnFlow())
                continue;
        }
        ASSERT(skipDescendentFragmentedFlow == SkipDescendentFragmentedFlow::No || state != child->fragmentedFlowState());
        child->setFragmentedFlowStateIncludingDescendants(state, skipDescendentFragmentedFlow);
    }
}

RenderObject::FragmentedFlowState RenderObject::computedFragmentedFlowState(const RenderObject& renderer)
{
    if (!renderer.parent())
        return renderer.fragmentedFlowState();

    if (is<RenderMultiColumnFlow>(renderer)) {
        // Multicolumn flows do not inherit the flow state.
        return FragmentedFlowState::InsideFlow;
    }

    auto inheritedFlowState = RenderObject::FragmentedFlowState::NotInsideFlow;
    if (is<RenderText>(renderer))
        inheritedFlowState = renderer.parent()->fragmentedFlowState();
    else if (is<RenderSVGBlock>(renderer) || is<RenderSVGInline>(renderer) || is<LegacyRenderSVGModelObject>(renderer)) {
        // containingBlock() skips svg boundary (SVG root is a RenderReplaced).
        if (CheckedPtr svgRoot = SVGRenderSupport::findTreeRootObject(downcast<RenderElement>(renderer)))
            inheritedFlowState = svgRoot->fragmentedFlowState();
    } else if (CheckedPtr container = renderer.container())
        inheritedFlowState = container->fragmentedFlowState();
    else {
        // Splitting lines or doing continuation, so just keep the current state.
        inheritedFlowState = renderer.fragmentedFlowState();
    }
    return inheritedFlowState;
}

void RenderObject::initializeFragmentedFlowStateOnInsertion()
{
    if (m_scion) {
        m_scion->initializeFragmentedFlowStateOnInsertion();
        return;
    }
    ASSERT(parent());

    // A RenderFragmentedFlow is always considered to be inside itself, so it never has to change its state in response to parent changes.
    if (isRenderFragmentedFlow())
        return;

    auto computedState = computedFragmentedFlowState(*this);
    if (fragmentedFlowState() == computedState)
        return;

    setFragmentedFlowStateIncludingDescendants(computedState, SkipDescendentFragmentedFlow::No);
}

void RenderObject::resetFragmentedFlowStateOnRemoval()
{
    if (m_scion) {
        m_scion->resetFragmentedFlowStateOnRemoval();
        return;
    }
    ASSERT(!renderTreeBeingDestroyed());

    if (fragmentedFlowState() == FragmentedFlowState::NotInsideFlow)
        return;

    if (auto* renderElement = dynamicDowncast<RenderElement>(*this)) {
        renderElement->removeFromRenderFragmentedFlow();
        return;
    }

    // A RenderFragmentedFlow is always considered to be inside itself, so it never has to change its state in response to parent changes.
    if (isRenderFragmentedFlow())
        return;

    setFragmentedFlowStateIncludingDescendants(FragmentedFlowState::NotInsideFlow);
}

void RenderObject::setPreviousSibling(RenderObject* previous)
{
    if (m_scion) {
        m_scion->setPreviousSibling(previous);
        return;
    }
    m_previous = previous;
}

void RenderObject::setNextSibling(RenderObject* next)
{
    if (m_scion) {
        m_scion->setNextSibling(next);
        return;
    }
    m_next = next;
}

void RenderObject::setParent(RenderElement* parent)
{
    if (m_scion) {
        m_scion->setParent(parent);
        return;
    }
    m_parent = parent;
}

bool RenderObject::isBlockLevelBox() const
{
    if (m_scion) { return m_scion->isBlockLevelBox(); }
    return style().isDisplayBlockLevel();
}

RenderObject* RenderObject::nextInPreOrder() const
{
    if (m_scion) { return m_scion->nextInPreOrder(); }
    if (RenderObject* o = firstChildSlow())
        return o;

    return nextInPreOrderAfterChildren();
}

RenderObject* RenderObject::nextInPreOrderAfterChildren() const
{
    if (m_scion) { return m_scion->nextInPreOrderAfterChildren(); }
    RenderObject* o;
    if (!(o = nextSibling())) {
        o = parent();
        while (o && !o->nextSibling())
            o = o->parent();
        if (o)
            o = o->nextSibling();
    }

    return o;
}

RenderObject* RenderObject::nextInPreOrder(const RenderObject* stayWithin) const
{
    if (m_scion) { return m_scion->nextInPreOrder(stayWithin); }
    if (RenderObject* o = firstChildSlow())
        return o;

    return nextInPreOrderAfterChildren(stayWithin);
}

RenderObject* RenderObject::nextInPreOrderAfterChildren(const RenderObject* stayWithin) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (this == stayWithin)
        return nullptr;

    const RenderObject* current = this;
    RenderObject* next;
    while (!(next = current->nextSibling())) {
        current = current->parent();
        if (!current || current == stayWithin)
            return nullptr;
    }
    return next;
}

RenderObject* RenderObject::previousInPreOrder() const
{
    if (m_scion) { return m_scion->previousInPreOrder(); }
    if (RenderObject* o = previousSibling()) {
        while (RenderObject* last = o->lastChildSlow())
            o = last;
        return o;
    }

    return parent();
}

RenderObject* RenderObject::previousInPreOrder(const RenderObject* stayWithin) const
{
    if (m_scion) { return m_scion->previousInPreOrder(stayWithin); }
    if (this == stayWithin)
        return nullptr;

    return previousInPreOrder();
}

RenderObject* RenderObject::childAt(unsigned index) const
{
    if (m_scion) { return m_scion->childAt(index); }
    RenderObject* child = firstChildSlow();
    for (unsigned i = 0; child && i < index; i++)
        child = child->nextSibling();
    return child;
}

RenderObject* RenderObject::firstLeafChild() const
{
    if (m_scion) { return m_scion->firstLeafChild(); }
    RenderObject* r = firstChildSlow();
    while (r) {
        RenderObject* n = nullptr;
        n = r->firstChildSlow();
        if (!n)
            break;
        r = n;
    }
    return r;
}

RenderObject* RenderObject::lastLeafChild() const
{
    if (m_scion) { return m_scion->lastLeafChild(); }
    RenderObject* r = lastChildSlow();
    while (r) {
        RenderObject* n = nullptr;
        n = r->lastChildSlow();
        if (!n)
            break;
        r = n;
    }
    return r;
}

#if ENABLE(TEXT_AUTOSIZING)

// Non-recursive version of the DFS search.
RenderObject* RenderObject::traverseNext(const RenderObject* stayWithin, HeightTypeTraverseNextInclusionFunction inclusionFunction, int& currentDepth, int& newFixedDepth) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    BlockContentHeightType overflowType;

    // Check for suitable children.
    for (CheckedPtr child = firstChildSlow(); child; child = child->nextSibling()) {
        overflowType = inclusionFunction(*child);
        if (overflowType != FixedHeight) {
            currentDepth++;
            if (overflowType == OverflowHeight)
                newFixedDepth = currentDepth;
            ASSERT(!stayWithin || child->isDescendantOf(stayWithin));
            return child.get();
        }
    }

    if (this == stayWithin)
        return nullptr;

    // Now we traverse other nodes if they exist, otherwise
    // we go to the parent node and try doing the same.
    const RenderObject* n = this;
    while (n) {
        while (n && !n->nextSibling() && (!stayWithin || n->parent() != stayWithin)) {
            n = n->parent();
            currentDepth--;
        }
        if (!n)
            return nullptr;
        for (CheckedPtr sibling = n->nextSibling(); sibling; sibling = sibling->nextSibling()) {
            overflowType = inclusionFunction(*sibling);
            if (overflowType != FixedHeight) {
                if (overflowType == OverflowHeight)
                    newFixedDepth = currentDepth;
                ASSERT(!stayWithin || !n->nextSibling() || n->nextSibling()->isDescendantOf(stayWithin));
                return sibling.get();
            }
        }
        if (!stayWithin || n->parent() != stayWithin) {
            n = n->parent();
            currentDepth--;
        } else
            return nullptr;
    }
    return nullptr;
}

#endif // ENABLE(TEXT_AUTOSIZING)

RenderLayer* RenderObject::enclosingLayer() const
{
    if (m_scion) { return m_scion->enclosingLayer(); }
    for (auto& renderer : lineageOfType<RenderLayerModelObject>(*this)) {
        if (renderer.hasLayer())
            return renderer.layer();
    }
    return nullptr;
}

std::optional<bool> RenderObject::wasSkippedDuringLastLayoutDueToContentVisibility() const
{
    if (m_scion) { return m_scion->wasSkippedDuringLastLayoutDueToContentVisibility(); }
    return everHadLayout() ? std::make_optional(m_stateBitfields.hasFlag(StateFlag::WasSkippedDuringLastLayoutDueToContentVisibility)) : std::nullopt;
}

RenderBox& RenderObject::enclosingBox() const
{
    if (m_scion) { return m_scion->enclosingBox(); }
    return *lineageOfType<RenderBox>(const_cast<RenderObject&>(*this)).first();
}

RenderBoxModelObject& RenderObject::enclosingBoxModelObject() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return *lineageOfType<RenderBoxModelObject>(const_cast<RenderObject&>(*this)).first();
}

RenderBox* RenderObject::enclosingScrollableContainer() const
{
    if (m_scion) { return m_scion->enclosingScrollableContainer(); }
    // Walk up the container chain to find the scrollable container that contains
    // this RenderObject. The important thing here is that `container()` respects
    // the containing block chain for positioned elements. This is important because
    // scrollable overflow does not establish a new containing block for children.
    for (auto* candidate = container(); candidate; candidate = candidate->container()) {
        // Currently the RenderView can look like it has scrollable overflow, but we never
        // want to return this as our container. Instead we should use the root element.
        if (candidate->isRenderView())
            break;
        if (candidate->hasPotentiallyScrollableOverflow())
            return downcast<RenderBox>(candidate);
    }

    // If we reach the root, then the root element is the scrolling container.
    return document().documentElement() ? document().documentElement()->renderBox() : nullptr;
}

static inline bool objectIsRelayoutBoundary(const RenderElement* object)
{
    // FIXME: In future it may be possible to broaden these conditions in order to improve performance.
    if (object->isRenderView())
        return true;

    if (auto* textControl = dynamicDowncast<RenderTextControl>(*object)) {
        if (!textControl->isFlexItem() && !textControl->isGridItem()) {
            // Flexing type of layout systems may compute different size than what input's preferred width is which won't happen unless they run their layout as well.
            return true;
        }
    }

    if (object->shouldApplyLayoutContainment() && object->shouldApplySizeContainment())
        return true;

    if (object->isRenderOrLegacyRenderSVGRoot())
        return true;

    if (!object->hasNonVisibleOverflow())
        return false;

    if (object->document().settings().layerBasedSVGEngineEnabled() && object->isSVGLayerAwareRenderer())
        return false;

    if (object->style().width().isIntrinsicOrAuto() || object->style().height().isIntrinsicOrAuto() || object->style().height().isPercentOrCalculated())
        return false;

    // Table parts can't be relayout roots since the table is responsible for layouting all the parts.
    if (object->isTablePart())
        return false;

    return true;
}

void RenderObject::clearNeedsLayout(HadSkippedLayout hadSkippedLayout)
{
    if (m_scion) {
        m_scion->clearNeedsLayout(hadSkippedLayout);
        return;
    }
    // FIXME: Consider not setting the "ever had layout" bit to true when "hadSkippedLayout"
    setEverHadLayout();
    setHadSkippedLayout(hadSkippedLayout == HadSkippedLayout::Yes);

    if (auto* renderElement = dynamicDowncast<RenderElement>(*this))
        renderElement->setLayoutIdentifier(renderElement->view().frameView().layoutContext().layoutIdentifier());
    m_stateBitfields.clearFlag(StateFlag::NeedsLayout);
    setPosChildNeedsLayoutBit(false);
    setNeedsSimplifiedNormalFlowLayoutBit(false);
    setNormalChildNeedsLayoutBit(false);
    setOutOfFlowChildNeedsStaticPositionLayoutBit(false);
    setNeedsPositionedMovementLayoutBit(false);
#if ASSERT_ENABLED
    checkBlockPositionedObjectsNeedLayout();
#endif
}

void RenderObject::scheduleLayout(RenderElement* layoutRoot)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (auto* renderView = dynamicDowncast<RenderView>(layoutRoot))
        return renderView->protectedFrameView()->checkedLayoutContext()->scheduleLayout();

    if (layoutRoot && layoutRoot->isRooted())
        layoutRoot->view().protectedFrameView()->checkedLayoutContext()->scheduleSubtreeLayout(*layoutRoot);
}

static inline void setIsSimplifiedLayoutRootForLayerIfApplicable(RenderElement& renderElement)
{
    ASSERT(renderElement.isOutOfFlowPositioned());

    if (!renderElement.normalChildNeedsLayout())
        return;

    if (auto* renderer = dynamicDowncast<RenderLayerModelObject>(renderElement)) {
        if (auto* layer = renderer->layer())
            return layer->setIsSimplifiedLayoutRoot();
    }
    ASSERT_NOT_REACHED();
}

RenderElement* RenderObject::markContainingBlocksForLayout(RenderElement* layoutRoot)
{
    if (m_scion) { return m_scion->markContainingBlocksForLayout(layoutRoot); }
    ASSERT(!isSetNeedsLayoutForbidden());
    if (is<RenderView>(*this))
        return downcast<RenderElement>(this);

    CheckedPtr ancestor = container();

    bool simplifiedNormalFlowLayout = needsSimplifiedNormalFlowLayout() && !selfNeedsLayout() && !normalChildNeedsLayout();
    bool hasOutOfFlowPosition = isOutOfFlowPositioned();

    while (ancestor) {
        // FIXME: Remove this once we remove the special cases for counters, quotes and mathml calling setNeedsLayout during preferred width computation.
        SetLayoutNeededForbiddenScope layoutForbiddenScope(*ancestor, isSetNeedsLayoutForbidden());

        // Don't mark the outermost object of an unrooted subtree. That object will be
        // marked when the subtree is added to the document.
        CheckedPtr container = ancestor->container();
        if (!container && !ancestor->isRenderView()) {
            // Internal render tree shuffle.
            return { };
        }

        if (hasOutOfFlowPosition) {
            bool willSkipRelativelyPositionedInlines = !ancestor->isRenderBlock() || ancestor->isAnonymousBlock();
            // Skip relatively positioned inlines and anonymous blocks to get to the enclosing RenderBlock.
            while (ancestor && (!ancestor->isRenderBlock() || ancestor->isAnonymousBlock()))
                ancestor = ancestor->container();
            if (!ancestor || ancestor->posChildNeedsLayout())
                return { };
            if (willSkipRelativelyPositionedInlines)
                container = ancestor->container();
            ancestor->setPosChildNeedsLayoutBit(true);
            simplifiedNormalFlowLayout = true;
        } else if (simplifiedNormalFlowLayout) {
            if (ancestor->needsSimplifiedNormalFlowLayout())
                return { };
            ancestor->setNeedsSimplifiedNormalFlowLayoutBit(true);
        } else {
            if (ancestor->normalChildNeedsLayout())
                return { };
            ancestor->setNormalChildNeedsLayoutBit(true);
        }
        ASSERT(!ancestor->isSetNeedsLayoutForbidden());

        if (layoutRoot) {
            // Having a valid layout root also mean we should not stop at layout boundaries.
            if (ancestor == layoutRoot)
                return layoutRoot;
        } else if (objectIsRelayoutBoundary(ancestor.get()))
            return ancestor.get();

        hasOutOfFlowPosition = ancestor->isOutOfFlowPositioned();
        if (hasOutOfFlowPosition)
            setIsSimplifiedLayoutRootForLayerIfApplicable(*ancestor);
        ancestor = WTFMove(container);
    }
    return { };
}

#if ASSERT_ENABLED
void RenderObject::checkBlockPositionedObjectsNeedLayout()
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(!needsLayout());

    if (auto* renderBlock = dynamicDowncast<RenderBlock>(*this))
        renderBlock->checkPositionedObjectsNeedLayout();
}
#endif // ASSERT_ENABLED

void RenderObject::setPreferredLogicalWidthsDirty(bool shouldBeDirty, MarkingBehavior markParents)
{
    if (m_scion) {
        m_scion->setPreferredLogicalWidthsDirty(shouldBeDirty, markParents);
        return;
    }
    bool alreadyDirty = preferredLogicalWidthsDirty();
    m_stateBitfields.setFlag(StateFlag::PreferredLogicalWidthsDirty, shouldBeDirty);
    if (shouldBeDirty && !alreadyDirty && markParents == MarkContainingBlockChain && (isRenderText() || !style().hasOutOfFlowPosition()))
        invalidateContainerPreferredLogicalWidths();
}

void RenderObject::invalidateContainerPreferredLogicalWidths()
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    // In order to avoid pathological behavior when inlines are deeply nested, we do include them
    // in the chain that we mark dirty (even though they're kind of irrelevant).
    CheckedPtr ancestor = isRenderTableCell() ? containingBlock() : container();
    while (ancestor && !ancestor->preferredLogicalWidthsDirty()) {
        // Don't invalidate the outermost object of an unrooted subtree. That object will be
        // invalidated when the subtree is added to the document.
        CheckedPtr container = ancestor->isRenderTableCell() ? ancestor->containingBlock() : ancestor->container();
        if (!container && !ancestor->isRenderView())
            break;

        ancestor->m_stateBitfields.setFlag(StateFlag::PreferredLogicalWidthsDirty, true);
        if (ancestor->style().hasOutOfFlowPosition()) {
            // A positioned object has no effect on the min/max width of its containing block ever.
            // We can optimize this case and not go up any further.
            break;
        }
        ancestor = WTFMove(container);
    }
}

void RenderObject::setNeedsLayoutAndPrefWidthsRecalc()
{
    if (m_scion) {
        m_scion->setNeedsLayoutAndPrefWidthsRecalc();
        return;
    }
    setNeedsLayout();
    setPreferredLogicalWidthsDirty(true);
}

void RenderObject::invalidateBackgroundObscurationStatus()
{
    if (m_scion) {
        m_scion->invalidateBackgroundObscurationStatus();
        return;
    }
    if (!hasVisibleBoxDecorations())
        return;
    m_stateBitfields.setBoxDecorationState(BoxDecorationState::InvalidObscurationStatus);
}

void RenderObject::setLayerNeedsFullRepaint()
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(hasLayer());
    downcast<RenderLayerModelObject>(*this).checkedLayer()->setRepaintStatus(RepaintStatus::NeedsFullRepaint);
}

void RenderObject::setLayerNeedsFullRepaintForPositionedMovementLayout()
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(hasLayer());
    downcast<RenderLayerModelObject>(*this).checkedLayer()->setRepaintStatus(RepaintStatus::NeedsFullRepaintForPositionedMovementLayout);
}

static inline RenderBlock* nearestNonAnonymousContainingBlockIncludingSelf(RenderElement* renderer)
{
    while (renderer && (!is<RenderBlock>(*renderer) || renderer->isAnonymousBlock()))
        renderer = renderer->containingBlock();
    return downcast<RenderBlock>(renderer);
}

RenderBlock* RenderObject::containingBlockForPositionType(PositionType positionType, const RenderObject& renderer)
{
    if (positionType == PositionType::Static || positionType == PositionType::Relative || positionType == PositionType::Sticky) {
        auto containingBlockForObjectInFlow = [&] {
            auto* ancestor = renderer.parent();
            while (ancestor && ((ancestor->isInline() && !ancestor->isReplacedOrInlineBlock()) || !ancestor->isRenderBlock()))
                ancestor = ancestor->parent();
            return downcast<RenderBlock>(ancestor);
        };
        return containingBlockForObjectInFlow();
    }

    if (positionType == PositionType::Absolute) {
        auto containingBlockForAbsolutePosition = [&] {
            if (is<RenderInline>(renderer) && renderer.style().position() == PositionType::Relative) {
                // A relatively positioned RenderInline forwards its absolute positioned descendants to
                // its nearest non-anonymous containing block (to avoid having positioned objects list in RenderInlines).
                return nearestNonAnonymousContainingBlockIncludingSelf(renderer.parent());
            }
            CheckedPtr ancestor = renderer.parent();
            while (ancestor && !ancestor->canContainAbsolutelyPositionedObjects())
                ancestor = ancestor->parent();
            // Make sure we only return non-anonymous RenderBlock as containing block.
            return nearestNonAnonymousContainingBlockIncludingSelf(ancestor.get());
        };
        return containingBlockForAbsolutePosition();
    }

    if (positionType == PositionType::Fixed) {
        auto containingBlockForFixedPosition = [&] () -> RenderBlock* {
            CheckedPtr ancestor = renderer.parent();
            while (ancestor && !ancestor->canContainFixedPositionObjects()) {
                if (isInTopLayerOrBackdrop(ancestor->style(), ancestor->element()))
                    return &renderer.view();
                ancestor = ancestor->parent();
            }
            return nearestNonAnonymousContainingBlockIncludingSelf(ancestor.get());
        };
        return containingBlockForFixedPosition();
    }

    ASSERT_NOT_REACHED();
    return nullptr;
}

RenderBlock* RenderObject::containingBlock() const
{
    if (m_scion) { return m_scion->containingBlock(); }
    // FIXME: See https://bugs.webkit.org/show_bug.cgi?id=270977 for RenderLineBreak special treatment.
    if (is<RenderText>(*this) || is<RenderLineBreak>(*this))
        return containingBlockForPositionType(PositionType::Static, *this);

    auto containingBlockForRenderer = [](const auto& renderer) -> RenderBlock* {
        if (isInTopLayerOrBackdrop(renderer.style(), renderer.element()))
            return &renderer.view();
        return containingBlockForPositionType(renderer.style().position(), renderer);
    };

    if (!parent()) {
        if (auto* part = dynamicDowncast<RenderScrollbarPart>(*this)) {
            if (CheckedPtr scrollbarPart = part->rendererOwningScrollbar())
                return containingBlockForRenderer(*scrollbarPart);
            return nullptr;
        }
    }
    return containingBlockForRenderer(downcast<RenderElement>(*this));
}

CheckedPtr<RenderBlock> RenderObject::checkedContainingBlock() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return containingBlock();
}

void RenderObject::addPDFURLRect(const PaintInfo& paintInfo, const LayoutPoint& paintOffset) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    Vector<LayoutRect> focusRingRects;
    addFocusRingRects(focusRingRects, paintOffset, paintInfo.paintContainer);
    LayoutRect urlRect = unionRect(focusRingRects);

    if (urlRect.isEmpty())
        return;

    RefPtr element = dynamicDowncast<Element>(node());
    if (!element || !element->isLink())
        return;

    const AtomString& href = element->getAttribute(hrefAttr);
    if (href.isNull())
        return;

    if (paintInfo.context().supportsInternalLinks()) {
        String outAnchorName;
        RefPtr linkTarget = element->findAnchorElementForLink(outAnchorName);
        if (linkTarget) {
            paintInfo.context().setDestinationForRect(outAnchorName, urlRect);
            return;
        }
    }

    paintInfo.context().setURLForRect(element->protectedDocument()->completeURL(href), urlRect);
}

#if PLATFORM(IOS_FAMILY)
// This function is similar in spirit to RenderText::absoluteRectsForRange, but returns rectangles
// which are annotated with additional state which helps iOS draw selections in its unique way.
// No annotations are added in this class.
// FIXME: Move to RenderText with absoluteRectsForRange()?
void RenderObject::collectSelectionGeometries(Vector<SelectionGeometry>& geometries, unsigned start, unsigned end)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    Vector<FloatQuad> quads;

    if (!firstChildSlow()) {
        // FIXME: WebKit's position for an empty span after a BR is incorrect, so we can't trust 
        // quads for them. We don't need selection geometries for those anyway though, since they 
        // are just empty containers. See <https://bugs.webkit.org/show_bug.cgi?id=49358>.
        CheckedPtr previous = previousSibling();
        RefPtr node = this->node();
        if (!previous || !previous->isBR() || !node || !node->isContainerNode() || !isInline()) {
            // For inline elements we don't use absoluteQuads, since it takes into account continuations and leads to wrong results.
            absoluteQuadsForSelection(quads);
        }
    } else {
        unsigned offset = start;
        for (CheckedPtr child = childAt(start); child && offset < end; child = child->nextSibling(), ++offset)
            child->absoluteQuads(quads);
    }

    for (auto& quad : quads)
        geometries.append(SelectionGeometry(quad, HTMLElement::selectionRenderingBehavior(protectedNode().get()), isHorizontalWritingMode(), checkedView()->pageNumberForBlockProgressionOffset(quad.enclosingBoundingBox().x())));
}
#endif

IntRect RenderObject::absoluteBoundingBoxRectIgnoringTransforms() const
{
    if (m_scion) { return m_scion->absoluteBoundingBoxRect(false, nullptr); }
    return absoluteBoundingBoxRect(false);
}

IntRect RenderObject::absoluteBoundingBoxRect(bool useTransforms, bool* wasFixed) const
{
    if (m_scion) { return m_scion->absoluteBoundingBoxRect(useTransforms, wasFixed); }
    if (useTransforms) {
        Vector<FloatQuad> quads;
        absoluteQuads(quads, wasFixed);
        return enclosingIntRect(unitedBoundingBoxes(quads)).toRectWithExtentsClippedToNumericLimits();
    }

    FloatPoint absPos = localToAbsolute(FloatPoint(), { } /* ignore transforms */, wasFixed);
    Vector<LayoutRect> rects;
    boundingRects(rects, flooredLayoutPoint(absPos));

    size_t n = rects.size();
    if (!n)
        return IntRect();

    LayoutRect result = unionRect(rects);
    return snappedIntRect(result).toRectWithExtentsClippedToNumericLimits();
}

void RenderObject::absoluteFocusRingQuads(Vector<FloatQuad>& quads)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    Vector<LayoutRect> rects;
    // FIXME: addFocusRingRects() needs to be passed this transform-unaware
    // localToAbsolute() offset here because RenderInline::addFocusRingRects()
    // implicitly assumes that. This doesn't work correctly with transformed
    // descendants.
    FloatPoint absolutePoint = localToAbsolute();
    addFocusRingRects(rects, flooredLayoutPoint(absolutePoint));
    float deviceScaleFactor = document().deviceScaleFactor();
    for (auto rect : rects) {
        rect.moveBy(LayoutPoint(-absolutePoint));
        quads.append(localToAbsoluteQuad(FloatQuad(snapRectToDevicePixels(rect, deviceScaleFactor))));
    }
}

void RenderObject::addAbsoluteRectForLayer(LayoutRect& result)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (hasLayer())
        result.unite(absoluteBoundingBoxRectIgnoringTransforms());

    auto* renderElement = dynamicDowncast<RenderElement>(*this);
    if (!renderElement)
        return;

    for (CheckedRef child : childrenOfType<RenderObject>(*renderElement))
        child->addAbsoluteRectForLayer(result);
}

// FIXME: change this to use the subtreePaint terminology
LayoutRect RenderObject::paintingRootRect(LayoutRect& topLevelRect)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    LayoutRect result = absoluteBoundingBoxRectIgnoringTransforms();
    topLevelRect = result;
    if (auto* renderElement = dynamicDowncast<RenderElement>(*this)) {
        for (CheckedRef child : childrenOfType<RenderObject>(*renderElement))
            child->addAbsoluteRectForLayer(result);
    }
    return result;
}

const RenderStyle& RenderObject::outlineStyleForRepaint() const
{
    if (m_scion) { return m_scion->outlineStyleForRepaint(); }
    return style();
}

static inline bool canRelyOnAncestorLayerFullRepaint(const RenderObject& rendererToRepaint, const RenderLayer& ancestorLayer)
{
    auto* renderElement = dynamicDowncast<RenderElement>(rendererToRepaint);
    if (!renderElement || !renderElement->hasSelfPaintingLayer())
        return true;
    return ancestorLayer.renderer().hasNonVisibleOverflow();
}

RenderObject::RepaintContainerStatus RenderObject::containerForRepaint() const
{
    if (m_scion) { return m_scion->containerForRepaint(); }
    CheckedPtr<const RenderLayerModelObject> repaintContainer;
    auto fullRepaintAlreadyScheduled = false;

    if (view().usesCompositing()) {
        if (CheckedPtr parentLayer = enclosingLayer()) {
            auto compLayerStatus = parentLayer->enclosingCompositingLayerForRepaint();
            if (compLayerStatus.layer) {
                repaintContainer = &compLayerStatus.layer->renderer();
                fullRepaintAlreadyScheduled = compLayerStatus.fullRepaintAlreadyScheduled && canRelyOnAncestorLayerFullRepaint(*this, *compLayerStatus.layer);
            }
        }
    }
    if (view().hasSoftwareFilters()) {
        if (CheckedPtr parentLayer = enclosingLayer()) {
            if (CheckedPtr enclosingFilterLayer = parentLayer->enclosingFilterLayer()) {
                fullRepaintAlreadyScheduled = parentLayer->needsFullRepaint() && canRelyOnAncestorLayerFullRepaint(*this, *parentLayer);
                return { fullRepaintAlreadyScheduled, &enclosingFilterLayer->renderer() };
            }
        }
    }

    // If we have a flow thread, then we need to do individual repaints within the RenderFragmentContainers instead.
    // Return the flow thread as a repaint container in order to create a chokepoint that allows us to change
    // repainting to do individual region repaints.
    if (CheckedPtr parentRenderFragmentedFlow = enclosingFragmentedFlow()) {
        // If we have already found a repaint container then we will repaint into that container only if it is part of the same
        // flow thread. Otherwise we will need to catch the repaint call and send it to the flow thread.
        CheckedPtr repaintContainerFragmentedFlow = repaintContainer ? repaintContainer->enclosingFragmentedFlow() : nullptr;
        if (!repaintContainerFragmentedFlow || repaintContainerFragmentedFlow != parentRenderFragmentedFlow)
            repaintContainer = WTFMove(parentRenderFragmentedFlow);
    }
    return { fullRepaintAlreadyScheduled, WTFMove(repaintContainer) };
}

void RenderObject::propagateRepaintToParentWithOutlineAutoIfNeeded(const RenderLayerModelObject& repaintContainer, const LayoutRect& repaintRect) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (!hasOutlineAutoAncestor())
        return;

    // FIXME: We should really propagate only when the child renderer sticks out.
    bool repaintRectNeedsConverting = false;
    // Issue repaint on the renderer with outline: auto.
    for (CheckedPtr renderer = this; renderer; renderer = renderer->parent()) {
        CheckedPtr originalRenderer = renderer;
        if (CheckedPtr previousMultiColumnSet = dynamicDowncast<RenderMultiColumnSet>(renderer->previousSibling()); previousMultiColumnSet && !renderer->isLegend()) {
            CheckedPtr enclosingMultiColumnFlow = previousMultiColumnSet->multiColumnFlow();
            CheckedPtr renderMultiColumnPlaceholder = enclosingMultiColumnFlow->findColumnSpannerPlaceholder(downcast<RenderBox>(renderer.get()));
            ASSERT(renderMultiColumnPlaceholder);
            renderer = WTFMove(renderMultiColumnPlaceholder);
        }

        bool rendererHasOutlineAutoAncestor = renderer->hasOutlineAutoAncestor() || originalRenderer->hasOutlineAutoAncestor();
        ASSERT(rendererHasOutlineAutoAncestor
            || originalRenderer->outlineStyleForRepaint().outlineStyleIsAuto() == OutlineIsAuto::On
            || (is<RenderBoxModelObject>(*renderer) && downcast<RenderBoxModelObject>(*renderer).isContinuation()));
        if (originalRenderer == &repaintContainer && rendererHasOutlineAutoAncestor)
            repaintRectNeedsConverting = true;
        if (rendererHasOutlineAutoAncestor)
            continue;
        // Issue repaint on the correct repaint container.
        LayoutRect adjustedRepaintRect = repaintRect;
        adjustedRepaintRect.inflate(originalRenderer->outlineStyleForRepaint().outlineSize());
        if (!repaintRectNeedsConverting)
            repaintContainer.repaintRectangle(adjustedRepaintRect);
        else if (CheckedPtr rendererWithOutline = dynamicDowncast<RenderLayerModelObject>(originalRenderer.get())) {
            adjustedRepaintRect = LayoutRect(repaintContainer.localToContainerQuad(FloatRect(adjustedRepaintRect), rendererWithOutline.get()).boundingBox());
            rendererWithOutline->repaintRectangle(adjustedRepaintRect);
        }
        return;
    }
    ASSERT_NOT_REACHED();
}

void RenderObject::repaintUsingContainer(SingleThreadWeakPtr<const RenderLayerModelObject>&& repaintContainer, const LayoutRect& r, bool shouldClipToLayer) const
{
    if (m_scion)
    {
        m_scion->repaintUsingContainer(std::move(repaintContainer), r, shouldClipToLayer);
        return;
    }
    if (r.isEmpty())
        return;

    if (!repaintContainer)
        repaintContainer = &view();

    if (CheckedPtr fragmentedFlow = dynamicDowncast<RenderFragmentedFlow>(*repaintContainer)) {
        fragmentedFlow->repaintRectangleInFragments(r);
        return;
    }

    if (!repaintContainer)
        return;

    propagateRepaintToParentWithOutlineAutoIfNeeded(*repaintContainer, r);

    if (repaintContainer->hasFilter() && repaintContainer->layer() && repaintContainer->layer()->requiresFullLayerImageForFilters()) {
        repaintContainer->checkedLayer()->setFilterBackendNeedsRepaintingInRect(r);
        return;
    }

    if (repaintContainer->isRenderView()) {
        CheckedRef view = this->view();
        ASSERT(repaintContainer == view.ptr());
        bool viewHasCompositedLayer = view->isComposited();
        if (!viewHasCompositedLayer || view->layer()->backing()->paintsIntoWindow()) {
            LayoutRect rect = r;
            if (viewHasCompositedLayer && view->layer()->transform())
                rect = LayoutRect(view->layer()->transform()->mapRect(snapRectToDevicePixels(rect, document().deviceScaleFactor())));
            view->repaintViewRectangle(rect);
            return;
        }
    }

    if (view().usesCompositing()) {
        ASSERT(repaintContainer->isComposited());
        repaintContainer->checkedLayer()->setBackingNeedsRepaintInRect(r, shouldClipToLayer ? GraphicsLayer::ClipToLayer : GraphicsLayer::DoNotClipToLayer);
    }
}

static inline bool fullRepaintIsScheduled(const RenderObject& renderer)
{
    if (!renderer.view().usesCompositing() && !renderer.document().ownerElement())
        return false;
    for (CheckedPtr ancestorLayer = renderer.enclosingLayer(); ancestorLayer; ancestorLayer = ancestorLayer->paintOrderParent()) {
        if (ancestorLayer->needsFullRepaint())
            return canRelyOnAncestorLayerFullRepaint(renderer, *ancestorLayer);
    }
    return false;
}

void RenderObject::issueRepaint(std::optional<LayoutRect> partialRepaintRect, ClipRepaintToLayer clipRepaintToLayer, ForceRepaint forceRepaint, std::optional<LayoutBoxExtent> additionalRepaintOutsets) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    auto repaintContainer = containerForRepaint();
    if (!repaintContainer.renderer)
        repaintContainer = { fullRepaintIsScheduled(*this), &view() };

    if (repaintContainer.fullRepaintIsScheduled && forceRepaint == ForceRepaint::No)
        return;

    LayoutRect repaintRect;

    if (partialRepaintRect) {
        repaintRect = computeRectForRepaint(*partialRepaintRect, repaintContainer.renderer.get());
        if (additionalRepaintOutsets)
            repaintRect.expand(*additionalRepaintOutsets);
    } else
        repaintRect = clippedOverflowRectForRepaint(repaintContainer.renderer.get());

    repaintUsingContainer(repaintContainer.renderer.get(), repaintRect, clipRepaintToLayer == ClipRepaintToLayer::Yes);
}

void RenderObject::repaint(ForceRepaint forceRepaint) const
{
    if (m_scion) {
        m_scion->repaint(forceRepaint);
        return;
    }
    ASSERT(isDescendantOf(&view()) || is<RenderScrollbarPart>(this) || is<RenderReplica>(this));

    if (view().printing())
        return;
    issueRepaint({ }, ClipRepaintToLayer::No, forceRepaint);
}

void RenderObject::repaintRectangle(const LayoutRect& repaintRect, bool shouldClipToLayer) const
{
    if (m_scion) {
        m_scion->repaintRectangle(repaintRect, shouldClipToLayer);
        return;
    }
    ASSERT(isDescendantOf(&view()) || is<RenderScrollbarPart>(this));
    return repaintRectangle(repaintRect, shouldClipToLayer ? ClipRepaintToLayer::Yes : ClipRepaintToLayer::No, ForceRepaint::No);
}

void RenderObject::repaintRectangle(const LayoutRect& repaintRect, ClipRepaintToLayer shouldClipToLayer, ForceRepaint forceRepaint, std::optional<LayoutBoxExtent> additionalRepaintOutsets) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(isDescendantOf(&view()) || is<RenderScrollbarPart>(this) || is<RenderReplica>(this));

    if (view().printing())
        return;
    // FIXME: layoutDelta needs to be applied in parts before/after transforms and
    // repaint containers. https://bugs.webkit.org/show_bug.cgi?id=23308
    auto dirtyRect = repaintRect;
    dirtyRect.move(view().frameView().layoutContext().layoutDelta());
    issueRepaint(dirtyRect, shouldClipToLayer, forceRepaint, additionalRepaintOutsets);
}

void RenderObject::repaintSlowRepaintObject() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(isDescendantOf(&view()) || is<RenderScrollbarPart>(this) || is<RenderReplica>(this));

    CheckedRef view = this->view();
    if (view->printing())
        return;

    CheckedPtr repaintContainer = containerForRepaint().renderer;

    bool shouldClipToLayer = true;
    IntRect repaintRect;
    // If this is the root background, we need to check if there is an extended background rect. If
    // there is, then we should not allow painting to clip to the layer size.
    if (isDocumentElementRenderer() || isBody()) {
        shouldClipToLayer = !view->frameView().hasExtendedBackgroundRectForPainting();
        repaintRect = snappedIntRect(view->backgroundRect());
    } else
        repaintRect = snappedIntRect(clippedOverflowRectForRepaint(repaintContainer.get()));

    repaintUsingContainer(repaintContainer.get(), repaintRect, shouldClipToLayer);
}

IntRect RenderObject::pixelSnappedAbsoluteClippedOverflowRect() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return snappedIntRect(absoluteClippedOverflowRectForRepaint());
}
    
LayoutRect RenderObject::rectWithOutlineForRepaint(const RenderLayerModelObject* repaintContainer, LayoutUnit outlineWidth) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    LayoutRect r(clippedOverflowRectForRepaint(repaintContainer));
    r.inflate(outlineWidth);
    return r;
}

auto RenderObject::localRectsForRepaint(RepaintOutlineBounds) const -> RepaintRects
{
    ASSERT_NOT_REACHED();
    return { };
}

auto RenderObject::rectsForRepaintingAfterLayout(const RenderLayerModelObject* repaintContainer, RepaintOutlineBounds repaintOutlineBounds) const -> RepaintRects
{
    if (m_scion) { return m_scion->rectsForRepaintingAfterLayout(repaintContainer, repaintOutlineBounds); }
    auto localRects = localRectsForRepaint(repaintOutlineBounds);
    if (localRects.clippedOverflowRect.isEmpty())
        return { };

    auto result = computeRects(localRects, repaintContainer, visibleRectContextForRepaint());
    if (result.outlineBoundsRect)
        result.outlineBoundsRect = LayoutRect(snapRectToDevicePixels(*result.outlineBoundsRect, document().deviceScaleFactor()));

    return result;
}

LayoutRect RenderObject::clippedOverflowRect(const RenderLayerModelObject* repaintContainer, VisibleRectContext context) const
{
    if (m_scion) { return m_scion->clippedOverflowRect(repaintContainer, context); }
    auto repaintRects = localRectsForRepaint(RepaintOutlineBounds::No);
    if (repaintRects.clippedOverflowRect.isEmpty())
        return { };

    return computeRects(repaintRects, repaintContainer, context).clippedOverflowRect;
}

LayoutRect RenderObject::computeRectForRepaint(const LayoutRect& rect, const RenderLayerModelObject* repaintContainer) const
{
    if (m_scion) { return m_scion->computeRectForRepaint(rect, repaintContainer); }
    return computeRects({ rect }, repaintContainer, visibleRectContextForRepaint()).clippedOverflowRect;
}

auto RenderObject::computeRects(const RepaintRects& rects, const RenderLayerModelObject* repaintContainer, VisibleRectContext context) const -> RepaintRects
{
    if (m_scion) { return m_scion->computeRects(rects, repaintContainer, context); }
    auto result = computeVisibleRectsInContainer(rects, repaintContainer, context);
    RELEASE_ASSERT(result);
    return *result;
}

FloatRect RenderObject::computeFloatRectForRepaint(const FloatRect& rect, const RenderLayerModelObject* repaintContainer) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    auto result = computeFloatVisibleRectInContainer(rect, repaintContainer, visibleRectContextForRepaint());
    RELEASE_ASSERT(result);
    return *result;
}

auto RenderObject::computeVisibleRectsInContainer(const RepaintRects& rects, const RenderLayerModelObject* container, VisibleRectContext context) const -> std::optional<RepaintRects>
{
    if (m_scion) { return m_scion->computeVisibleRectsInContainer(rects, container, context); }
    if (container == this)
        return rects;

    CheckedPtr parent = this->parent();
    if (!parent)
        return rects;

    auto adjustedRects = rects;
    if (parent->hasNonVisibleOverflow()) {
        bool isEmpty = !downcast<RenderLayerModelObject>(*parent).applyCachedClipAndScrollPosition(adjustedRects, container, context);
        if (isEmpty) {
            if (context.options.contains(VisibleRectContextOption::UseEdgeInclusiveIntersection))
                return std::nullopt;
            return adjustedRects;
        }
    }
    return parent->computeVisibleRectsInContainer(adjustedRects, container, context);
}

std::optional<FloatRect> RenderObject::computeFloatVisibleRectInContainer(const FloatRect&, const RenderLayerModelObject*, VisibleRectContext) const
{
    ASSERT_NOT_REACHED();
    return FloatRect();
}

#if ENABLE(TREE_DEBUGGING)

static void outputRenderTreeLegend(TextStream& stream)
{
    stream.nextLine();
    stream << "(B)lock/(I)nline/I(N)line-block, (A)bsolute/Fi(X)ed/(R)elative/Stic(K)y, (F)loating, (O)verflow clip, Anon(Y)mous, (G)enerated, has(L)ayer, hasLayer(S)crollableArea, (C)omposited, Content-visibility:(H)idden/(A)uto, (S)kipped content, (+)Dirty style, (+)Dirty layout";
    stream.nextLine();
}

void RenderObject::showNodeTreeForThis() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (RefPtr node = this->node())
        node->showTreeForThis();
}

void RenderObject::showRenderTreeForThis() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    CheckedPtr root = this;
    while (root->parent())
        root = root->parent();
    TextStream stream(TextStream::LineMode::MultipleLine, TextStream::Formatting::SVGStyleRect);
    outputRenderTreeLegend(stream);
    root->outputRenderSubTreeAndMark(stream, this, 1);
    WTFLogAlways("%s", stream.release().utf8().data());
}

void RenderObject::showLineTreeForThis() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    auto* blockFlow = dynamicDowncast<RenderBlockFlow>(*this);
    if (!blockFlow)
        return;
    TextStream stream(TextStream::LineMode::MultipleLine, TextStream::Formatting::SVGStyleRect);
    outputRenderTreeLegend(stream);
    outputRenderObject(stream, false, 1);
    blockFlow->outputLineTreeAndMark(stream, nullptr, 2);
    WTFLogAlways("%s", stream.release().utf8().data());
}

static const RenderFragmentedFlow* enclosingFragmentedFlowFromRenderer(const RenderObject* renderer)
{
    if (!renderer)
        return nullptr;

    if (renderer->fragmentedFlowState() == RenderObject::FragmentedFlowState::NotInsideFlow)
        return nullptr;

    if (auto* block = dynamicDowncast<RenderBlock>(*renderer))
        return block->cachedEnclosingFragmentedFlow();

    return nullptr;
}

void RenderObject::outputRegionsInformation(TextStream& stream) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (CheckedPtr renderFlagmentedFlow = dynamicDowncast<RenderFragmentedFlow>(*this)) {
        auto fragmentContainers = renderFlagmentedFlow->renderFragmentContainerList();

        stream << " [fragment containers ";
        bool first = true;
        for (const auto& fragment : fragmentContainers) {
            if (!first)
                stream << ", ";
            first = false;
            stream << &fragment;
        }
        stream << "]";
    }

    CheckedPtr fragmentedFlow = enclosingFragmentedFlowFromRenderer(this);

    if (!fragmentedFlow) {
        // Only the boxes have region range information.
        // Try to get the flow thread containing block information
        // from the containing block of this box.
        if (is<RenderBox>(*this))
            fragmentedFlow = enclosingFragmentedFlowFromRenderer(checkedContainingBlock().get());
    }

    if (!fragmentedFlow)
        return;

    auto* box = dynamicDowncast<RenderBox>(*this);
    if (!box)
        return;

    RenderFragmentContainer* startContainer = nullptr;
    RenderFragmentContainer* endContainer = nullptr;
    fragmentedFlow->getFragmentRangeForBox(*box, startContainer, endContainer);
    stream << " [spans fragment containers in flow " << fragmentedFlow.get() << " from " << startContainer << " to " << endContainer << "]";
}

void RenderObject::outputRenderObject(TextStream& stream, bool mark, int depth) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (isInlineBlockOrInlineTable())
        stream << "N";
    else if (isInline())
        stream << "I";
    else
        stream << "B";

    if (isPositioned()) {
        if (isRelativelyPositioned())
            stream << "R";
        else if (isStickilyPositioned())
            stream << "K";
        else if (isOutOfFlowPositioned()) {
            if (isAbsolutelyPositioned())
                stream << "A";
            else
                stream << "X";
        }
    } else
        stream << "-";

    if (isFloating())
        stream << "F";
    else
        stream << "-";

    if (hasNonVisibleOverflow())
        stream << "O";
    else
        stream << "-";

    if (isAnonymous())
        stream << "Y";
    else
        stream << "-";

    if (isPseudoElement() || isAnonymous())
        stream << "G";
    else
        stream << "-";

    if (hasLayer()) {
        stream << "L";
        if (downcast<RenderLayerModelObject>(*this).layer()->scrollableArea())
            stream << "S";
        else
            stream << "-";
    } else
        stream << "--";

    if (isComposited())
        stream << "C";
    else
        stream << "-";

    auto contentVisibility = style().contentVisibility();
    if (contentVisibility == ContentVisibility::Hidden)
        stream << "H";
    else if (contentVisibility == ContentVisibility::Auto)
        stream << "A";
    else
        stream << "-";

    if (isSkippedContent())
        stream << "S";
    else
        stream << "-";

    stream << " ";

    if (node() && node()->needsStyleRecalc())
        stream << "+";
    else
        stream << "-";

    if (needsLayout())
        stream << "+";
    else
        stream << "-";

    int printedCharacters = 0;
    if (mark) {
        stream << "*";
        ++printedCharacters;
    }

    while (++printedCharacters <= depth * 2)
        stream << " ";

    if (node())
        stream << node()->nodeName().utf8().data() << " ";

    ASCIILiteral name = renderName();
    StringView nameView { name };
    // FIXME: Renderer's name should not include property value listing.
    int pos = nameView.find('(');
    if (pos > 0)
        stream << nameView.left(pos - 1);
    else
        stream << nameView;

    if (style().pseudoElementType() != PseudoId::None)
        stream << " (::" << style().pseudoElementType() << ")";

    if (auto* renderBox = dynamicDowncast<RenderBox>(*this)) {
        FloatRect boxRect = renderBox->frameRect();
        if (renderBox->isInFlowPositioned())
            boxRect.move(renderBox->offsetForInFlowPosition());
        stream << " " << boxRect;
    } else if (auto* renderSVGModelObject = dynamicDowncast<RenderSVGModelObject>(*this)) {
        ASSERT(!renderSVGModelObject->isInFlowPositioned());
        stream << " " << renderSVGModelObject->frameRectEquivalent();
    } else if (auto* renderInline = dynamicDowncast<RenderInline>(*this); renderInline && isInFlowPositioned()) {
        FloatSize inlineOffset = renderInline->offsetForInFlowPosition();
        stream << "  (" << inlineOffset.width() << ", " << inlineOffset.height() << ")";
    }

    stream << " renderer (" << this << ")";
    stream << " layout box (" << layoutBox() << ")";

    if (node())
        stream << " node (" << node() << ")";

    if (auto* renderText = dynamicDowncast<RenderText>(*this)) {
        auto value = renderText->text();
        stream << " length->(" << value.length() << ")";

        value = makeStringByReplacingAll(value, '\\', "\\\\"_s);
        value = makeStringByReplacingAll(value, '\n', "\\n"_s);

        const int maxPrintedLength = 80;
        if (value.length() > maxPrintedLength) {
            auto substring = StringView(value).left(maxPrintedLength);
            stream << " \"" << substring.utf8().data() << "\"...";
        } else
            stream << " \"" << value.utf8().data() << "\"";
    }

    if (auto* renderer = dynamicDowncast<RenderBoxModelObject>(*this)) {
        if (renderer->continuation())
            stream << " continuation->(" << renderer->continuation() << ")";
    }

    if (auto* box = dynamicDowncast<RenderBox>(*this)) {
        if (box->hasRenderOverflow()) {
            auto layoutOverflow = box->layoutOverflowRect();
            stream << " (layout overflow " << layoutOverflow.x() << "," << layoutOverflow.y() << " " << layoutOverflow.width() << "x" << layoutOverflow.height() << ")";
            
            if (box->hasVisualOverflow()) {
                auto visualOverflow = box->visualOverflowRect();
                stream << " (visual overflow " << visualOverflow.x() << "," << visualOverflow.y() << " " << visualOverflow.width() << "x" << visualOverflow.height() << ")";
            }
        }
    }

    if (auto* renderSVGModelObject = dynamicDowncast<RenderSVGModelObject>(*this)) {
        if (renderSVGModelObject->hasVisualOverflow()) {
            auto visualOverflow = renderSVGModelObject->visualOverflowRectEquivalent();
            stream << " (visual overflow " << visualOverflow.x() << "," << visualOverflow.y() << " " << visualOverflow.width() << "x" << visualOverflow.height() << ")";
        }
    }

    if (auto* multicolSet = dynamicDowncast<RenderMultiColumnSet>(*this))
        stream << " (column count " << multicolSet->computedColumnCount() << ", size " << multicolSet->computedColumnWidth() << "x" << multicolSet->computedColumnHeight() << ", gap " << multicolSet->columnGap() << ")";

    outputRegionsInformation(stream);

    if (needsLayout()) {
        stream << " layout->";
        if (selfNeedsLayout())
            stream << "[self]";
        if (normalChildNeedsLayout())
            stream << "[normal child]";
        if (posChildNeedsLayout())
            stream << "[positioned child]";
        if (needsSimplifiedNormalFlowLayout())
            stream << "[simplified]";
        if (needsPositionedMovementLayout())
            stream << "[positioned movement]";
        if (outOfFlowChildNeedsStaticPositionLayout())
            stream << "[out of flow child needs parent layout]";
    }
    stream << " layout id->";
    if (auto* renderElement = dynamicDowncast<RenderElement>(*this))
        stream << "[" << renderElement->layoutIdentifier() << "]";
    else
        stream << "[n/a]";
    stream.nextLine();
}

void RenderObject::outputRenderSubTreeAndMark(TextStream& stream, const RenderObject* markedObject, int depth) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    outputRenderObject(stream, markedObject == this, depth);

    if (auto* blockFlow = dynamicDowncast<RenderBlockFlow>(*this)) {
        blockFlow->outputFloatingObjects(stream, depth + 1);
        blockFlow->outputLineTreeAndMark(stream, nullptr, depth + 1);
    }

    for (CheckedPtr child = firstChildSlow(); child; child = child->nextSibling())
        child->outputRenderSubTreeAndMark(stream, markedObject, depth + 1);
}

#endif // NDEBUG

FloatPoint RenderObject::localToAbsolute(const FloatPoint& localPoint, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    if (m_scion) { return m_scion->localToAbsolute(localPoint, mode, wasFixed); }
    TransformState transformState(TransformState::ApplyTransformDirection, localPoint);
    mapLocalToContainer(nullptr, transformState, mode | ApplyContainerFlip, wasFixed);
    transformState.flatten();
    
    return transformState.lastPlanarPoint();
}

std::unique_ptr<TransformationMatrix> RenderObject::viewTransitionTransform() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    // Compute the accumulated local to absolute TransformationMatrix, using the
    // 'TrackSVGCTMMatrix' option. This computes a single matrix, applying flatten()
    // to the matrix at 3d rendering context boundaries.
    TransformState transformState(TransformState::ApplyTransformDirection, FloatPoint { });
    transformState.setTransformMatrixTracking(TransformState::TrackSVGCTMMatrix);
    OptionSet<MapCoordinatesMode> mode { UseTransforms, ApplyContainerFlip };
    mapLocalToContainer(nullptr, transformState, mode, nullptr);
    transformState.flatten();
    return transformState.releaseTrackedTransform();
}

FloatPoint RenderObject::absoluteToLocal(const FloatPoint& containerPoint, OptionSet<MapCoordinatesMode> mode) const
{
    if (m_scion) { return m_scion->absoluteToLocal(containerPoint, mode); }
    TransformState transformState(TransformState::UnapplyInverseTransformDirection, containerPoint);
    mapAbsoluteToLocalPoint(mode, transformState);
    transformState.flatten();
    
    return transformState.lastPlanarPoint();
}

FloatQuad RenderObject::localToAbsoluteQuad(const FloatQuad& quad, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    if (m_scion) { return m_scion->localToAbsoluteQuad(quad, mode, wasFixed); }
    return localToContainerQuad(quad, nullptr, mode, wasFixed);
}

FloatQuad RenderObject::absoluteToLocalQuad(const FloatQuad& quad, OptionSet<MapCoordinatesMode> mode) const
{
    if (m_scion) { return m_scion->absoluteToLocalQuad(quad, mode); }
    TransformState transformState(TransformState::UnapplyInverseTransformDirection, quad.boundingBox().center(), quad);
    mapAbsoluteToLocalPoint(mode, transformState);
    transformState.flatten();
    return transformState.lastPlanarQuad();
}

void RenderObject::mapLocalToContainer(const RenderLayerModelObject* ancestorContainer, TransformState& transformState, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    if (m_scion) {
        m_scion->mapLocalToContainer(ancestorContainer, transformState, mode, wasFixed);
        return;
    }
    if (ancestorContainer == this)
        return;

    CheckedPtr parent = this->parent();
    if (!parent)
        return;

    // FIXME: this should call offsetFromContainer to share code, but I'm not sure it's ever called.
    LayoutPoint centerPoint(transformState.mappedPoint());
    if (auto* parentAsBox = dynamicDowncast<RenderBox>(*parent)) {
        if (mode.contains(ApplyContainerFlip)) {
            if (parentAsBox->style().isFlippedBlocksWritingMode())
                transformState.move(parentAsBox->flipForWritingMode(LayoutPoint(transformState.mappedPoint())) - centerPoint);
            mode.remove(ApplyContainerFlip);
        }
        transformState.move(-toLayoutSize(parentAsBox->scrollPosition()));
    }

    parent->mapLocalToContainer(ancestorContainer, transformState, mode, wasFixed);
}

const RenderObject* RenderObject::pushMappingToContainer(const RenderLayerModelObject* ancestorToStopAt, RenderGeometryMap& geometryMap) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT_UNUSED(ancestorToStopAt, ancestorToStopAt != this);

    CheckedPtr container = parent();
    if (!container)
        return nullptr;

    // FIXME: this should call offsetFromContainer to share code, but I'm not sure it's ever called.
    LayoutSize offset;
    if (auto* box = dynamicDowncast<RenderBox>(*container))
        offset = -toLayoutSize(box->scrollPosition());

    geometryMap.push(this, offset, false);
    
    return container.get();
}

void RenderObject::mapAbsoluteToLocalPoint(OptionSet<MapCoordinatesMode> mode, TransformState& transformState) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (CheckedPtr parent = this->parent()) {
        parent->mapAbsoluteToLocalPoint(mode, transformState);
        if (auto* box = dynamicDowncast<RenderBox>(*parent))
            transformState.move(toLayoutSize(box->scrollPosition()));
    }
}

bool RenderObject::shouldUseTransformFromContainer(const RenderObject* containerObject) const
{
    if (m_scion) { return m_scion->shouldUseTransformFromContainer(containerObject); }
    if (isTransformed())
        return true;
    if (containerObject && containerObject->style().hasPerspective())
        return containerObject == parent();
    return false;
}

// FIXME: Now that it's no longer passed a container maybe this should be renamed?
void RenderObject::getTransformFromContainer(const LayoutSize& offsetInContainer, TransformationMatrix& transform) const
{
    if (m_scion) { m_scion->getTransformFromContainer(offsetInContainer, transform); return; }
    transform.makeIdentity();
    transform.translate(offsetInContainer.width(), offsetInContainer.height());
    CheckedPtr<RenderLayer> layer;
    if (hasLayer() && (layer = downcast<RenderLayerModelObject>(*this).layer()) && layer->transform())
        transform.multiply(layer->currentTransform());

    CheckedPtr perspectiveObject = parent();

    if (perspectiveObject && perspectiveObject->hasLayer() && perspectiveObject->style().hasPerspective()) {
        // Perpsective on the container affects us, so we have to factor it in here.
        ASSERT(perspectiveObject->hasLayer());
        FloatPoint perspectiveOrigin = downcast<RenderLayerModelObject>(*perspectiveObject).layer()->perspectiveOrigin();

        TransformationMatrix perspectiveMatrix;
        perspectiveMatrix.applyPerspective(perspectiveObject->style().usedPerspective());
        
        transform.translateRight3d(-perspectiveOrigin.x(), -perspectiveOrigin.y(), 0);
        transform = perspectiveMatrix * transform;
        transform.translateRight3d(perspectiveOrigin.x(), perspectiveOrigin.y(), 0);
    }
}

void RenderObject::pushOntoTransformState(TransformState& transformState, OptionSet<MapCoordinatesMode> mode, const RenderLayerModelObject* repaintContainer, const RenderElement* container, const LayoutSize& offsetInContainer, bool containerSkipped) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    bool preserve3D = mode.contains(UseTransforms) && participatesInPreserve3D();
    if (mode.contains(UseTransforms) && shouldUseTransformFromContainer(container)) {
        TransformationMatrix matrix;
        getTransformFromContainer(offsetInContainer, matrix);
        transformState.applyTransform(matrix, preserve3D ? TransformState::AccumulateTransform : TransformState::FlattenTransform);
    } else
        transformState.move(offsetInContainer.width(), offsetInContainer.height(), preserve3D ? TransformState::AccumulateTransform : TransformState::FlattenTransform);

    if (containerSkipped) {
        // There can't be a transform between repaintContainer and container, because transforms create containers, so it should be safe
        // to just subtract the delta between the repaintContainer and container.
        LayoutSize containerOffset = repaintContainer->offsetFromAncestorContainer(*container);
        transformState.move(-containerOffset.width(), -containerOffset.height(), preserve3D ? TransformState::AccumulateTransform : TransformState::FlattenTransform);
    }
}

void RenderObject::pushOntoGeometryMap(RenderGeometryMap& geometryMap, const RenderLayerModelObject* repaintContainer, RenderElement* container, bool containerSkipped) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    bool isFixedPos = isFixedPositioned();
    LayoutSize adjustmentForSkippedAncestor;
    if (containerSkipped) {
        // There can't be a transform between repaintContainer and container, because transforms create containers, so it should be safe
        // to just subtract the delta between the ancestor and container.
        adjustmentForSkippedAncestor = -repaintContainer->offsetFromAncestorContainer(*container);
    }

    bool offsetDependsOnPoint = false;
    LayoutSize containerOffset = offsetFromContainer(*container, LayoutPoint(), &offsetDependsOnPoint);

    bool preserve3D = participatesInPreserve3D();
    if (shouldUseTransformFromContainer(container) && (geometryMap.mapCoordinatesFlags() & UseTransforms)) {
        TransformationMatrix t;
        getTransformFromContainer(containerOffset, t);
        t.translateRight(adjustmentForSkippedAncestor.width(), adjustmentForSkippedAncestor.height());

        geometryMap.push(this, t, preserve3D, offsetDependsOnPoint, isFixedPos, isTransformed());
    } else {
        containerOffset += adjustmentForSkippedAncestor;
        geometryMap.push(this, containerOffset, preserve3D, offsetDependsOnPoint, isFixedPos, isTransformed());
    }
}

FloatQuad RenderObject::localToContainerQuad(const FloatQuad& localQuad, const RenderLayerModelObject* container, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    if (m_scion) { return m_scion->localToContainerQuad(localQuad, container, mode, wasFixed); }
    // Track the point at the center of the quad's bounding box. As mapLocalToContainer() calls offsetFromContainer(),
    // it will use that point as the reference point to decide which column's transform to apply in multiple-column blocks.
    TransformState transformState(TransformState::ApplyTransformDirection, localQuad.boundingBox().center(), localQuad);
    mapLocalToContainer(container, transformState, mode | ApplyContainerFlip, wasFixed);
    transformState.flatten();
    
    return transformState.lastPlanarQuad();
}

FloatPoint RenderObject::localToContainerPoint(const FloatPoint& localPoint, const RenderLayerModelObject* container, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    if (m_scion) { return m_scion->localToContainerPoint(localPoint, container, mode, wasFixed); }
    TransformState transformState(TransformState::ApplyTransformDirection, localPoint);
    mapLocalToContainer(container, transformState, mode | ApplyContainerFlip, wasFixed);
    transformState.flatten();

    return transformState.lastPlanarPoint();
}

LayoutSize RenderObject::offsetFromContainer(RenderElement& container, const LayoutPoint&, bool* offsetDependsOnPoint) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(&container == this->container());

    LayoutSize offset;
    if (auto* box = dynamicDowncast<RenderBox>(container))
        offset -= toLayoutSize(box->scrollPosition());

    if (offsetDependsOnPoint)
        *offsetDependsOnPoint = is<RenderFragmentedFlow>(container);

    return offset;
}

LayoutSize RenderObject::offsetFromAncestorContainer(const RenderElement& container) const
{
    if (m_scion) { return m_scion->offsetFromAncestorContainer(container); }
    LayoutSize offset;
    LayoutPoint referencePoint;
    CheckedPtr currentContainer = this;
    do {
        CheckedPtr nextContainer = currentContainer->container();
        ASSERT(nextContainer);  // This means we reached the top without finding container.
        if (!nextContainer)
            break;
        ASSERT(!currentContainer->isTransformed());
        LayoutSize currentOffset = currentContainer->offsetFromContainer(*nextContainer, referencePoint);
        offset += currentOffset;
        referencePoint.move(currentOffset);
        currentContainer = WTFMove(nextContainer);
    } while (currentContainer != &container);

    return offset;
}

bool RenderObject::participatesInPreserve3D() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return hasLayer() && downcast<RenderLayerModelObject>(*this).layer()->participatesInPreserve3D();
}

HostWindow* RenderObject::hostWindow() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return view().frameView().root() ? view().frameView().root()->hostWindow() : nullptr;
}

bool RenderObject::isRooted() const
{
    if (m_scion) { return m_scion->isRooted(); }
    return isDescendantOf(&view());
}

Node* RenderObject::node() const
{
    if (m_scion) { return m_scion->node(); }
    if (isAnonymous())
        return nullptr;
    return m_node.ptr();
}

Node* RenderObject::nonPseudoNode() const
{
    if (m_scion) { return m_scion->nonPseudoNode(); }
    return isPseudoElement() ? nullptr : node();
}

static inline RenderElement* containerForElement(const RenderObject& renderer, const RenderLayerModelObject* repaintContainer, bool* repaintContainerSkipped)
{
    // This method is extremely similar to containingBlock(), but with a few notable
    // exceptions.
    // (1) For normal flow elements, it just returns the parent.
    // (2) For absolute positioned elements, it will return a relative positioned inline, while
    // containingBlock() skips to the non-anonymous containing block.
    // This does mean that computePositionedLogicalWidth and computePositionedLogicalHeight have to use container().
    // FIXME: See https://bugs.webkit.org/show_bug.cgi?id=270977 for RenderLineBreak special treatment.
    if (!is<RenderElement>(renderer) || is<RenderText>(renderer) || is<RenderLineBreak>(renderer))
        return renderer.parent();

    auto* renderElement = dynamicDowncast<RenderElement>(renderer);
    if (!renderElement) {
        ASSERT_NOT_REACHED();
        return renderer.parent();
    }
    auto updateRepaintContainerSkippedFlagIfApplicable = [&] {
        if (!repaintContainerSkipped)
            return;
        *repaintContainerSkipped = false;
        if (repaintContainer == &renderElement->view())
            return;
        for (auto& ancestor : ancestorsOfType<RenderElement>(*renderElement)) {
            if (repaintContainer == &ancestor) {
                *repaintContainerSkipped = true;
                break;
            }
        }
    };
    if (isInTopLayerOrBackdrop(renderElement->style(), renderElement->element())) {
        updateRepaintContainerSkippedFlagIfApplicable();
        return &renderElement->view();
    }
    auto position = renderElement->style().position();
    if (position == PositionType::Static || position == PositionType::Relative || position == PositionType::Sticky)
        return renderElement->parent();
    CheckedPtr parent = renderElement->parent();
    if (position == PositionType::Absolute) {
        for (; parent && !parent->canContainAbsolutelyPositionedObjects(); parent = parent->parent()) {
            if (repaintContainerSkipped && repaintContainer == parent)
                *repaintContainerSkipped = true;
        }
        return parent.get();
    }
    for (; parent && !parent->canContainFixedPositionObjects(); parent = parent->parent()) {
        if (isInTopLayerOrBackdrop(parent->style(), parent->element())) {
            updateRepaintContainerSkippedFlagIfApplicable();
            return &renderElement->view();
        }
        if (repaintContainerSkipped && repaintContainer == parent)
            *repaintContainerSkipped = true;
    }
    return parent.get();
}

RenderElement* RenderObject::container() const
{
    if (m_scion) { return m_scion->container(); }
    return containerForElement(*this, nullptr, nullptr);
}

RenderElement* RenderObject::container(const RenderLayerModelObject* repaintContainer, bool& repaintContainerSkipped) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    repaintContainerSkipped = false;
    return containerForElement(*this, repaintContainer, &repaintContainerSkipped);
}

bool RenderObject::isExcludedAndPlacedInBorder() const
{
    if (m_scion) { return m_scion->isExcludedAndPlacedInBorder(); }
    return isExcludedFromNormalLayout() && isLegend();
}

bool RenderObject::hasLayer() const {
    if (m_scion) { return m_scion->hasLayer(); }
    return m_stateBitfields.hasFlag(StateFlag::HasLayer);
}

bool RenderObject::hasVisibleBoxDecorations() const
{
    if (m_scion) { return m_scion->hasVisibleBoxDecorations(); }
    return m_stateBitfields.boxDecorationState() != BoxDecorationState::None;
}

bool RenderObject::isSelectionBorder() const
{
    if (m_scion) { return m_scion->isSelectionBorder(); }
    HighlightState st = selectionState();
    return st == HighlightState::Start
        || st == HighlightState::End
        || st == HighlightState::Both
        || view().selection().start() == this
        || view().selection().end() == this;
}

void RenderObject::setCapturedInViewTransition(bool captured)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (capturedInViewTransition() != captured) {
        m_stateBitfields.setFlag(StateFlag::CapturedInViewTransition, captured);

        CheckedPtr<RenderLayer> layerToInvalidate;
        if (isDocumentElementRenderer())
            layerToInvalidate = view().layer();
        else if (hasLayer())
            layerToInvalidate = downcast<RenderLayerModelObject>(*this).layer();

        if (layerToInvalidate) {
            layerToInvalidate->setNeedsPostLayoutCompositingUpdate();

            // Invalidate transform applied by `RenderLayerBacking::updateTransform`.
            layerToInvalidate->setNeedsCompositingGeometryUpdate();
        }
    }
}

void RenderObject::willBeDestroyed()
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(!m_parent);
    ASSERT(renderTreeBeingDestroyed() || !is<RenderElement>(*this) || !view().frameView().hasSlowRepaintObject(downcast<RenderElement>(*this)));

    if (CheckedPtr cache = document().existingAXObjectCache())
        cache->remove(this);

    if (RefPtr node = this->node()) {
        // FIXME: Continuations should be anonymous.
        ASSERT(!node->renderer() || node->renderer() == this || (is<RenderElement>(*this) && downcast<RenderElement>(*this).isContinuation()));
        if (node->renderer() == this)
            node->setRenderer(nullptr);
    }

    removeRareData();
}

void RenderObject::insertedIntoTree()
{
    if (m_scion) {
        m_scion->insertedIntoTree();
        return;
    }
    // FIXME: We should ASSERT(isRooted()) here but generated content makes some out-of-order insertion.
    if (!isFloating() && parent()->isSVGRenderer() && parent()->childrenInline())
        checkedParent()->dirtyLineFromChangedChild();
}

void RenderObject::willBeRemovedFromTree()
{
    if (m_scion) {
        m_scion->willBeRemovedFromTree();
        return;
    }
    // FIXME: We should ASSERT(isRooted()) but we have some out-of-order removals which would need to be fixed first.
    // Update cached boundaries in SVG renderers, if a child is removed.
    checkedParent()->invalidateCachedBoundaries();
}

void RenderObject::destroy()
{
    if (m_scion) {
        m_scion->destroy();
        if (auto* widgetRenderer = dynamicDowncast<RenderWidget>(*this)) {
            widgetRenderer->deref();
            return;
        }
        delete this;
        return;
    }
    RELEASE_ASSERT(!m_parent);
    RELEASE_ASSERT(!m_next);
    RELEASE_ASSERT(!m_previous);
    RELEASE_ASSERT(!m_stateBitfields.hasFlag(StateFlag::BeingDestroyed));

    m_stateBitfields.setFlag(StateFlag::BeingDestroyed);

    willBeDestroyed();

    if (auto* widgetRenderer = dynamicDowncast<RenderWidget>(*this)) {
        widgetRenderer->deref();
        return;
    }
    delete this;
}

Position RenderObject::positionForPoint(const LayoutPoint& point, HitTestSource source)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    // FIXME: This should just create a Position object instead (webkit.org/b/168566). 
    return positionForPoint(point, source, nullptr).deepEquivalent();
}

VisiblePosition RenderObject::positionForPoint(const LayoutPoint&, HitTestSource, const RenderFragmentContainer*)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return createVisiblePosition(caretMinOffset(), Affinity::Downstream);
}

bool RenderObject::isComposited() const
{
    if (m_scion) { return m_scion->isComposited(); }
    return hasLayer() && downcast<RenderLayerModelObject>(*this).layer()->isComposited();
}

bool RenderObject::hitTest(const HitTestRequest& request, HitTestResult& result, const HitTestLocation& locationInContainer, const LayoutPoint& accumulatedOffset, HitTestFilter hitTestFilter)
{
    if (m_scion) { return m_scion->hitTest(request, result, locationInContainer, accumulatedOffset, hitTestFilter); }
    bool inside = false;
    if (hitTestFilter != HitTestSelf) {
        // First test the foreground layer (lines and inlines).
        inside = nodeAtPoint(request, result, locationInContainer, accumulatedOffset, HitTestForeground);

        // Test floats next.
        if (!inside)
            inside = nodeAtPoint(request, result, locationInContainer, accumulatedOffset, HitTestFloat);

        // Finally test to see if the mouse is in the background (within a child block's background).
        if (!inside)
            inside = nodeAtPoint(request, result, locationInContainer, accumulatedOffset, HitTestChildBlockBackgrounds);
    }

    // See if the mouse is inside us but not any of our descendants
    if (hitTestFilter != HitTestDescendants && !inside)
        inside = nodeAtPoint(request, result, locationInContainer, accumulatedOffset, HitTestBlockBackground);

    return inside;
}

Node* RenderObject::nodeForHitTest() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    auto* node = this->node();
    // If we hit the anonymous renderers inside generated content we should
    // actually hit the generated content so walk up to the PseudoElement.
    if (!node && parent() && parent()->isBeforeOrAfterContent()) {
        for (auto* renderer = parent(); renderer && !node; renderer = renderer->parent())
            node = renderer->element();
    }
    return node;
}

RefPtr<Node> RenderObject::protectedNodeForHitTest() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return nodeForHitTest();
}

void RenderObject::updateHitTestResult(HitTestResult& result, const LayoutPoint& point)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (result.innerNode())
        return;

    if (RefPtr node = nodeForHitTest()) {
        result.setInnerNode(node.get());
        if (!result.innerNonSharedNode())
            result.setInnerNonSharedNode(node.get());
        result.setLocalPoint(point);
    }
}

bool RenderObject::nodeAtPoint(const HitTestRequest&, HitTestResult&, const HitTestLocation& /*locationInContainer*/, const LayoutPoint& /*accumulatedOffset*/, HitTestAction)
{
    return false;
}

int RenderObject::innerLineHeight() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return style().computedLineHeight();
}

int RenderObject::caretMinOffset() const
{
    return 0;
}

int RenderObject::caretMaxOffset() const
{
    if (m_scion) { return m_scion->caretMaxOffset(); }
    if (isReplacedOrInlineBlock())
        return node() ? std::max(1U, node()->countChildNodes()) : 1;
    if (isHR())
        return 1;
    return 0;
}

int RenderObject::previousOffset(int current) const
{
    if (m_scion) { return m_scion->previousOffset(current); }
    return current - 1;
}

int RenderObject::previousOffsetForBackwardDeletion(int current) const
{
    if (m_scion) { return m_scion->previousOffsetForBackwardDeletion(current); }
    return current - 1;
}

int RenderObject::nextOffset(int current) const
{
    if (m_scion) { return m_scion->nextOffset(current); }
    return current + 1;
}

void RenderObject::imageChanged(CachedImage* image, const IntRect* rect)
{
    if (m_scion) {
        m_scion->imageChanged(image, rect);
        return;
    }
    imageChanged(static_cast<WrappedImagePtr>(image), rect);
}

RenderBoxModelObject* RenderObject::offsetParent() const
{
    if (m_scion) { return m_scion->offsetParent(); }
    // If any of the following holds true return null and stop this algorithm:
    // A is the root element.
    // A is the HTML body element.
    // The computed value of the position property for element A is fixed.
    if (isDocumentElementRenderer() || isBody() || isFixedPositioned())
        return nullptr;

    // If A is an area HTML element which has a map HTML element somewhere in the ancestor
    // chain return the nearest ancestor map HTML element and stop this algorithm.
    // FIXME: Implement!
    
    // Return the nearest ancestor element of A for which at least one of the following is
    // true and stop this algorithm if such an ancestor is found:
    //     * The element is a containing block of absolutely-positioned descendants (regardless
    //       of whether there are any absolutely-positioned descendants).
    //     * It is the HTML body element.
    //     * The computed value of the position property of A is static and the ancestor
    //       is one of the following HTML elements: td, th, or table.
    //     * Our own extension: if there is a difference in the effective zoom

    bool skipTables = isPositioned();
    float currZoom = style().usedZoom();
    CheckedPtr current = parent();
    while (current && (!current->element() || (!current->canContainAbsolutelyPositionedObjects() && !current->isBody()))) {
        RefPtr element = current->element();
        if (!skipTables && element && (is<HTMLTableElement>(*element) || is<HTMLTableCellElement>(*element)))
            break;
 
        float newZoom = current->style().usedZoom();
        if (currZoom != newZoom)
            break;
        currZoom = newZoom;
        current = current->parent();
    }

    return dynamicDowncast<RenderBoxModelObject>(current.get());
}

VisiblePosition RenderObject::createVisiblePosition(int offset, Affinity affinity) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    // If this is a non-anonymous renderer in an editable area, then it's simple.
    if (RefPtr node = nonPseudoNode()) {
        if (!node->hasEditableStyle()) {
            // If it can be found, we prefer a visually equivalent position that is editable. 
            Position position = makeDeprecatedLegacyPosition(node.get(), offset);
            Position candidate = position.downstream(CanCrossEditingBoundary);
            if (candidate.deprecatedNode()->hasEditableStyle())
                return VisiblePosition(candidate, affinity);
            candidate = position.upstream(CanCrossEditingBoundary);
            if (candidate.deprecatedNode()->hasEditableStyle())
                return VisiblePosition(candidate, affinity);
        }
        // FIXME: Eliminate legacy editing positions
        return VisiblePosition(makeDeprecatedLegacyPosition(node.get(), offset), affinity);
    }

    // We don't want to cross the boundary between editable and non-editable
    // regions of the document, but that is either impossible or at least
    // extremely unlikely in any normal case because we stop as soon as we
    // find a single non-anonymous renderer.

    // Find a nearby non-anonymous renderer.
    CheckedPtr child = this;
    while (CheckedPtr parent = child->parent()) {
        // Find non-anonymous content after.
        CheckedPtr renderer = child;
        while ((renderer = renderer->nextInPreOrder(parent.get()))) {
            if (RefPtr node = renderer->nonPseudoNode())
                return firstPositionInOrBeforeNode(node.get());
        }

        // Find non-anonymous content before.
        renderer = child;
        while ((renderer = renderer->previousInPreOrder())) {
            if (renderer == parent)
                break;
            if (RefPtr node = renderer->nonPseudoNode())
                return lastPositionInOrAfterNode(node.get());
        }

        // Use the parent itself unless it too is anonymous.
        if (RefPtr element = parent->nonPseudoElement())
            return firstPositionInOrBeforeNode(element.get());

        // Repeat at the next level up.
        child = WTFMove(parent);
    }

    // Everything was anonymous. Give up.
    return VisiblePosition();
}

VisiblePosition RenderObject::createVisiblePosition(const Position& position) const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (position.isNotNull())
        return VisiblePosition(position);

    ASSERT(!node());
    return createVisiblePosition(0, Affinity::Downstream);
}

CursorDirective RenderObject::getCursor(const LayoutPoint&, Cursor&) const
{
    return SetCursorBasedOnStyle;
}

bool RenderObject::useDarkAppearance() const
{
    if (m_scion) { return m_scion->useDarkAppearance(); }
    return document().useDarkAppearance(&style());
}

OptionSet<StyleColorOptions> RenderObject::styleColorOptions() const
{
    if (m_scion)
        return m_scion->styleColorOptions();
    return document().styleColorOptions(&style());
}

RefPtr<Node> RenderObject::protectedNode() const
{
    if (m_scion) { return m_scion->node(); }
    return node();
}

void RenderObject::setSelectionStateIfNeeded(HighlightState state)
{
    if (m_scion) {
        m_scion->setSelectionStateIfNeeded(state);
        return;
    }
    if (selectionState() == state)
        return;

    setSelectionState(state);
}

void RenderObject::setSelectionState(HighlightState state)
{
    if (m_scion) {
        m_scion->setSelectionState(state);
        return;
    }
    m_stateBitfields.setSelectionState(state);
}

bool RenderObject::canUpdateSelectionOnRootLineBoxes()
{
    if (m_scion) { return m_scion->canUpdateSelectionOnRootLineBoxes(); }
    if (needsLayout())
        return false;

    CheckedPtr containingBlock = this->containingBlock();
    return containingBlock ? !containingBlock->needsLayout() : true;
}

// We only create "generated" child renderers like one for first-letter if:
// - the firstLetterBlock can have children in the DOM and
// - the block doesn't have any special assumption on its text children.
// This correctly prevents form controls from having such renderers.
bool RenderObject::canHaveGeneratedChildren() const
{
    if (m_scion) { return m_scion->canHaveGeneratedChildren(); }
    return canHaveChildren();
}

Node* RenderObject::generatingNode() const
{
    if (m_scion)
        return m_scion->generatingNode();
    return isPseudoElement() ? generatingPseudoHostElement() : node();
}

Node* RenderObject::generatingPseudoHostElement() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    return downcast<PseudoElement>(*node()).hostElement();
}

void RenderObject::setNeedsBoundariesUpdate()
{
}

LayoutRect RenderObject::absoluteClippedOverflowRectForRenderTreeAsText() const
{
    if (m_scion) { return m_scion->clippedOverflowRect(nullptr, visibleRectContextForRenderTreeAsText()); }
    return clippedOverflowRect(nullptr, visibleRectContextForRenderTreeAsText());
}

bool RenderObject::usesBoundaryCaching() const
{
    if (m_scion) { return m_scion->usesBoundaryCaching(); }
    // Use the same bit for UsesBoundaryCaching so that clang collapse two comparisons into one.
    ASSERT(enumToUnderlyingType(ReplacedFlag::UsesBoundaryCaching) == enumToUnderlyingType(SVGModelObjectFlag::UsesBoundaryCaching));
    return (m_typeSpecificFlags.kind() == TypeSpecificFlags::Kind::Replaced && m_typeSpecificFlags.replacedFlags().contains(ReplacedFlag::UsesBoundaryCaching))
        || (m_typeSpecificFlags.kind() == TypeSpecificFlags::Kind::SVGModelObject && m_typeSpecificFlags.svgFlags().contains(SVGModelObjectFlag::UsesBoundaryCaching));
}

void RenderObject::invalidateCachedBoundaries()
{
    if (m_scion) {
        m_scion->invalidateCachedBoundaries();
        return;
    }
    for (CheckedPtr renderer = this; renderer && renderer->isSVGRenderer(); renderer = renderer->parent()) {
        if (renderer->usesBoundaryCaching()) {
            renderer->setNeedsBoundariesUpdate();
            break;
        }
    }
}

FloatRect RenderObject::objectBoundingBox() const
{
    ASSERT_NOT_REACHED();
    return FloatRect();
}

FloatRect RenderObject::strokeBoundingBox() const
{
    ASSERT_NOT_REACHED();
    return FloatRect();
}

// Returns the smallest rectangle enclosing all of the painted content
// respecting clipping, masking, filters, opacity, stroke-width and markers
FloatRect RenderObject::repaintRectInLocalCoordinates(RepaintRectCalculation) const
{
    ASSERT_NOT_REACHED();
    return FloatRect();
}

AffineTransform RenderObject::localTransform() const
{
    return AffineTransform();
}

const AffineTransform& RenderObject::localToParentTransform() const
{
    return identity;
}

bool RenderObject::nodeAtFloatPoint(const HitTestRequest&, HitTestResult&, const FloatPoint&, HitTestAction)
{
    ASSERT_NOT_REACHED();
    return false;
}

bool RenderObject::hasIntrinsicAspectRatio() const
{
    if (m_scion) { return m_scion->hasIntrinsicAspectRatio(); }
    return isReplacedOrInlineBlock() && (isImage() || isRenderVideo() || isRenderHTMLCanvas() || isRenderViewTransitionCapture());
}

RenderFragmentedFlow* RenderObject::locateEnclosingFragmentedFlow() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    CheckedPtr containingBlock = this->containingBlock();
    return containingBlock ? containingBlock->enclosingFragmentedFlow() : nullptr;
}

void RenderObject::setHasReflection(bool hasReflection)
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (hasReflection || hasRareData())
        ensureRareData().hasReflection = hasReflection;
}

void RenderObject::setFragmentedFlowState(FragmentedFlowState state)
{
    if (m_scion) {
        m_scion->setFragmentedFlowState(state);
        return;
    }
    m_stateBitfields.setFragmentedFlowState(state);
}

void RenderObject::setHasOutlineAutoAncestor(bool hasOutlineAutoAncestor)
{
    if (m_scion) {
        m_scion->setHasOutlineAutoAncestor(hasOutlineAutoAncestor);
        return;
    }
    if (hasOutlineAutoAncestor || hasRareData())
        ensureRareData().hasOutlineAutoAncestor = hasOutlineAutoAncestor;
}

RenderObject::RareDataMap& RenderObject::rareDataMap()
{
    static NeverDestroyed<RareDataMap> map;
    return map;
}

const RenderObject::RenderObjectRareData& RenderObject::rareData() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    ASSERT(hasRareData());
    return *rareDataMap().get(*this);
}

RenderObject::RenderObjectRareData& RenderObject::ensureRareData()
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    m_stateBitfields.setFlag(StateFlag::HasRareData);
    return *rareDataMap().ensure(*this, [] { return makeUnique<RenderObjectRareData>(); }).iterator->value;
}

void RenderObject::removeRareData()
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    if (!hasRareData())
        return;
    rareDataMap().remove(*this);
    m_stateBitfields.clearFlag(StateFlag::HasRareData);
}

RenderObject::RenderObjectRareData::RenderObjectRareData() = default;
RenderObject::RenderObjectRareData::~RenderObjectRareData() = default;

bool RenderObject::hasNonEmptyVisibleRectRespectingParentFrames() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    auto enclosingFrameRenderer = [] (const RenderObject& renderer) {
        auto* ownerElement = renderer.document().ownerElement();
        return ownerElement ? ownerElement->renderer() : nullptr;
    };

    auto hasEmptyVisibleRect = [] (const RenderObject& renderer) {
        VisibleRectContext context { false, false, { VisibleRectContextOption::UseEdgeInclusiveIntersection, VisibleRectContextOption::ApplyCompositedClips }};
        CheckedRef box = renderer.enclosingBoxModelObject();
        auto clippedBounds = box->computeVisibleRectsInContainer({ box->borderBoundingBox() }, &box->view(), context);
        return !clippedBounds || clippedBounds->clippedOverflowRect.isEmpty();
    };

    for (CheckedPtr renderer = this; renderer; renderer = enclosingFrameRenderer(*renderer)) {
        if (hasEmptyVisibleRect(*renderer))
            return true;
    }

    return false;
}

bool RenderObject::isFloatingOrOutOfFlowPositioned() const
{
    if (m_scion) { return m_scion->isFloatingOrOutOfFlowPositioned(); }
    return (isFloating() || isOutOfFlowPositioned());
}

bool RenderObject::isInFlow() const
{
    if (m_scion) { return m_scion->isInFlow(); }
    return !isFloatingOrOutOfFlowPositioned();
}

RenderObject::HighlightState RenderObject::selectionState() const
{
    if (m_scion) { return m_scion->selectionState(); }
    return m_stateBitfields.selectionState();
}

Vector<FloatQuad> RenderObject::absoluteTextQuads(const SimpleRange& range, OptionSet<RenderObject::BoundingRectBehavior> behavior)
{
    Vector<FloatQuad> quads;
    for (Ref node : intersectingNodes(range)) {
        CheckedPtr renderer = node->renderer();
        if (!renderer)
            continue;
        if (auto* lineBreakRenderer = dynamicDowncast<RenderLineBreak>(*renderer); lineBreakRenderer && lineBreakRenderer->isBR())
            lineBreakRenderer->absoluteQuads(quads);
        else if (auto* renderText = dynamicDowncast<RenderText>(*renderer)) {
            auto offsetRange = characterDataOffsetRange(range, downcast<CharacterData>(node.get()));
            quads.appendVector(renderText->absoluteQuadsForRange(offsetRange.start, offsetRange.end, behavior));
        }
    }
    return quads;
}

static Vector<FloatRect> absoluteRectsForRangeInText(const SimpleRange& range, Text& node, OptionSet<RenderObject::BoundingRectBehavior> behavior)
{
    CheckedPtr renderer = node.renderer();
    if (!renderer)
        return { };

    auto offsetRange = characterDataOffsetRange(range, node);
    auto textQuads = renderer->absoluteQuadsForRange(offsetRange.start, offsetRange.end, behavior);

    if (behavior.contains(RenderObject::BoundingRectBehavior::RespectClipping)) {
        auto absoluteClippedOverflowRect = renderer->absoluteClippedOverflowRectForRepaint();
        return WTF::compactMap(textQuads, [&](auto& quad) -> std::optional<FloatRect> {
            auto clippedRect = intersection(quad.boundingBox(), absoluteClippedOverflowRect);
            if (!clippedRect.isEmpty())
                return clippedRect;
            return std::nullopt;
        });
    }

    return boundingBoxes(textQuads);
}

// FIXME: This should return Vector<FloatRect> like the other similar functions.
// FIXME: Find a way to share with absoluteTextQuads rather than repeating so much of the logic from that function.
Vector<IntRect> RenderObject::absoluteTextRects(const SimpleRange& range, OptionSet<BoundingRectBehavior> behavior)
{
    ASSERT(!behavior.contains(BoundingRectBehavior::UseVisibleBounds));
    ASSERT(!behavior.contains(BoundingRectBehavior::IgnoreTinyRects));
    Vector<LayoutRect> rects;
    for (Ref node : intersectingNodes(range)) {
        CheckedPtr renderer = node->renderer();
        if (auto* lineBreakRenderer = dynamicDowncast<RenderLineBreak>(renderer.get()); lineBreakRenderer && lineBreakRenderer->isBR())
            lineBreakRenderer->boundingRects(rects, flooredLayoutPoint(renderer->localToAbsolute()));
        else if (auto* textNode = dynamicDowncast<Text>(node.get())) {
            for (auto& rect : absoluteRectsForRangeInText(range, *textNode, behavior))
                rects.append(LayoutRect { rect });
        }
    }

    return WTF::map(rects, [](auto& layoutRect) {
        return enclosingIntRect(layoutRect);
    });
}

static RefPtr<Node> nodeAfter(const BoundaryPoint& point)
{
    if (RefPtr node = point.container->traverseToChildAt(point.offset + 1))
        return node;
    return point.container.ptr();
}

enum class CoordinateSpace { Client, Absolute };

static Vector<FloatRect> borderAndTextRects(const SimpleRange& range, CoordinateSpace space, OptionSet<RenderObject::BoundingRectBehavior> behavior)
{
    Vector<FloatRect> rects;

    range.start.protectedDocument()->updateLayoutIgnorePendingStylesheets();

    bool useVisibleBounds = behavior.contains(RenderObject::BoundingRectBehavior::UseVisibleBounds);

    HashSet<RefPtr<Element>> selectedElementsSet;
    for (Ref node : intersectingNodesWithDeprecatedZeroOffsetStartQuirk(range)) {
        if (RefPtr element = dynamicDowncast<Element>(WTFMove(node)))
            selectedElementsSet.add(element.releaseNonNull());
    }

    // Don't include elements at the end of the range that are only partially selected.
    // FIXME: What about the start of the range? The asymmetry here does not make sense. Seems likely this logic is not quite right in other respects, too.
    if (RefPtr lastNode = nodeAfter(range.end)) {
        for (auto& ancestor : lineageOfType<Element>(*lastNode))
            selectedElementsSet.remove(&ancestor);
    }

    constexpr OptionSet<RenderObject::VisibleRectContextOption> visibleRectOptions = {
        RenderObject::VisibleRectContextOption::UseEdgeInclusiveIntersection,
        RenderObject::VisibleRectContextOption::ApplyCompositedClips,
        RenderObject::VisibleRectContextOption::ApplyCompositedContainerScrolls
    };

    for (Ref node : intersectingNodesWithDeprecatedZeroOffsetStartQuirk(range)) {
        auto* element = dynamicDowncast<Element>(node.get());
        if (element && selectedElementsSet.contains(element) && (useVisibleBounds || !node->parentElement() || !selectedElementsSet.contains(node->parentElement()))) {
            if (CheckedPtr renderer = element->renderBoxModelObject()) {
                if (useVisibleBounds) {
                    auto localBounds = renderer->borderBoundingBox();
                    auto rootClippedBounds = renderer->computeVisibleRectsInContainer({ localBounds }, renderer->checkedView().ptr(), { false, false, visibleRectOptions });
                    if (!rootClippedBounds)
                        continue;
                    auto snappedBounds = snapRectToDevicePixels(rootClippedBounds->clippedOverflowRect, node->document().deviceScaleFactor());
                    if (space == CoordinateSpace::Client)
                        node->protectedDocument()->convertAbsoluteToClientRect(snappedBounds, renderer->style());
                    rects.append(snappedBounds);
                    continue;
                }

                Vector<FloatQuad> elementQuads;
                renderer->absoluteQuads(elementQuads);
                if (space == CoordinateSpace::Client)
                    node->protectedDocument()->convertAbsoluteToClientQuads(elementQuads, renderer->style());
                rects.appendVector(boundingBoxes(elementQuads));
            }
        } else if (auto* textNode = dynamicDowncast<Text>(node.get())) {
            if (CheckedPtr renderer = textNode->renderer()) {
                auto clippedRects = absoluteRectsForRangeInText(range, *textNode, behavior);
                if (space == CoordinateSpace::Client)
                    node->protectedDocument()->convertAbsoluteToClientRects(clippedRects, renderer->style());
                rects.appendVector(clippedRects);
            }
        }
    }

    if (behavior.contains(RenderObject::BoundingRectBehavior::IgnoreTinyRects)) {
        rects.removeAllMatching([&] (const FloatRect& rect) -> bool {
            return rect.area() <= 1;
        });
    }

    return rects;
}

Vector<FloatRect> RenderObject::absoluteBorderAndTextRects(const SimpleRange& range, OptionSet<BoundingRectBehavior> behavior)
{
    return borderAndTextRects(range, CoordinateSpace::Absolute, behavior);
}

Vector<FloatRect> RenderObject::clientBorderAndTextRects(const SimpleRange& range)
{
    return borderAndTextRects(range, CoordinateSpace::Client, { });
}

ScrollAnchoringController* RenderObject::searchParentChainForScrollAnchoringController(const RenderObject& renderer)
{
    if (renderer.hasLayer()) {
        if (auto* scrollableArea = downcast<RenderLayerModelObject>(renderer).layer()->scrollableArea()) {
            auto controller = scrollableArea->scrollAnchoringController();
            if (controller && controller->anchorElement())
                return controller;
        }
    }
    for (auto* enclosingLayer = renderer.enclosingLayer(); enclosingLayer; enclosingLayer = enclosingLayer->parent()) {
        if (RenderLayerScrollableArea* scrollableArea = enclosingLayer->scrollableArea()) {
            auto controller = scrollableArea->scrollAnchoringController();
            if (controller && controller->anchorElement())
                return controller;
        }
    }
    return renderer.view().frameView().scrollAnchoringController();
}

void RenderObject::setChildrenInline(bool b)
{
    if (m_scion) {
        m_scion->setChildrenInline(b);
        return;
    }
    m_stateBitfields.setFlag(StateFlag::ChildrenInline, b);
}

void RenderObject::RepaintRects::transform(const TransformationMatrix& matrix)
{
    clippedOverflowRect = matrix.mapRect(clippedOverflowRect);
    if (outlineBoundsRect)
        *outlineBoundsRect = matrix.mapRect(*outlineBoundsRect);
}

void RenderObject::RepaintRects::transform(const TransformationMatrix& matrix, float deviceScaleFactor)
{
    bool identicalRects = outlineBoundsRect && *outlineBoundsRect == clippedOverflowRect;
    clippedOverflowRect = LayoutRect(encloseRectToDevicePixels(matrix.mapRect(clippedOverflowRect), deviceScaleFactor));
    if (identicalRects)
        *outlineBoundsRect = clippedOverflowRect;
    else if (outlineBoundsRect)
        *outlineBoundsRect = LayoutRect(encloseRectToDevicePixels(matrix.mapRect(*outlineBoundsRect), deviceScaleFactor));
}

bool RenderObject::effectiveCapturedInViewTransition() const
{
    if (m_scion) { return m_scion->effectiveCapturedInViewTransition(); }
    if (isDocumentElementRenderer())
        return false;
    if (isRenderView())
        return document().activeViewTransitionCapturedDocumentElement();
    return capturedInViewTransition();
}

PointerEvents RenderObject::usedPointerEvents() const
{
    if (m_scion) { return m_scion->usedPointerEvents(); }
    if (document().renderingIsSuppressedForViewTransition() && !isDocumentElementRenderer())
        return PointerEvents::None;
    return style().usedPointerEvents();
}

#if PLATFORM(IOS_FAMILY)

static bool intervalsSufficientlyOverlap(int startA, int endA, int startB, int endB)
{
    if (endA <= startA || endB <= startB)
        return false;

    const float sufficientOverlap = .75;

    int lengthA = endA - startA;
    int lengthB = endB - startB;

    int maxStart = std::max(startA, startB);
    int minEnd = std::min(endA, endB);

    if (maxStart > minEnd)
        return false;

    return minEnd - maxStart >= sufficientOverlap * std::min(lengthA, lengthB);
}

static inline void adjustLineHeightOfSelectionGeometries(Vector<SelectionGeometry>& geometries, size_t numberOfGeometries, int lineNumber, int lineTop, int lineHeight)
{
    ASSERT(geometries.size() >= numberOfGeometries);
    for (size_t i = numberOfGeometries; i; ) {
        --i;
        if (geometries[i].lineNumber())
            break;
        if (geometries[i].behavior() == SelectionRenderingBehavior::UseIndividualQuads)
            continue;
        geometries[i].setLineNumber(lineNumber);
        geometries[i].setLogicalTop(lineTop);
        geometries[i].setLogicalHeight(lineHeight);
    }
}

static SelectionGeometry coalesceSelectionGeometries(const SelectionGeometry& original, const SelectionGeometry& previous)
{
    SelectionGeometry result({ unionRect(previous.rect(), original.rect()) }, SelectionRenderingBehavior::CoalesceBoundingRects, original.isHorizontal(), original.pageNumber());
    result.setDirection(original.containsStart() || original.containsEnd() ? original.direction() : previous.direction());
    result.setContainsStart(previous.containsStart() || original.containsStart());
    result.setContainsEnd(previous.containsEnd() || original.containsEnd());
    result.setIsFirstOnLine(previous.isFirstOnLine() || original.isFirstOnLine());
    result.setIsLastOnLine(previous.isLastOnLine() || original.isLastOnLine());
    return result;
}

Vector<SelectionGeometry> RenderObject::collectSelectionGeometriesWithoutUnionInteriorLines(const SimpleRange& range)
{
    return collectSelectionGeometriesInternal(range).geometries;
}

auto RenderObject::collectSelectionGeometriesInternal(const SimpleRange& range) -> SelectionGeometries
{
    Vector<SelectionGeometry> geometries;
    Vector<SelectionGeometry> newGeometries;
    bool hasFlippedWritingMode = range.start.container->renderer() && range.start.container->renderer()->style().isFlippedBlocksWritingMode();
    bool containsDifferentWritingModes = false;
    for (Ref node : intersectingNodesWithDeprecatedZeroOffsetStartQuirk(range)) {
        CheckedPtr renderer = node->renderer();
        // Only ask leaf render objects for their line box rects.
        if (renderer && !renderer->firstChildSlow() && renderer->style().usedUserSelect() != UserSelect::None) {
            bool isStartNode = renderer->node() == range.start.container.ptr();
            bool isEndNode = renderer->node() == range.end.container.ptr();
            if (hasFlippedWritingMode != renderer->style().isFlippedBlocksWritingMode())
                containsDifferentWritingModes = true;
            // FIXME: Sending 0 for the startOffset is a weird way of telling the renderer that the selection
            // doesn't start inside it, since we'll also send 0 if the selection *does* start in it, at offset 0.
            //
            // FIXME: Selection endpoints aren't always inside leaves, and we only build SelectionGeometries for leaves,
            // so we can't accurately determine which SelectionGeometries contain the selection start and end using
            // only the offsets of the start and end. We need to pass the whole Range.
            int beginSelectionOffset = isStartNode ? range.start.offset : 0;
            int endSelectionOffset = isEndNode ? range.end.offset : std::numeric_limits<int>::max();
            renderer->collectSelectionGeometries(newGeometries, beginSelectionOffset, endSelectionOffset);
            for (auto& selectionGeometry : newGeometries) {
                if (selectionGeometry.containsStart() && !isStartNode)
                    selectionGeometry.setContainsStart(false);
                if (selectionGeometry.containsEnd() && !isEndNode)
                    selectionGeometry.setContainsEnd(false);
                if (selectionGeometry.logicalWidth() || selectionGeometry.logicalHeight())
                    geometries.append(selectionGeometry);
            }
            newGeometries.shrink(0);
        }
    }

    // The range could span nodes with different writing modes.
    // If this is the case, we use the writing mode of the common ancestor.
    if (containsDifferentWritingModes) {
        if (RefPtr ancestor = commonInclusiveAncestor<ComposedTree>(range)) {
            if (CheckedPtr renderer = ancestor->renderer())
                hasFlippedWritingMode = renderer->style().isFlippedBlocksWritingMode();
        }
    }

    auto numberOfGeometries = geometries.size();

    // If the selection ends in a BR, then add the line break bit to the last rect we have.
    // This will cause its selection rect to extend to the end of the line.
    if (numberOfGeometries) {
        // Only set the line break bit if the end of the range actually
        // extends all the way to include the <br>. VisiblePosition helps to
        // figure this out.
        if (is<HTMLBRElement>(VisiblePosition(makeContainerOffsetPosition(range.end)).deepEquivalent().firstNode()))
            geometries.last().setIsLineBreak(true);
    }

    int lineTop = std::numeric_limits<int>::max();
    int lineBottom = std::numeric_limits<int>::min();
    int lastLineTop = lineTop;
    int lastLineBottom = lineBottom;
    int lineNumber = 0;

    for (size_t i = 0; i < numberOfGeometries; ++i) {
        int currentRectTop = geometries[i].logicalTop();
        int currentRectBottom = currentRectTop + geometries[i].logicalHeight();

        if (intervalsSufficientlyOverlap(currentRectTop, currentRectBottom, lineTop, lineBottom)) {
            // Grow the current line bounds.
            lineTop = std::min(lineTop, currentRectTop);
            lineBottom = std::max(lineBottom, currentRectBottom);
            // Avoid overlap with the previous line.
            if (!hasFlippedWritingMode)
                lineTop = std::max(lastLineBottom, lineTop);
            else
                lineBottom = std::min(lastLineTop, lineBottom);
        } else {
            adjustLineHeightOfSelectionGeometries(geometries, i, lineNumber, lineTop, lineBottom - lineTop);
            if (!hasFlippedWritingMode) {
                lastLineTop = lineTop;
                if (currentRectBottom >= lastLineTop) {
                    lastLineBottom = lineBottom;
                    lineTop = lastLineBottom;
                } else {
                    lineTop = currentRectTop;
                    lastLineBottom = std::numeric_limits<int>::min();
                }
                lineBottom = currentRectBottom;
            } else {
                lastLineBottom = lineBottom;
                if (currentRectTop <= lastLineBottom && i && geometries[i].pageNumber() == geometries[i - 1].pageNumber()) {
                    lastLineTop = lineTop;
                    lineBottom = lastLineTop;
                } else {
                    lastLineTop = std::numeric_limits<int>::max();
                    lineBottom = currentRectBottom;
                }
                lineTop = currentRectTop;
            }
            ++lineNumber;
        }
    }

    // Adjust line height.
    adjustLineHeightOfSelectionGeometries(geometries, numberOfGeometries, lineNumber, lineTop, lineBottom - lineTop);

    // When using SelectionRenderingBehavior::CoalesceBoundingRects, sort the rectangles and make sure there are no gaps.
    //
    // Note that for selection geometries with SelectionRenderingBehavior::UseIndividualQuads, we avoid sorting in order to
    // preserve the fact that the resulting geometries correspond to the order in which the quads are discovered during DOM
    // traversal. This allows us to efficiently coalesce adjacent selection quads.
    size_t firstRectWithCurrentLineNumber = 0;
    for (size_t currentRect = 1; currentRect < numberOfGeometries; ++currentRect) {
        if (geometries[currentRect].lineNumber() != geometries[currentRect - 1].lineNumber()) {
            firstRectWithCurrentLineNumber = currentRect;
            continue;
        }
        if (geometries[currentRect].logicalLeft() >= geometries[currentRect - 1].logicalLeft())
            continue;

        if (geometries[currentRect].behavior() != SelectionRenderingBehavior::CoalesceBoundingRects)
            continue;

        auto selectionRect = geometries[currentRect];
        size_t i;
        for (i = currentRect; i > firstRectWithCurrentLineNumber && selectionRect.logicalLeft() < geometries[i - 1].logicalLeft(); --i)
            geometries[i] = geometries[i - 1];
        geometries[i] = selectionRect;
    }

    for (size_t j = 1; j < numberOfGeometries; ++j) {
        if (geometries[j].lineNumber() != geometries[j - 1].lineNumber())
            continue;
        if (geometries[j].behavior() == SelectionRenderingBehavior::UseIndividualQuads)
            continue;
        auto& previousRect = geometries[j - 1];
        bool previousRectMayNotReachRightEdge = (previousRect.direction() == TextDirection::LTR && previousRect.containsEnd()) || (previousRect.direction() == TextDirection::RTL && previousRect.containsStart());
        if (previousRectMayNotReachRightEdge)
            continue;
        int adjustedWidth = geometries[j].logicalLeft() - previousRect.logicalLeft();
        if (adjustedWidth > previousRect.logicalWidth())
            previousRect.setLogicalWidth(adjustedWidth);
    }

    int maxLineNumber = lineNumber;

    // Extend rects out to edges as needed.
    for (size_t i = 0; i < numberOfGeometries; ++i) {
        auto& selectionGeometry = geometries[i];
        if (!selectionGeometry.isLineBreak() && selectionGeometry.lineNumber() >= maxLineNumber)
            continue;
        if (selectionGeometry.behavior() == SelectionRenderingBehavior::UseIndividualQuads)
            continue;
        if (selectionGeometry.direction() == TextDirection::RTL && selectionGeometry.isFirstOnLine()) {
            selectionGeometry.setLogicalWidth(selectionGeometry.logicalWidth() + selectionGeometry.logicalLeft() - selectionGeometry.minX());
            selectionGeometry.setLogicalLeft(selectionGeometry.minX());
        } else if (selectionGeometry.direction() == TextDirection::LTR && selectionGeometry.isLastOnLine())
            selectionGeometry.setLogicalWidth(selectionGeometry.maxX() - selectionGeometry.logicalLeft());
    }

    return { WTFMove(geometries), maxLineNumber };
}

static bool coalesceSelectionGeometryWithAdjacentQuadsIfPossible(SelectionGeometry& current, const SelectionGeometry& next)
{
    auto nextQuad = next.quad();
    if (nextQuad.isEmpty())
        return true;

    auto areCloseEnoughToCoalesce = [](const FloatPoint& first, const FloatPoint& second) {
        constexpr float maxDistanceBetweenBoundaryPoints = 8;
        return (first - second).diagonalLengthSquared() <= maxDistanceBetweenBoundaryPoints * maxDistanceBetweenBoundaryPoints;
    };

    auto currentQuad = current.quad();

    if (std::abs(rotatedBoundingRectWithMinimumAngleOfRotation(currentQuad).angleInRadians - rotatedBoundingRectWithMinimumAngleOfRotation(nextQuad).angleInRadians) > radiansPerDegreeFloat)
        return false;

    if (!areCloseEnoughToCoalesce(currentQuad.p2(), nextQuad.p1()) || !areCloseEnoughToCoalesce(currentQuad.p3(), nextQuad.p4()))
        return false;

    currentQuad.setP2(nextQuad.p2());
    currentQuad.setP3(nextQuad.p3());
    current.setQuad(currentQuad);
    current.setDirection(current.containsStart() || current.containsEnd() ? current.direction() : next.direction());
    current.setContainsStart(current.containsStart() || next.containsStart());
    current.setContainsEnd(current.containsEnd() || next.containsEnd());
    current.setIsFirstOnLine(current.isFirstOnLine() || next.isFirstOnLine());
    current.setIsLastOnLine(current.isLastOnLine() || next.isLastOnLine());
    return true;
}

Vector<SelectionGeometry> RenderObject::collectSelectionGeometries(const SimpleRange& range)
{
    auto result = RenderObject::collectSelectionGeometriesInternal(range);
    auto numberOfGeometries = result.geometries.size();

    // Union all the rectangles on interior lines (i.e. not first or last).
    // On first and last lines, just avoid having overlaps by merging intersecting rectangles.
    Vector<SelectionGeometry> coalescedGeometries;
    IntRect interiorUnionRect;
    for (size_t i = 0; i < numberOfGeometries; ++i) {
        auto& currentGeometry = result.geometries[i];
        if (currentGeometry.behavior() == SelectionRenderingBehavior::UseIndividualQuads) {
            if (currentGeometry.quad().isEmpty())
                continue;

            if (coalescedGeometries.isEmpty() || !coalesceSelectionGeometryWithAdjacentQuadsIfPossible(coalescedGeometries.last(), currentGeometry))
                coalescedGeometries.append(currentGeometry);
            continue;
        }

        if (currentGeometry.lineNumber() == 1) {
            ASSERT(interiorUnionRect.isEmpty());
            if (!coalescedGeometries.isEmpty()) {
                auto& previousRect = coalescedGeometries.last();
                if (previousRect.rect().intersects(currentGeometry.rect())) {
                    previousRect = coalesceSelectionGeometries(currentGeometry, previousRect);
                    continue;
                }
            }
            // Couldn't merge with previous rect, so just appending.
            coalescedGeometries.append(currentGeometry);
        } else if (currentGeometry.lineNumber() < result.maxLineNumber) {
            if (interiorUnionRect.isEmpty()) {
                // Start collecting interior rects.
                interiorUnionRect = currentGeometry.rect();
            } else if (interiorUnionRect.intersects(currentGeometry.rect())
                || interiorUnionRect.maxX() == currentGeometry.rect().x()
                || interiorUnionRect.maxY() == currentGeometry.rect().y()
                || interiorUnionRect.x() == currentGeometry.rect().maxX()
                || interiorUnionRect.y() == currentGeometry.rect().maxY()) {
                // Only union the lines that are attached.
                // For iBooks, the interior lines may cross multiple horizontal pages.
                interiorUnionRect.unite(currentGeometry.rect());
            } else {
                coalescedGeometries.append(SelectionGeometry({ interiorUnionRect }, SelectionRenderingBehavior::CoalesceBoundingRects, currentGeometry.isHorizontal(), currentGeometry.pageNumber()));
                interiorUnionRect = currentGeometry.rect();
            }
        } else {
            // Processing last line.
            if (!interiorUnionRect.isEmpty()) {
                coalescedGeometries.append(SelectionGeometry({ interiorUnionRect }, SelectionRenderingBehavior::CoalesceBoundingRects, currentGeometry.isHorizontal(), currentGeometry.pageNumber()));
                interiorUnionRect = IntRect();
            }

            ASSERT(!coalescedGeometries.isEmpty());
            auto& previousGeometry = coalescedGeometries.last();
            if (previousGeometry.logicalTop() == currentGeometry.logicalTop() && previousGeometry.rect().intersects(currentGeometry.rect())) {
                // previousRect is also on the last line, and intersects the current one.
                previousGeometry = coalesceSelectionGeometries(currentGeometry, previousGeometry);
                continue;
            }
            // Couldn't merge with previous rect, so just appending.
            coalescedGeometries.append(currentGeometry);
        }
    }

    return coalescedGeometries;
}

#endif

String RenderObject::description() const
{
    if (m_scion) { ASSERT_NOT_REACHED(); }
    StringBuilder builder;

    builder.append(renderName(), ' ');
    if (node())
        builder.append(' ', node()->description());
    
    return builder.toString();
}

String RenderObject::debugDescription() const
{
    if (m_scion) { return m_scion->debugDescription(); }
    StringBuilder builder;

    builder.append(renderName(), " 0x"_s, hex(reinterpret_cast<uintptr_t>(this), Lowercase));
    if (node())
        builder.append(' ', node()->debugDescription());
    
    return builder.toString();
}

bool RenderObject::isSkippedContent() const
{
    if (m_scion) { return m_scion->isSkippedContent(); }
    return parent() && parent()->style().hasSkippedContent();
}

bool RenderObject::isSkippedContentForLayout() const
{
    if (m_scion) { return m_scion->isSkippedContentForLayout(); }
    return isSkippedContent() && !view().frameView().layoutContext().needsSkippedContentLayout();
}

bool RenderObject::needsLayout() const
{
    if (m_scion) {
        return m_scion->needsLayout();
    }
    return selfNeedsLayout()
        || normalChildNeedsLayout()
        || posChildNeedsLayout()
        || needsSimplifiedNormalFlowLayout()
        || needsPositionedMovementLayout();
}

bool RenderObject::selfNeedsLayout() const
{
    if (m_scion) { return m_scion->selfNeedsLayout(); }
    return m_stateBitfields.hasFlag(StateFlag::NeedsLayout);
}

bool RenderObject::needsPositionedMovementLayout() const
{
    if (m_scion) { return m_scion->needsPositionedMovementLayout(); }
    return m_stateBitfields.hasFlag(StateFlag::NeedsPositionedMovementLayout);
}

bool RenderObject::posChildNeedsLayout() const
{
    if (m_scion) { return m_scion->posChildNeedsLayout(); }
    return m_stateBitfields.hasFlag(StateFlag::PosChildNeedsLayout);
}

bool RenderObject::needsSimplifiedNormalFlowLayout() const
{
    if (m_scion) { return m_scion->needsSimplifiedNormalFlowLayout(); }
    return m_stateBitfields.hasFlag(StateFlag::NeedsSimplifiedNormalFlowLayout);
}

void RenderObject::setNormalChildNeedsLayoutBit(bool b)
{
    if (m_scion) {
        m_scion->setNormalChildNeedsLayoutBit(b);
        return;
    }
    m_stateBitfields.setFlag(StateFlag::NormalChildNeedsLayout, b);
}

void RenderObject::setPosChildNeedsLayoutBit(bool b)
{
    if (m_scion) {
        m_scion->setPosChildNeedsLayoutBit(b);
        return;
    }
    m_stateBitfields.setFlag(StateFlag::PosChildNeedsLayout, b);
}

void RenderObject::setNeedsSimplifiedNormalFlowLayoutBit(bool b)
{
    if (m_scion) {
        m_scion->setNeedsSimplifiedNormalFlowLayoutBit(b);
        return;
    }
    m_stateBitfields.setFlag(StateFlag::NeedsSimplifiedNormalFlowLayout, b);
}

TextStream& operator<<(TextStream& ts, const RenderObject& renderer)
{
    ts << renderer.debugDescription();
    return ts;
}

bool RenderObject::isPseudoElement() const
{
    if (m_scion) { return m_scion->isPseudoElement(); }
    return node() && node()->isPseudoElement();
}

bool RenderObject::isRenderElement() const
{
    if (m_scion) { return m_scion->isRenderElement(); }
    return !isRenderText();
}

bool RenderObject::isRenderReplaced() const
{
    if (m_scion) { return m_scion->isRenderReplaced(); }
    return m_typeSpecificFlags.kind() == TypeSpecificFlags::Kind::Replaced;
}

bool RenderObject::isRenderBoxModelObject() const
{
    if (m_scion) { return m_scion->isRenderBoxModelObject(); }
    return m_typeFlags.contains(TypeFlag::IsBoxModelObject);
}

bool RenderObject::isRenderBlock() const
{
    if (m_scion) { return m_scion->isRenderBlock(); }
    return m_typeFlags.contains(TypeFlag::IsRenderBlock);
}

bool RenderObject::isRenderBlockFlow() const
{
    if (m_scion) { return m_scion->isRenderBlockFlow(); }
    return m_typeSpecificFlags.kind() == TypeSpecificFlags::Kind::BlockFlow;
}

bool RenderObject::isRenderInline() const
{
    if (m_scion) { return m_scion->isRenderInline(); }
    return m_typeFlags.contains(TypeFlag::IsRenderInline);
}

bool RenderObject::isRenderLayerModelObject() const
{
    if (m_scion) { return m_scion->isRenderLayerModelObject(); }
    return m_typeFlags.contains(TypeFlag::IsLayerModelObject);
}

bool RenderObject::isRenderQuote() const
{
    if (m_scion) { return m_scion->isRenderQuote(); }
    return type() == Type::Quote;
}

bool RenderObject::isRenderDetailsMarker() const
{
    if (m_scion) { return m_scion->isRenderDetailsMarker(); }
    return type() == Type::DetailsMarker;
}

bool RenderObject::isRenderEmbeddedObject() const
{
    if (m_scion) { return m_scion->isRenderEmbeddedObject(); }
    return type() == Type::EmbeddedObject;
}

bool RenderObject::isRenderListBox() const
{
    if (m_scion) { return m_scion->isRenderListBox(); }
    return type() == Type::ListBox;
}

bool RenderObject::isRenderListItem() const
{
    if (m_scion) { return m_scion->isRenderListItem(); }
    return type() == Type::ListItem;
}

bool RenderObject::isRenderListMarker() const
{
    if (m_scion) { return m_scion->isRenderListMarker(); }
    return type() == Type::ListMarker;
}

bool RenderObject::isRenderMedia() const
{
    if (m_scion) { return m_scion->isRenderMedia(); }
    return isRenderReplaced() && m_typeSpecificFlags.replacedFlags().contains(ReplacedFlag::IsMedia);
}

bool RenderObject::isRenderMenuList() const
{
    if (m_scion) { return m_scion->isRenderMenuList(); }
    return type() == Type::MenuList;
}

bool RenderObject::isRenderProgress() const
{
    if (m_scion) { return m_scion->isRenderProgress(); }
    return type() == Type::Progress;
}

bool RenderObject::isRenderMeter() const
{
    if (m_scion) { return m_scion->isRenderMeter(); }
    return type() == Type::Meter;
}

bool RenderObject::isRenderButton() const
{
    if (m_scion) { return m_scion->isRenderButton(); }
    return type() == Type::Button;
}

bool RenderObject::isRenderIFrame() const
{
    if (m_scion) { return m_scion->isRenderIFrame(); }
    return type() == Type::IFrame;
}

bool RenderObject::isRenderImage() const
{
    if (m_scion) { return m_scion->isRenderImage(); }
    return isRenderReplaced() && m_typeSpecificFlags.replacedFlags().contains(ReplacedFlag::IsImage);
}

bool RenderObject::isRenderTextFragment() const
{
    if (m_scion) { return m_scion->isRenderTextFragment(); }
    return type() == Type::TextFragment;
}

bool RenderObject::isRenderReplica() const
{
    if (m_scion) { return m_scion->isRenderReplica(); }
    return type() == Type::Replica;
}

bool RenderObject::isRenderTable() const
{
    if (m_scion) { return m_scion->isRenderTable(); }
    switch (type()) {
    case Type::Table:
#if ENABLE(MATHML)
    case Type::MathMLTable:
#endif
        return true;
    default:
        break;
    }
    return false;
}

bool RenderObject::isRenderTableCell() const
{
    if (m_scion) { return m_scion->isRenderTableCell(); }
    return type() == Type::TableCell;
}

bool RenderObject::isRenderTableCol() const
{
    if (m_scion) { return m_scion->isRenderTableCol(); }
    return type() == Type::TableCol;
}

bool RenderObject::isRenderTableCaption() const
{
    if (m_scion) { return m_scion->isRenderTableCaption(); }
    return type() == Type::TableCaption;
}

bool RenderObject::isRenderTableSection() const
{
    if (m_scion) { return m_scion->isRenderTableSection(); }
    return type() == Type::TableSection;
}

bool RenderObject::isRenderTextControl() const
{
    if (m_scion) { return m_scion->isRenderTextControl(); }
    return isRenderBlockFlow() && m_typeSpecificFlags.blockFlowFlags().contains(BlockFlowFlag::IsTextControl);
}

bool RenderObject::isRenderTextControlMultiLine() const
{
    if (m_scion) { return m_scion->isRenderTextControlMultiLine(); }
    return type() == Type::TextControlMultiLine;
}

bool RenderObject::isRenderTextControlSingleLine() const
{
    if (m_scion) { return m_scion->isRenderTextControlSingleLine(); }
    return isRenderTextControl() && !isRenderTextControlMultiLine();
}

bool RenderObject::isRenderSearchField() const
{
    if (m_scion) { return m_scion->isRenderSearchField(); }
    return type() == Type::SearchField;
}

bool RenderObject::isRenderTextControlInnerBlock() const
{
    if (m_scion) { return m_scion->isRenderTextControlInnerBlock(); }
    return type() == Type::TextControlInnerBlock;
}

bool RenderObject::isLegacyRenderSVGResourceFilterPrimitive() const
{
    if (m_scion) { return m_scion->isLegacyRenderSVGResourceFilterPrimitive(); }
    return type() == Type::LegacySVGResourceFilterPrimitive;
}

bool RenderObject::isRenderSVGShape() const
{
    if (m_scion) { return m_scion->isRenderSVGShape(); }
    return isRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(SVGModelObjectFlag::IsShape);
}

bool RenderObject::isRenderVideo() const
{
    if (m_scion) { return m_scion->isRenderVideo(); }
    return type() == Type::Video;
}

bool RenderObject::isRenderViewTransitionCapture() const
{
    if (m_scion) { return m_scion->isRenderViewTransitionCapture(); }
    return isRenderReplaced() && m_typeSpecificFlags.replacedFlags().contains(ReplacedFlag::IsViewTransitionCapture);
}

bool RenderObject::isRenderWidget() const
{
    if (m_scion) { return m_scion->isRenderWidget(); }
    return isRenderReplaced() && m_typeSpecificFlags.replacedFlags().contains(ReplacedFlag::IsWidget);
}

bool RenderObject::isRenderHTMLCanvas() const
{
    if (m_scion) { return m_scion->isRenderHTMLCanvas(); }
    return type() == Type::HTMLCanvas;
}

bool RenderObject::isRenderGrid() const
{
    if (m_scion) { return m_scion->isRenderGrid(); }
    return type() == Type::Grid;
}

bool RenderObject::isRenderMultiColumnSpannerPlaceholder() const
{
    if (m_scion) { return m_scion->isRenderMultiColumnSpannerPlaceholder(); }
    return type() == Type::MultiColumnSpannerPlaceholder;
}

bool RenderObject::isRenderSVGBlock() const
{
    if (m_scion) { return m_scion->isRenderSVGBlock(); }
    return isRenderBlockFlow() && m_typeSpecificFlags.blockFlowFlags().contains(BlockFlowFlag::IsSVGBlock);
}

bool RenderObject::isRenderFragmentContainer() const
{
    if (m_scion) { return m_scion->isRenderFragmentContainer(); }
    return isRenderBlockFlow() && m_typeSpecificFlags.blockFlowFlags().contains(BlockFlowFlag::IsFragmentContainer);
}

bool RenderObject::isRenderMultiColumnSet() const
{
    if (m_scion) { return m_scion->isRenderMultiColumnSet(); }
    return type() == Type::MultiColumnSet;
}

bool RenderObject::isRenderMultiColumnFlow() const
{
    if (m_scion) { return m_scion->isRenderMultiColumnFlow(); }
    return type() == Type::MultiColumnFlow;
}

bool RenderObject::isRenderScrollbarPart() const
{
    if (m_scion) { return m_scion->isRenderScrollbarPart(); }
    return type() == Type::ScrollbarPart;
}

bool RenderObject::isDocumentElementRenderer() const
{
    if (m_scion) { return m_scion->isDocumentElementRenderer(); }
    return document().documentElement() == m_node.ptr();
}

bool RenderObject::isBody() const
{
    if (m_scion) { return m_scion->isBody(); }
    return node() && node()->hasTagName(HTMLNames::bodyTag);
}

bool RenderObject::childrenInline() const
{
    if (m_scion) { return m_scion->childrenInline(); }
    return m_stateBitfields.hasFlag(StateFlag::ChildrenInline);
}

RenderObject::FragmentedFlowState RenderObject::fragmentedFlowState() const
{
    if (m_scion) { return m_scion->fragmentedFlowState(); }
    return m_stateBitfields.fragmentedFlowState();
}

bool RenderObject::isRenderMathMLFenced() const
{
    if (m_scion) { return m_scion->isRenderMathMLFenced(); }
    return type() == Type::MathMLFenced;
}

bool RenderObject::isRenderSVGModelObject() const
{
    if (m_scion) { return m_scion->isRenderSVGModelObject(); }
    return m_typeSpecificFlags.kind() == TypeSpecificFlags::Kind::SVGModelObject && !m_typeSpecificFlags.svgFlags().contains(SVGModelObjectFlag::IsLegacy);
}

bool RenderObject::isLegacyRenderSVGRoot() const
{
    if (m_scion) { return m_scion->isLegacyRenderSVGRoot(); }
    return type() == Type::LegacySVGRoot;
}

bool RenderObject::isRenderSVGRoot() const
{
    if (m_scion) { return m_scion->isRenderSVGRoot(); }
    return type() == Type::SVGRoot;
}

bool RenderObject::isRenderSVGContainer() const
{
    if (m_scion) { return m_scion->isRenderSVGContainer(); }
    return isRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(SVGModelObjectFlag::IsContainer);
}

bool RenderObject::isLegacyRenderSVGContainer() const
{
    if (m_scion) { return m_scion->isLegacyRenderSVGContainer(); }
    return isLegacyRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(SVGModelObjectFlag::IsContainer);
}

bool RenderObject::isRenderSVGViewportContainer() const {
    if (m_scion) { return m_scion->isRenderSVGViewportContainer(); }
    return type() == Type::SVGViewportContainer;
}

bool RenderObject::isRenderSVGGradientStop() const {
    if (m_scion) { return m_scion->isRenderSVGGradientStop(); }
    return type() == Type::SVGGradientStop;
}

bool RenderObject::isLegacyRenderSVGHiddenContainer() const
{
    if (m_scion) { return m_scion->isLegacyRenderSVGHiddenContainer(); }
    return type() == Type::LegacySVGHiddenContainer || isLegacyRenderSVGResourceContainer();
}

bool RenderObject::isRenderSVGHiddenContainer() const
{
    if (m_scion) { return m_scion->isRenderSVGHiddenContainer(); }
    return type() == Type::SVGHiddenContainer || isRenderSVGResourceContainer() || isRenderSVGResourceFilterPrimitive();
}

bool RenderObject::isLegacyRenderSVGShape() const {
    if (m_scion) { return m_scion->isLegacyRenderSVGShape(); }
    return isLegacyRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(SVGModelObjectFlag::IsShape);
}

bool RenderObject::isRenderSVGText() const
{
    if (m_scion) { return m_scion->isRenderSVGText(); }
    return type() == Type::SVGText;
}

bool RenderObject::isRenderSVGInline() const {
    if (m_scion) { return m_scion->isRenderSVGInline(); }
    return type() == Type::SVGInline || type() == Type::SVGTSpan || type() == Type::SVGTextPath;
}

bool RenderObject::isRenderSVGInlineText() const {
    if (m_scion) { return m_scion->isRenderSVGInlineText(); }
    return type() == Type::SVGInlineText;
}

bool RenderObject::isLegacyRenderSVGImage() const {
    if (m_scion) { return m_scion->isLegacyRenderSVGImage(); }
    return type() == Type::LegacySVGImage;
}

bool RenderObject::isLegacyRenderSVGForeignObject() const {
    if (m_scion) { return m_scion->isLegacyRenderSVGForeignObject(); }
    return type() == Type::LegacySVGForeignObject;
}

bool RenderObject::isLegacyRenderSVGResourceContainer() const {
    if (m_scion) { return m_scion->isLegacyRenderSVGResourceContainer(); }
    return isLegacyRenderSVGModelObject() && m_typeSpecificFlags.svgFlags().contains(SVGModelObjectFlag::IsResourceContainer);
}

bool RenderObject::isRenderOrLegacyRenderSVGRoot() const {
    if (m_scion) { return m_scion->isRenderOrLegacyRenderSVGRoot(); }
    return isRenderSVGRoot() || isLegacyRenderSVGRoot();
}

bool RenderObject::isRenderOrLegacyRenderSVGModelObject() const {
    if (m_scion) { return m_scion->isRenderOrLegacyRenderSVGModelObject(); }
    return isRenderSVGModelObject() || isLegacyRenderSVGModelObject();
}

bool RenderObject::isSVGLayerAwareRenderer() const
{
    if (m_scion) { return m_scion->isSVGLayerAwareRenderer(); }
    return isRenderSVGRoot() || isRenderSVGModelObject() || isRenderSVGText() || isRenderSVGInline() || isRenderSVGForeignObject();
}

bool RenderObject::isSVGRenderer() const
{
    if (m_scion) { return m_scion->isSVGRenderer(); }
    return isRenderOrLegacyRenderSVGRoot() || isRenderOrLegacyRenderSVGModelObject() || isRenderSVGBlock() || isRenderSVGInline();
}

bool RenderObject::isAnonymous() const
{
    if (m_scion) { return m_scion->isAnonymous(); }
    return m_typeFlags.contains(TypeFlag::IsAnonymous);
}

bool RenderObject::isAnonymousBlock() const
{
    if (m_scion) { return m_scion->isAnonymousBlock(); }
    // This function must be kept in sync with anonymous block creation conditions in RenderBlock::createAnonymousBlock().
    // FIXME: That seems difficult. Can we come up with a simpler way to make behavior correct?
    // FIXME: Does this relatively long function benefit from being inlined?
    return isAnonymous()
        && (style().display() == DisplayType::Block || style().display() == DisplayType::Box)
        && style().pseudoElementType() == PseudoId::None
        && isRenderBlock()
#if ENABLE(MATHML)
        && !isRenderMathMLBlock()
#endif
        && !isRenderListMarker()
        && !isRenderFragmentedFlow()
        && !isRenderMultiColumnSet()
        && !isRenderView();
}

bool RenderObject::isPositioned() const
{
    if (m_scion) { return m_scion->isPositioned(); }
    return m_stateBitfields.isPositioned();
}

bool RenderObject::isInFlowPositioned() const
{
    if (m_scion) { return m_scion->isInFlowPositioned(); }
    return m_stateBitfields.isRelativelyPositioned() || m_stateBitfields.isStickilyPositioned();
}

bool RenderObject::isOutOfFlowPositioned() const
{
    if (m_scion) { return m_scion->isOutOfFlowPositioned(); }
    return m_stateBitfields.isOutOfFlowPositioned();
}

// absolute or fixed positioning
bool RenderObject::isAtomicInlineLevelBox() const
{
    if (m_scion) { return m_scion->isAtomicInlineLevelBox(); }
    return style().isDisplayInlineType() && !(style().display() == DisplayType::Inline && !isReplacedOrInlineBlock());
}

LayoutRect RenderObject::absoluteClippedOverflowRectForRepaint() const
{
    if (m_scion) { return m_scion->absoluteClippedOverflowRectForRepaint(); }
    return clippedOverflowRect(nullptr, visibleRectContextForRepaint());
}

bool RenderObject::isAbsolutelyPositioned() const
{
    if (m_scion) { return m_scion->isAbsolutelyPositioned(); }
    return isOutOfFlowPositioned() && style().position() == PositionType::Absolute;
}

bool RenderObject::isFixedPositioned() const
{
    if (m_scion) { return m_scion->isFixedPositioned(); }
    return isOutOfFlowPositioned() && style().position() == PositionType::Fixed;
}

bool RenderObject::isRelativelyPositioned() const
{
    if (m_scion) { return m_scion->isRelativelyPositioned(); }
    return m_stateBitfields.isRelativelyPositioned();
}

bool RenderObject::isStickilyPositioned() const
{
    if (m_scion) { return m_scion->isStickilyPositioned(); }
    return m_stateBitfields.isStickilyPositioned();
}

bool RenderObject::shouldUsePositionedClipping() const
{
    if (m_scion) { return m_scion->shouldUsePositionedClipping(); }
    return isAbsolutelyPositioned() || isRenderSVGForeignObject();
}

bool RenderObject::isRenderText() const
{
    if (m_scion) { return m_scion->isRenderText(); }
    return m_typeFlags.contains(TypeFlag::IsText);
}

bool RenderObject::isRenderLineBreak() const
{
    if (m_scion) { return m_scion->isRenderLineBreak(); }
    return type() == Type::LineBreak;
}

bool RenderObject::isLineBreakOpportunity() const
{
    if (m_scion) { return m_scion->isLineBreakOpportunity(); }
    return isRenderLineBreak() && isWBR();
}

bool RenderObject::isBR() const
{
    if (m_scion) { return m_scion->isBR(); }
    return isRenderLineBreak() && !hasWBRLineBreakFlag();
}

bool RenderObject::isRenderBox() const
{
    if (m_scion) { return m_scion->isRenderBox(); }
    return m_typeFlags.contains(TypeFlag::IsBox);
}

bool RenderObject::isRenderTableRow() const
{
    if (m_scion) { return m_scion->isRenderTableRow(); }
    return type() == Type::TableRow;
}

bool RenderObject::isRenderView() const
{
    if (m_scion) { return m_scion->isRenderView(); }
    return type() == Type::View;
}

bool RenderObject::isInline() const
{
    if (m_scion) { return m_scion->isInline(); }
    return !m_stateBitfields.hasFlag(StateFlag::IsBlock);
}

bool RenderObject::isReplacedOrInlineBlock() const
{
    if (m_scion) { return m_scion->isReplacedOrInlineBlock(); }
    return m_stateBitfields.hasFlag(StateFlag::IsReplacedOrInlineBlock);
}

bool RenderObject::isHorizontalWritingMode() const
{
    if (m_scion) { return m_scion->isHorizontalWritingMode(); }
    return !m_stateBitfields.hasFlag(StateFlag::VerticalWritingMode);
}

bool RenderObject::hasReflection() const
{
    if (m_scion) { return m_scion->hasReflection(); }
    return hasRareData() && rareData().hasReflection;
}

bool RenderObject::isRenderFragmentedFlow() const
{
    if (m_scion) { return m_scion->isRenderFragmentedFlow(); }
    return isRenderBlockFlow() && m_typeSpecificFlags.blockFlowFlags().contains(BlockFlowFlag::IsFragmentedFlow);
}

bool RenderObject::hasOutlineAutoAncestor() const
{
    if (m_scion) { return m_scion->hasOutlineAutoAncestor(); }
    return hasRareData() && rareData().hasOutlineAutoAncestor;
}

bool RenderObject::isExcludedFromNormalLayout() const
{
    if (m_scion) { return m_scion->isExcludedFromNormalLayout(); }
    return m_stateBitfields.hasFlag(StateFlag::IsExcludedFromNormalLayout);
}

bool RenderObject::normalChildNeedsLayout() const
{
    if (m_scion) { return m_scion->normalChildNeedsLayout(); }
    return m_stateBitfields.hasFlag(StateFlag::NormalChildNeedsLayout);
}

bool RenderObject::preferredLogicalWidthsDirty() const
{
    if (m_scion) { return m_scion->preferredLogicalWidthsDirty(); }
    return m_stateBitfields.hasFlag(StateFlag::PreferredLogicalWidthsDirty);
}

bool RenderObject::hasNonVisibleOverflow() const
{
    if (m_scion) { return m_scion->hasNonVisibleOverflow(); }
    return m_stateBitfields.hasFlag(StateFlag::HasNonVisibleOverflow);
}

bool RenderObject::hasTransformRelatedProperty() const
{
    if (m_scion) { return m_scion->hasTransformRelatedProperty(); }
    return m_stateBitfields.hasFlag(StateFlag::HasTransformRelatedProperty);
}

bool RenderObject::capturedInViewTransition() const
{
    if (m_scion) { return m_scion->capturedInViewTransition(); }
    return m_stateBitfields.hasFlag(StateFlag::CapturedInViewTransition);
}

RenderView& RenderObject::view() const
{
    if (m_scion) { return m_scion->view(); }
    return *document().renderView();
}

Document& RenderObject::document() const
{
    if (m_scion) { return m_scion->document(); }
    return m_node.get().document();
}

Settings& RenderObject::settings() const
{
    if (m_scion) { return m_scion->settings(); }
    return page().settings();
}

LayoutRect RenderObject::clippedOverflowRectForRepaint(const RenderLayerModelObject* repaintContainer) const
{
    if (m_scion) { return m_scion->clippedOverflowRectForRepaint(repaintContainer); }
    return clippedOverflowRect(repaintContainer, visibleRectContextForRepaint());
}

bool RenderObject::isRenderDeprecatedFlexibleBox() const
{
    if (m_scion) { return m_scion->isRenderDeprecatedFlexibleBox(); }
    return m_type == RenderObject::Type::DeprecatedFlexibleBox;
}

bool RenderObject::isRenderFlexibleBox() const
{
    if (m_scion) { return m_scion->isRenderFlexibleBox(); }
    return m_typeFlags.contains(TypeFlag::IsFlexibleBox);
}

bool RenderObject::isFlexibleBoxIncludingDeprecated() const
{
    if (m_scion) { return m_scion->isFlexibleBoxIncludingDeprecated(); }
    return isRenderFlexibleBox() || isRenderDeprecatedFlexibleBox();
}

bool RenderObject::isRenderCombineText() const
{
    if (m_scion) { return m_scion->isRenderCombineText(); }
    return type() == Type::CombineText;
}

#if ASSERT_ENABLED
void RenderObject::setNeedsLayoutIsForbidden(bool flag) const
{
    if (m_scion) { m_scion->setNeedsLayoutIsForbidden(flag); }
    m_setNeedsLayoutForbidden = flag;
}
#endif

LocalFrame& RenderObject::frame() const
{
    if (m_scion) { return m_scion->frame(); }
    return *document().frame();
}

Page& RenderObject::page() const
{
    if (m_scion) { return m_scion->page(); }
    // The render tree will always be torn down before Frame is disconnected from Page,
    // so it's safe to assume Frame::page() is non-null as long as there are live RenderObjects.
    ASSERT(frame().page());
    return *frame().page();
}

bool RenderObject::renderTreeBeingDestroyed() const
{
    if (m_scion) { return m_scion->renderTreeBeingDestroyed(); }
    return document().renderTreeBeingDestroyed();
}

void RenderObject::setNeedsLayout(MarkingBehavior markParents)
{
    if (m_scion) {
        m_scion->setNeedsLayout(markParents);
        return;
    }
    ASSERT(!isSetNeedsLayoutForbidden());
    if (selfNeedsLayout())
        return;
    m_stateBitfields.setFlag(StateFlag::NeedsLayout);
    if (markParents == MarkContainingBlockChain)
        scheduleLayout(markContainingBlocksForLayout());
    if (hasLayer())
        setLayerNeedsFullRepaint();
}

bool RenderObject::needsSimplifiedNormalFlowLayoutOnly() const
{
    if (m_scion) { return m_scion->needsSimplifiedNormalFlowLayoutOnly(); }
    return needsSimplifiedNormalFlowLayout() && !selfNeedsLayout() && !normalChildNeedsLayout()
        && !posChildNeedsLayout() && !needsPositionedMovementLayout();
}

RenderFragmentedFlow* RenderObject::enclosingFragmentedFlow() const
{
    if (m_scion) { return m_scion->enclosingFragmentedFlow(); }
    if (fragmentedFlowState() == FragmentedFlowState::NotInsideFlow)
        return nullptr;

    return locateEnclosingFragmentedFlow();
}

bool RenderObject::isSetNeedsLayoutForbidden() const
{
    if (m_scion) { return m_scion->isSetNeedsLayoutForbidden(); }
#if ASSERT_ENABLED
    return m_setNeedsLayoutForbidden;
#else
    return false;
#endif
}

bool RenderObject::hasPotentiallyScrollableOverflow() const
{
    if (m_scion) { return m_scion->hasPotentiallyScrollableOverflow(); }
    // We only need to test one overflow dimension since 'visible' and 'clip' always get accompanied
    // with 'clip' or 'visible' in the other dimension (see Style::Adjuster::adjust).
    return hasNonVisibleOverflow() && style().overflowX() != Overflow::Clip && style().overflowX() != Overflow::Visible;
}

bool RenderObject::hasTransformOrPerspective() const
{
    if (m_scion) { return m_scion->hasTransformOrPerspective(); }
    return hasTransformRelatedProperty() && (isTransformed() || style().hasPerspective());
}

bool RenderObject::isTransformed() const
{
    if (m_scion) { return m_scion->isTransformed(); }
    return hasTransformRelatedProperty() && (style().affectsTransform() || hasSVGTransform());
}

Ref<Document> RenderObject::protectedDocument() const
{
    if (m_scion) { return m_scion->protectedDocument(); }
    return document();
}

#if ENABLE(TREE_DEBUGGING)

void printPaintOrderTreeForLiveDocuments()
{
    for (auto& document : Document::allDocuments()) {
        if (!document->renderView())
            continue;
        if (document->frame() && document->frame()->isRootFrame())
            WTFLogAlways("----------------------root frame--------------------------\n");
        WTFLogAlways("%s", document->url().string().utf8().data());
        showPaintOrderTree(document->renderView());
    }
}

void printRenderTreeForLiveDocuments()
{
    for (auto& document : Document::allDocuments()) {
        if (!document->renderView())
            continue;
        if (document->frame() && document->frame()->isRootFrame())
            WTFLogAlways("----------------------root frame--------------------------\n");
        WTFLogAlways("%s", document->url().string().utf8().data());
        showRenderTree(document->renderView());
    }
}

void printLayerTreeForLiveDocuments()
{
    for (auto& document : Document::allDocuments()) {
        if (!document->renderView())
            continue;
        if (document->frame() && document->frame()->isRootFrame())
            WTFLogAlways("----------------------root frame--------------------------\n");
        WTFLogAlways("%s", document->url().string().utf8().data());
        showLayerTree(document->renderView());
    }
}

void printGraphicsLayerTreeForLiveDocuments()
{
    for (auto& document : Document::allDocuments()) {
        if (!document->renderView())
            continue;
        if (document->frame() && document->frame()->isRootFrame()) {
            WTFLogAlways("Graphics layer tree for root document %p %s", document.ptr(), document->url().string().utf8().data());
            showGraphicsLayerTreeForCompositor(document->renderView()->compositor());
        }
    }
}

#endif // ENABLE(TREE_DEBUGGING)

} // namespace WebCore

#if ENABLE(TREE_DEBUGGING)

void showNodeTree(const WebCore::RenderObject* object)
{
    if (!object)
        return;
    object->showNodeTreeForThis();
}

void showLineTree(const WebCore::RenderObject* object)
{
    if (!object)
        return;
    object->showLineTreeForThis();
}

void showRenderTree(const WebCore::RenderObject* object)
{
    if (!object)
        return;
    object->showRenderTreeForThis();
}

#endif
