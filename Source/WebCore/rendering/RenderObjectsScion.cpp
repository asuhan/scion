/*
 * Copyright (C) 2026 Scion authors. All rights reserved.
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

#include "RenderObjectsScion.h"
#include "Document.h"
#include "EditingScion.h"
#include "HitTestLocation.h"
#include "HitTestRequest.h"
#include "HitTestResult.h"
#include "LayoutInitialContainingBlock.h"
#include "LayoutIntegrationLineLayout.h"
#include "LayoutRect.h"
#include "LayoutRectRaw.h"
#include "PseudoElementRequest.h"
#include "RenderCounter.h"
#include "RenderFragmentContainer.h"
#include "RenderLayer.h"
#include "RenderSelection.h"
#include "RenderView.h"
#include "ScrollTypes.h"
#include "VisiblePosition.h"
#include <wtf/Assertions.h>
#include <wtf/CheckedRef.h>
#include <wtf/FastMalloc.h>

extern "C" const void* RenderObjectScion_layoutBox(void*);

extern "C" void RenderObjectScion_setLayoutBox(void*, void*);

extern "C" void RenderObjectScion_clearLayoutBox(void*);

extern "C" void* RenderObjectScion_parent(const void*);

extern "C" void* RenderObjectScion_previousSibling(const void*);

extern "C" void* RenderObjectScion_nextSibling(const void*);

extern "C" int32_t RenderObjectScion_caretMaxOffset(const void*);
extern "C" int32_t RenderObjectScion_previousOffset(const void*, int32_t);

extern "C" int32_t RenderObjectScion_previousOffsetForBackwardDeletion(const void*, int32_t);

extern "C" int32_t RenderObjectScion_nextOffset(const void*, int32_t);

extern "C" bool RenderObjectScion_usesBoundaryCaching(const void*);
extern "C" void RenderObjectScion_imageChanged(void*, void*, bool, IntRectRaw);

extern "C" void* RenderObjectScion_firstChildSlow(const void*);

extern "C" bool RenderObjectScion_canUpdateSelectionOnRootLineBoxes(const void*);

extern "C" void* RenderObjectScion_childAt(const void*, uint32_t);

extern "C" void* RenderObjectScion_firstLeafChild(const void*);

extern "C" void* RenderObjectScion_lastLeafChild(const void*);

extern "C" void* RenderObjectScion_lastChildSlow(const void*);

extern "C" void RenderObjectScion_setPreviousSibling(void*, void*);

extern "C" void RenderObjectScion_setNextSibling(void*, void*);

extern "C" void* RenderObjectScion_previousInPreOrder(const void*);

extern "C" void* RenderObjectScion_previousInPreOrderStayWithin(const void*, void*);

extern "C" void* RenderObjectScion_nextInPreOrder(const void*);

extern "C" void* RenderObjectScion_nextInPreOrderStayWithin(const void*, void*);

extern "C" void* RenderObjectScion_nextInPreOrderAfterChildren(const void*);

extern "C" void* RenderObjectScion_firstNonAnonymousAncestor(const void*);

extern "C" void* RenderObjectScion_enclosingLayer(const void*);

extern "C" bool RenderObjectScion_useDarkAppearance(const void*);

extern "C" void* RenderObjectScion_enclosingBox(const void*);
extern "C" void* RenderObjectScion_enclosingScrollableContainer(const void*);
extern "C" bool RenderObjectScion_wasSkippedDuringLastLayoutDueToContentVisibility(const void*, bool*);
extern "C" bool RenderObjectScion_shouldUseTransformFromContainer(const void*, const void*);
extern "C" void* RenderObjectScion_enclosingFragmentedFlow(const void*);

extern "C" bool RenderObjectScion_canHaveGeneratedChildren(const void*);

extern "C" bool RenderObjectScion_isPseudoElement(const void*);

extern "C" bool RenderObjectScion_isRenderElement(const void*);

extern "C" bool RenderObjectScion_isRenderReplaced(const void*);

extern "C" bool RenderObjectScion_isRenderBoxModelObject(const void*);

extern "C" bool RenderObjectScion_isRenderBlock(const void*);

extern "C" bool RenderObjectScion_isRenderBlockFlow(const void*);

extern "C" bool RenderObjectScion_isRenderInline(const void*);

extern "C" bool RenderObjectScion_isRenderLayerModelObject(const void*);

extern "C" bool RenderObjectScion_isRenderQuote(const void*);

extern "C" bool RenderObjectScion_isRenderDetailsMarker(const void*);

extern "C" bool RenderObjectScion_isRenderEmbeddedObject(const void*);

extern "C" bool RenderObjectScion_isFieldset(const void*);

extern "C" bool RenderObjectScion_isRenderFileUploadControl(const void*);

extern "C" bool RenderObjectScion_isRenderFrameSet(const void*);

extern "C" bool RenderObjectScion_isRenderListBox(const void*);

extern "C" bool RenderObjectScion_isRenderListItem(const void*);

extern "C" bool RenderObjectScion_isRenderListMarker(const void*);

extern "C" bool RenderObjectScion_isRenderMedia(const void*);

extern "C" bool RenderObjectScion_isRenderMenuList(const void*);

extern "C" bool RenderObjectScion_isRenderMeter(const void*);

extern "C" bool RenderObjectScion_isRenderButton(const void*);

extern "C" bool RenderObjectScion_isRenderIFrame(const void*);

extern "C" bool RenderObjectScion_isRenderImage(const void*);

extern "C" bool RenderObjectScion_isRenderTextFragment(const void*);

extern "C" bool RenderObjectScion_isRenderReplica(const void*);

extern "C" bool RenderObjectScion_isRenderTable(const void*);

extern "C" bool RenderObjectScion_isRenderTableCell(const void*);

extern "C" bool RenderObjectScion_isRenderTableCol(const void*);

extern "C" bool RenderObjectScion_isRenderTableCaption(const void*);

extern "C" bool RenderObjectScion_isRenderTableSection(const void*);

extern "C" bool RenderObjectScion_isRenderTextControl(const void*);

extern "C" bool RenderObjectScion_isRenderSVGShape(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGResourceFilterPrimitive(const void*);

extern "C" bool RenderObjectScion_isRenderTextControlMultiLine(const void*);

extern "C" bool RenderObjectScion_isRenderTextControlSingleLine(const void*);

extern "C" bool RenderObjectScion_isRenderSearchField(const void*);

extern "C" bool RenderObjectScion_isRenderTextControlInnerBlock(const void*);

extern "C" bool RenderObjectScion_isRenderVideo(const void*);

extern "C" bool RenderObjectScion_isRenderViewTransitionCapture(const void*);

extern "C" bool RenderObjectScion_isRenderWidget(const void*);

extern "C" bool RenderObjectScion_isRenderHTMLCanvas(const void*);

extern "C" bool RenderObjectScion_isRenderGrid(const void*);

extern "C" bool RenderObjectScion_isRenderMultiColumnFlow(const void*);

extern "C" bool RenderObjectScion_isRenderMultiColumnSpannerPlaceholder(const void*);

extern "C" bool RenderObjectScion_isRenderScrollbarPart(const void*);

extern "C" bool RenderObjectScion_isDocumentElementRenderer(const void*);

extern "C" bool RenderObjectScion_isBody(const void*);

extern "C" bool RenderObjectScion_isHR(const void*);

extern "C" bool RenderObjectScion_beingDestroyed(const void*);

extern "C" void RenderObjectScion_setWasDeleted(void*);
extern "C" bool RenderObjectScion_hasRareData(const void*);

extern "C" bool RenderObjectScion_isAnonymousForPercentageResolution(const void*);

extern "C" bool RenderObjectScion_isRenderTextOrLineBreak(const void*);

extern "C" void RenderObjectScion_setIsExcludedFromNormalLayout(void*, bool);

extern "C" bool RenderObjectScion_isLegend(const void*);

extern "C" bool RenderObjectScion_isHTMLMarquee(const void*);

extern "C" bool RenderObjectScion_isTablePart(const void*);

extern "C" bool RenderObjectScion_isAfterContent(const void*);

extern "C" bool RenderObjectScion_everHadLayout(const void*);

extern "C" bool RenderObjectScion_childrenInline(const void*);

extern "C" void RenderObjectScion_setChildrenInline(void*, bool);

extern "C" void RenderObjectScion_setFragmentedFlowState(void*, bool);
extern "C" void RenderObjectScion_setFragmentedFlowStateIncludingDescendants(void*, bool, bool);

extern "C" void RenderObjectScion_setHasOutlineAutoAncestor(void*, bool);

extern "C" bool RenderObjectScion_fragmentedFlowState(const void*);

extern "C" bool RenderObjectScion_isRenderMathMLFenced(const void*);

extern "C" bool RenderObjectScion_isRenderSVGModelObject(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGRoot(const void*);
extern "C" bool RenderObjectScion_isRenderSVGBlock(const void*);

extern "C" bool RenderObjectScion_isRenderSVGRoot(const void*);

extern "C" bool RenderObjectScion_isRenderSVGContainer(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGContainer(const void*);

extern "C" bool RenderObjectScion_isRenderSVGViewportContainer(const void*);

extern "C" bool RenderObjectScion_isRenderSVGGradientStop(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGHiddenContainer(const void*);

extern "C" bool RenderObjectScion_isRenderSVGHiddenContainer(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGShape(const void*);

extern "C" bool RenderObjectScion_isRenderSVGText(const void*);

extern "C" bool RenderObjectScion_isRenderSVGInline(const void*);

extern "C" bool RenderObjectScion_isRenderSVGInlineText(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGImage(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGForeignObject(const void*);

extern "C" bool RenderObjectScion_isLegacyRenderSVGResourceContainer(const void*);

extern "C" bool RenderObjectScion_isRenderOrLegacyRenderSVGRoot(const void*);

extern "C" bool RenderObjectScion_isRenderOrLegacyRenderSVGModelObject(const void*);

extern "C" bool RenderObjectScion_isSVGLayerAwareRenderer(const void*);

extern "C" bool RenderObjectScion_isSVGRenderer(const void*);

extern "C" void RenderObjectScion_invalidateCachedBoundaries(void*);

extern "C" bool RenderObjectScion_hasIntrinsicAspectRatio(const void*);

extern "C" bool RenderObjectScion_isAnonymous(const void*);

extern "C" bool RenderObjectScion_isAnonymousBlock(const void*);

extern "C" bool RenderObjectScion_isFloating(const void*);

extern "C" bool RenderObjectScion_isPositioned(const void*);

extern "C" bool RenderObjectScion_isInFlowPositioned(const void*);

extern "C" bool RenderObjectScion_isOutOfFlowPositioned(const void*);

extern "C" bool RenderObjectScion_isFixedPositioned(const void*);
extern "C" bool RenderObjectScion_isAbsolutelyPositioned(const void*);
extern "C" bool RenderObjectScion_isAtomicInlineLevelBox(const void*);

extern "C" bool RenderObjectScion_isRelativelyPositioned(const void*);

extern "C" bool RenderObjectScion_isStickilyPositioned(const void*);

extern "C" bool RenderObjectScion_shouldUsePositionedClipping(const void*);

extern "C" bool RenderObjectScion_isRenderText(const void*);

extern "C" bool RenderObjectScion_isRenderLineBreak(const void*);

extern "C" bool RenderObjectScion_isBR(const void*);
extern "C" bool RenderObjectScion_isLineBreakOpportunity(const void*);

extern "C" bool RenderObjectScion_isRenderBox(const void*);

extern "C" bool RenderObjectScion_isRenderTableRow(const void*);

extern "C" bool RenderObjectScion_isRenderView(const void*);

extern "C" bool RenderObjectScion_isInline(const void*);

extern "C" bool RenderObjectScion_isReplacedOrInlineBlock(const void*);

extern "C" bool RenderObjectScion_isHorizontalWritingMode(const void*);

extern "C" bool RenderObjectScion_hasReflection(const void*);

extern "C" bool RenderObjectScion_isRenderFragmentedFlow(const void*);

extern "C" bool RenderObjectScion_hasOutlineAutoAncestor(const void*);

extern "C" bool RenderObjectScion_isExcludedFromNormalLayout(const void*);

extern "C" bool RenderObjectScion_isExcludedAndPlacedInBorder(const void*);

extern "C" bool RenderObjectScion_hasLayer(const void*);

extern "C" bool RenderObjectScion_hasVisibleBoxDecorations(const void*);

extern "C" bool RenderObjectScion_needsLayout(const void*);

extern "C" bool RenderObjectScion_selfNeedsLayout(const void*);

extern "C" bool RenderObjectScion_needsPositionedMovementLayout(const void*);

extern "C" bool RenderObjectScion_posChildNeedsLayout(const void*);

extern "C" bool RenderObjectScion_needsSimplifiedNormalFlowLayout(const void*);

extern "C" bool RenderObjectScion_needsSimplifiedNormalFlowLayoutOnly(const void*);

extern "C" bool RenderObjectScion_normalChildNeedsLayout(const void*);

extern "C" bool RenderObjectScion_preferredLogicalWidthsDirty(const void*);

extern "C" bool RenderObjectScion_isSelectionBorder(const void*);

extern "C" bool RenderObjectScion_hasNonVisibleOverflow(const void*);

extern "C" bool RenderObjectScion_hasPotentiallyScrollableOverflow(const void*);

extern "C" bool RenderObjectScion_hasTransformRelatedProperty(const void*);

extern "C" bool RenderObjectScion_isTransformed(const void*);

extern "C" bool RenderObjectScion_hasTransformOrPerspective(const void*);

extern "C" bool RenderObjectScion_capturedInViewTransition(const void*);

extern "C" bool RenderObjectScion_effectiveCapturedInViewTransition(const void*);

extern "C" void* RenderObjectScion_view(const void*);

extern "C" bool RenderObjectScion_isRooted(const void*);

extern "C" void* RenderObjectScion_node(const void*);

extern "C" void* RenderObjectScion_generatingNode(const void*);

extern "C" uint8_t RenderObjectScion_styleColorOptions(const void*);

extern "C" void* RenderObjectScion_nonPseudoNode(const void*);

extern "C" void* RenderObjectScion_document(const void*);

extern "C" void* RenderObjectScion_frame(void*);

extern "C" void* RenderObjectScion_page(const void*);

extern "C" const void* RenderObjectScion_settings(const void*);

extern "C" void* RenderObjectScion_container(const void*);

extern "C" void* RenderObjectScion_offsetParent(const void*);

extern "C" void* RenderObjectScion_markContainingBlocksForLayout(void*, void*);

extern "C" void RenderObjectScion_setNeedsLayout(void*, bool);

extern "C" void RenderObjectScion_clearNeedsLayout(void*, bool);

extern "C" void RenderObjectScion_setPreferredLogicalWidthsDirty(void*, bool, bool);

extern "C" void RenderObjectScion_setNeedsLayoutAndPrefWidthsRecalc(void*);

extern "C" void RenderObjectScion_invalidateBackgroundObscurationStatus(void*);

extern "C" bool RenderObjectScion_isComposited(const void*);

struct FloatPointRaw {
    float x;
    float y;
};

struct FloatQuadRaw {
    FloatPointRaw p1;
    FloatPointRaw p2;
    FloatPointRaw p3;
    FloatPointRaw p4;
};

struct HitTestLocationRaw {
    LayoutPointRaw point;
    LayoutRectRaw boundingBox;
    FloatPointRaw transformedPoint;
    FloatQuadRaw transformedRect;
    bool isRectBased;
    bool isRectilinear;
};

struct HitTestRequestRaw {
    uint32_t type;
    bool source;
};

struct OptionalHitTestRequestRaw {
    struct HitTestRequestRaw value;
    bool is_valid;
};

struct HitTestResultRaw {
    HitTestLocationRaw hitTestLocation;
    void* innerNode;
    void* innerNonSharedNode;
    LayoutPointRaw localPoint;
    void* scrollbar { nullptr };
    bool isOverWidget { false };
};

extern "C" bool RenderObjectScion_hitTest(void*, HitTestRequestRaw, HitTestResultRaw*, HitTestLocationRaw, LayoutPointRaw, uint8_t);

extern "C" const void* HitTestResultScion_innerTextIfTruncated(HitTestResultRaw, uint8_t*);

extern "C" void* RenderObjectScion_containingBlock(const void*);

extern "C" FloatPointRaw RenderObjectScion_localToAbsolute(const void*, FloatPointRaw, uint8_t, bool*);

extern "C" FloatQuadRaw RenderObjectScion_localToAbsoluteQuad(const void*, FloatQuadRaw, uint8_t, bool*);

extern "C" FloatPointRaw RenderObjectScion_absoluteToLocal(const void*, FloatPointRaw, uint8_t);

extern "C" FloatQuadRaw RenderObjectScion_absoluteToLocalQuad(const void*, FloatQuadRaw, uint8_t);

extern "C" FloatQuadRaw RenderObjectScion_localToContainerQuad(const void*, FloatQuadRaw, void*, uint8_t, bool*);

extern "C" FloatPointRaw RenderObjectScion_localToContainerPoint(const void*, FloatPointRaw, void*, uint8_t, bool*);

extern "C" const void* RenderObjectScion_style(const void*);

extern "C" const void* RenderObjectScion_firstLineStyle(const void*);

extern "C" const void* RenderObjectScion_outlineStyleForRepaint(const void*);

struct RepaintContainerStatusRaw {
    bool fullRepaintIsScheduled;
    void* renderer;
};

extern "C" RepaintContainerStatusRaw RenderObjectScion_containerForRepaint(const void*);

extern "C" void RenderObjectScion_repaintUsingContainer(const void*, void*, LayoutRectRaw, bool);

extern "C" void RenderObjectScion_repaint(const void*, bool);

extern "C" void RenderObjectScion_repaintRectangle(void*, LayoutRectRaw, bool);

extern "C" LayoutRectRaw RenderObjectScion_clippedOverflowRectForRepaint(const void*, void*);

extern "C" LayoutRectRaw RenderObjectScion_absoluteClippedOverflowRectForRepaint(const void*);

extern "C" IntRectRaw RenderObjectScion_absoluteBoundingBoxRect(const void*, bool, bool*);

extern "C" void RenderObjectScion_absoluteQuads(const void*, void*, bool*);

extern "C" void RenderTextScion_absoluteQuadsForRange(const void*, unsigned, unsigned, uint8_t, void*, bool*);
extern "C" PositionRaw RenderTextScion_positionForPointWithoutFragment(void*, LayoutPointRaw, bool);
extern "C" VisiblePositionRaw RenderTextScion_positionForPoint(void*, LayoutPointRaw, bool, void*);
extern "C" LayoutRectRaw RenderTextScion_collectSelectionGeometriesForLineBoxes(const void*, const void*, bool, void*);

extern "C" RepaintRectsRaw RenderObjectScion_rectsForRepaintingAfterLayout(const void*, void*, bool);

extern "C" bool RenderObjectScion_isFloatingOrOutOfFlowPositioned(const void*);

extern "C" bool RenderObjectScion_isInFlow(const void*);

extern "C" uint8_t RenderObjectScion_selectionState(const void*);

extern "C" void RenderObjectScion_setSelectionState(void*, uint8_t);

extern "C" void RenderObjectScion_setSelectionStateIfNeeded(void*, uint8_t);

extern "C" bool RenderObjectScion_renderTreeBeingDestroyed(const void*);

extern "C" void RenderObjectScion_destroy(void*);

extern "C" bool RenderObjectScion_isRenderDeprecatedFlexibleBox(const void*);

extern "C" bool RenderObjectScion_isRenderFlexibleBox(const void*);

extern "C" bool RenderObjectScion_isFlexibleBoxIncludingDeprecated(const void*);

extern "C" bool RenderObjectScion_isRenderCombineText(const void*);

extern "C" void RenderObjectScion_insertedIntoTree(const void*);

extern "C" void RenderObjectScion_willBeRemovedFromTree(void*);

extern "C" void RenderObjectScion_resetFragmentedFlowStateOnRemoval(void*);

extern "C" void RenderObjectScion_initializeFragmentedFlowStateOnInsertion(void*);

extern "C" bool RenderObjectScion_isSkippedContent(const void*);

extern "C" bool RenderObjectScion_isSkippedContentRoot(const void*);

extern "C" bool RenderObjectScion_isSkippedContentForLayout(const void*);

extern "C" uint8_t RenderObjectScion_usedPointerEvents(const void*);

extern "C" void RenderObjectScion_setParent(void*, void*);

extern "C" void RenderObjectScion_setNormalChildNeedsLayoutBit(void*, bool);

extern "C" void RenderObjectScion_setPosChildNeedsLayoutBit(void*, bool);

extern "C" void RenderObjectScion_setNeedsSimplifiedNormalFlowLayoutBit(void*, bool);

extern "C" bool RenderObjectScion_isSetNeedsLayoutForbidden(const void*);

extern "C" void RenderObjectScion_setNeedsLayoutIsForbidden(const void*, bool);

extern "C" void* RenderTextScion_textNode(const void*);

extern "C" const void* RenderTextScion_style(const void*);

extern "C" const void* RenderTextScion_firstLineStyle(const void*);

extern "C" const void* RenderTextScion_spellingErrorPseudoStyle(const void*);

extern "C" const void* RenderTextScion_grammarErrorPseudoStyle(const void*);

extern "C" const void* RenderTextScion_text(const void*);

extern "C" const void* RenderTextScion_originalText(const void*);

extern "C" const void* RenderTextScion_textWithoutConvertingBackslashToYenSymbol(const void*);

extern "C" IntRectRaw RenderTextScion_linesBoundingBox(const void*);

extern "C" void RenderTextScion_setTextWithOffset(const void*, const void*, uint32_t, bool);

extern "C" void RenderTextScion_setText(const void*, const void*, bool);

extern "C" bool RenderTextScion_hasRenderedText(const void*);

extern "C" bool RenderTextScion_needsVisualReordering(const void*);

extern "C" void RenderTextScion_setNeedsVisualReordering(void*);

extern "C" bool RenderTextScion_canUseSimpleFontCodePath(const void*);

extern "C" bool RenderTextScion_containsOnlyCollapsibleWhitespace(const void*);

struct RenderTextWidthsRaw {
    float min;
    float max;
    float beginMin;
    float endMin;
    float beginMax;
    float endMax;
    bool beginWS;
    bool endWS;
    bool endZeroSpace;
    bool hasBreakableChar;
    bool hasBreak;
    bool endsWithBreak;
};

extern "C" RenderTextWidthsRaw RenderTextScion_trimmedPreferredWidths(void*, float, bool*);

extern "C" void RenderTextScion_styleDidChange(void*, uint8_t, const void*);

extern "C" void* RenderTextScion_inlineWrapperForDisplayContents(void*);

extern "C" void RenderTextScion_setInlineWrapperForDisplayContents(void*, void*);

extern "C" void RenderTextScion_resetMinMaxWidth(void*);

extern "C" void RenderTextScion_removeAndDestroyLegacyTextBoxes(void*);

extern "C" int32_t RenderTextScion_previousOffset(const void*, int32_t);

extern "C" int32_t RenderTextScion_previousOffsetForBackwardDeletion(const void*, int32_t);

extern "C" int32_t RenderTextScion_nextOffset(const void*, int32_t);

struct OptionalBool {
    bool value;
    bool is_valid;
};

extern "C" void RenderTextScion_setCanUseSimplifiedTextMeasuring(void*, bool);

extern "C" OptionalBool RenderTextScion_canUseSimplifiedTextMeasuring(const void*);

extern "C" void RenderTextScion_setHasPositionDependentContentWidth(void*, bool);

extern "C" OptionalBool RenderTextScion_hasPositionDependentContentWidth(const void*);

extern "C" void RenderTextScion_setHasStrongDirectionalityContent(void*, bool);

extern "C" OptionalBool RenderTextScion_hasStrongDirectionalityContent(const void*);

extern "C" void RenderTextScion_setWk(void*, void*);

extern "C" const void* RenderElementScion_style(const void*);

extern "C" const void* RenderElementScion_firstLineStyle(const void*);

extern "C" const void* RenderElementScion_mutableStyle(void*);

extern "C" void RenderElementScion_initializeStyle(void*);

extern "C" void RenderElementScion_setStyle(void*, const void*, uint8_t);

struct PseudoElementIdentifierRaw {
    uint32_t pseudoId;
    const void* nameArgument;
};

struct StyleScrollbarStateRaw {
    uint32_t scrollbarPart;
    uint32_t hoveredPart;
    uint32_t pressedPart;
    bool isVertical;
    uint8_t buttonsPlacement;
    bool enabled;
    bool scrollCornerIsVisible;
};

struct OptionalStyleScrollbarStateRaw {
    struct StyleScrollbarStateRaw value;
    bool is_valid;
};

struct PseudoElementRequestRaw {
    struct PseudoElementIdentifierRaw identifier;
    struct OptionalStyleScrollbarStateRaw scrollbarState;
};

extern "C" const void* RenderElementScion_getUncachedPseudoStyle(void*, struct PseudoElementRequestRaw, const void*, const void*);

extern "C" void* RenderElementScion_element(const void*);

extern "C" void* RenderElementScion_firstChild(const void*);

extern "C" void* RenderElementScion_lastChild(const void*);

extern "C" const void* RenderElementScion_layoutBox(const void*);

extern "C" bool RenderElementScion_canContainFixedPositionObjects(const void*);

extern "C" bool RenderElementScion_canContainAbsolutelyPositionedObjects(const void*);

extern "C" bool RenderElementScion_shouldApplyLayoutContainment(const void*);

extern "C" bool RenderElementScion_shouldApplySizeContainment(const void*);

extern "C" bool RenderElementScion_shouldApplyStyleContainment(const void*);

extern "C" bool RenderElementScion_shouldApplyPaintContainment(const void*);

extern "C" const void* RenderElementScion_spellingErrorPseudoStyle(const void*);

extern "C" const void* RenderElementScion_grammarErrorPseudoStyle(const void*);

extern "C" void RenderElementScion_didAttachChild(void*, void*);

extern "C" void RenderElementScion_removeLayers(void*);

extern "C" void RenderElementScion_setChildNeedsLayout(void*, bool);

extern "C" void RenderElementScion_setOutOfFlowChildNeedsStaticPositionLayout(void*);

extern "C" bool RenderElementScion_hasEligibleContainmentForSizeQuery(const void*);

extern "C" bool RenderElementScion_shouldApplyLayoutOrPaintContainment(const void*);

extern "C" void RenderElementScion_setNeedsSimplifiedNormalFlowLayout(void*);

extern "C" void RenderElementScion_layoutIfNeeded(void*);

extern "C" bool RenderElementScion_repaintAfterLayoutIfNeeded(void*, void*, bool, bool, RepaintRectsRaw, RepaintRectsRaw);

extern "C" bool RenderElementScion_createsGroup(const void*);

extern "C" bool RenderElementScion_isTransparent(const void*);

extern "C" float RenderElementScion_opacity(const void*);

extern "C" bool RenderElementScion_visibleToHitTesting(const void*, const OptionalHitTestRequestRaw);

extern "C" bool RenderElementScion_hasBackground(const void*);

extern "C" bool RenderElementScion_hasMask(const void*);

extern "C" bool RenderElementScion_hasClip(const void*);

extern "C" bool RenderElementScion_hasClipOrNonVisibleOverflow(const void*);

extern "C" bool RenderElementScion_hasClipPath(const void*);

extern "C" bool RenderElementScion_isViewTransitionRoot(const void*);

extern "C" bool RenderElementScion_requiresRenderingConsolidationForViewTransition(const void*);

extern "C" bool RenderElementScion_hasOutline(const void*);

extern "C" bool RenderElementScion_hasSelfPaintingLayer(const void*);

extern "C" bool RenderElementScion_checkForRepaintDuringLayout(const void*);

struct MarginRectRaw {
    LayoutRectRaw marginRect;
    LayoutRectRaw anchorRect;
};

extern "C" MarginRectRaw RenderElementScion_absoluteAnchorRectWithScrollMargin(void*, bool*);

extern "C" bool RenderElementScion_hasFilter(const void*);

extern "C" bool RenderElementScion_hasBackdropFilter(const void*);

extern "C" bool RenderElementScion_hasBlendMode(const void*);

extern "C" bool RenderElementScion_hasContinuationChainNode(const void*);

extern "C" bool RenderElementScion_isContinuation(const void*);

extern "C" void RenderElementScion_setIsContinuation(void*);

extern "C" void RenderElementScion_setIsFirstLetter(void*);

extern "C" void* RenderElementScion_generatingElement(const void*);

extern "C" bool RenderElementScion_hasCounterNodeMap(const void*);

extern "C" void RenderElementScion_setHasCounterNodeMap(void*, bool);

extern "C" void RenderElementScion_attachRendererInternal(void*, void*, void*);

extern "C" void* RenderElementScion_detachRendererInternal(void*, void*);

struct FloatRectRaw {
    float x;
    float y;
    float width;
    float height;
};

extern "C" FloatRectRaw RenderElementScion_transformReferenceBoxRect(const void*, const void*);

extern "C" void* RenderElementScion_backdropRenderer(const void*);

extern "C" uint8_t RenderElementScion_effectiveOverflowX(const void*);

extern "C" uint8_t RenderElementScion_effectiveOverflowY(const void*);

extern "C" bool RenderElementScion_isWritingModeRoot(const void*);

extern "C" bool RenderElementScion_createsNewFormattingContext(const void*);

extern "C" bool RenderElementScion_hasCachedSVGResource(const void*);

extern "C" void RenderElementScion_insertedIntoTree(void*);

extern "C" void RenderElementScion_willBeRemovedFromTree(void*);

extern "C" bool RenderElementScion_renderBlockHasRareData(const void*);

extern "C" bool RenderElementScion_didVisitSinceLayout(const void*, uint32_t);

extern "C" void* RenderElementScion_firstChildSlow(const void*);

extern "C" void RenderElementScion_setFirstChild(void*, void*);

extern "C" void RenderElementScion_setLastChild(void*, void*);

extern "C" uint8_t RenderElementScion_imageOrientation(const void*);
extern "C" void RenderElementScion_didRemoveCachedImageClient(void*, void*);

extern "C" void* RenderLayerModelObjectNative_layer(const void* p);

extern "C" bool RenderLayerModelObjectScion_hasSelfPaintingLayer(const void* p);

extern "C" bool RenderLayerModelObjectScion_shouldPlaceVerticalScrollbarOnLeft(const void* p);

struct LayoutSizeRaw {
    int32_t width;
    int32_t height;
};

extern "C" LayoutSizeRaw RenderBoxModelObjectScion_offsetForInFlowPosition(const void* p);

extern "C" LayoutSizeRaw RenderObjectScion_offsetFromAncestorContainer(const void*, void* container);

extern "C" bool RenderBoxModelObjectScion_hasAcceleratedCompositing(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderTop(const void*);

extern "C" void RenderBoxModelObjectScion_setFirstLetterRemainingText(void*, void*);

extern "C" int32_t RenderBoxModelObjectScion_verticalMarginExtent(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderAndPaddingLogicalWidth(const void*);

extern "C" int32_t RenderBoxModelObjectScion_horizontalMarginExtent(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderBottom(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderLeft(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderRight(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderAndPaddingBefore(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderAndPaddingAfter(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderAndPaddingLogicalHeight(const void*);

extern "C" int32_t RenderBoxModelObjectScion_horizontalBorderAndPaddingExtent(const void*);

extern "C" int32_t RenderBoxModelObjectScion_borderLogicalLeft(const void* p);

extern "C" IntRectRaw RenderInlineScion_linesBoundingBox(const void*);

extern "C" LayoutRectRaw RenderInlineScion_linesVisualOverflowBoundingBox(const void*);

extern "C" LayoutSizeRaw RenderInlineScion_offsetForInFlowPositionedInline(const void*, void* child);

extern "C" int32_t RenderInlineScion_offsetLeft(const void*);

extern "C" int32_t RenderInlineScion_offsetTop(const void*);

extern "C" int32_t RenderInlineScion_offsetWidth(const void*);

extern "C" int32_t RenderInlineScion_offsetHeight(const void*);

extern "C" void RenderInlineScion_paint(void*, void*, LayoutPointRaw);

extern "C" RepaintRectsRaw RenderInlineScion_rectsForRepaintingAfterLayout(const void*, void*, bool);

extern "C" void RenderInlineScion_setWk(void*, void*);

extern "C" IntRectRaw RenderLineBreakScion_linesBoundingBox(const void*);

extern "C" bool RenderLineBreakScion_isBR(const void*);

extern "C" bool RenderLineBreakScion_isWBR(const void*);

extern "C" void RenderLineBreakScion_setWk(void*, void*);

extern "C" void RenderIFrameScion_setWk(void*, void*);

extern "C" LayoutSizeRaw RenderReplacedScion_intrinsicSize(const void*);

extern "C" LayoutRectRaw RenderReplacedScion_replacedContentRect(const void*);

extern "C" void RenderReplacedScion_paint(void*, void*, LayoutPointRaw);

extern "C" LayoutRectRaw RenderReplacedScion_selectionRectForRepaint(void*, void*, bool);

extern "C" void RenderMultiColumnSpannerPlaceholderScion_setWk(void*, void*);

extern "C" void RenderHTMLCanvasScion_setWk(void*, void*);
extern "C" void* RenderHTMLCanvasScion_canvasElement(const void*);

extern "C" void LegacyRenderSVGRootScion_setWk(void*, void*);

extern "C" void LegacyRenderSVGRootScion_localToParentTransform(const void*, double*);

extern "C" void LegacyRenderSVGRootScion_localToBorderBoxTransform(const void*, double*);

extern "C" bool LegacyRenderSVGRootScion_isLayoutSizeChanged(const void*);

extern "C" bool LegacyRenderSVGRootScion_isInLayout(const void*);

extern "C" bool LegacyRenderSVGRootScion_isEmbeddedThroughSVGImage(const void*);

extern "C" void RenderImageScion_setWk(void*, void*);

extern "C" void RenderImageScion_setImageResource(void*, void*);

extern "C" void* RenderImageScion_imageResource(const void*);

extern "C" bool RenderImageScion_canHaveChildren(const void*);

extern "C" void RenderImageScion_intrinsicSizeChanged(void*);

extern "C" void RenderImageScion_imageChanged(void*, const void*, bool, IntRectRaw);

extern "C" void RenderImageScion_notifyFinished(void*, void*);
extern "C" void RenderImageScion_paint(void*, void*, LayoutPointRaw);
extern "C" uint8_t RenderImageScion_setImageSizeForAltText(void*, void*);

extern "C" float RenderImageScion_imageDevicePixelRatio(const void*);

extern "C" bool RenderImageScion_isGeneratedContent(const void*);

extern "C" void RenderFlexibleBoxScion_setWk(void*, void*);
extern "C" void RenderFlexibleBoxScion_clearCachedFlexItemIntrinsicContentLogicalHeight(void*, const void*);
extern "C" void RenderFlexibleBoxScion_clearCachedMainSizeForFlexItem(void*, const void*);

extern "C" void RenderGridScion_setWk(void*, void*);

extern "C" void RenderDeprecatedFlexibleBoxScion_setWk(void*, void*);
extern "C" bool RenderDeprecatedFlexibleBoxScion_isStretchingChildren(const void*);

extern "C" void RenderListMarkerScion_setWk(void*, void*);

extern "C" void RenderTableSectionScion_willBeRemovedFromTree(void*);

extern "C" void RenderTableRowScion_willBeRemovedFromTree(void*);

extern "C" void RenderTableColScion_willBeRemovedFromTree(void*);

extern "C" void RenderTableColScion_insertedIntoTree(void*);
extern "C" bool RenderTableColScion_isTableColumnGroupWithColumnChildren(void*);
extern "C" bool RenderTableColScion_isTableColumn(void*);
extern "C" bool RenderTableColScion_isTableColumnGroup(void*);
extern "C" bool RenderTableColScion_isChildAllowed(const void*, void*, const void*);
extern "C" bool RenderTableColScion_canHaveChildren(const void*);

extern "C" void RenderTableCellScion_willBeRemovedFromTree(void*);

extern "C" void* RenderMultiColumnFlowScion_multiColumnBlockFlow(const void*);
extern "C" void* RenderMultiColumnFlowScion_firstMultiColumnSet(const void*);
extern "C" void* RenderMultiColumnFlowScion_lastMultiColumnSet(const void*);
extern "C" unsigned RenderMultiColumnFlowScion_columnCount(const void*);
extern "C" int32_t RenderMultiColumnFlowScion_columnWidth(const void*);
extern "C" int32_t RenderMultiColumnFlowScion_columnHeightAvailable(const void*);
extern "C" bool RenderMultiColumnFlowScion_inBalancingPass(const void*);
extern "C" bool RenderMultiColumnFlowScion_shouldRelayoutForPagination(const void*);
extern "C" bool RenderMultiColumnFlowScion_progressionIsInline(const void*);
extern "C" bool RenderMultiColumnFlowScion_progressionIsReversed(const void*);
extern "C" void RenderFragmentedFlowScion_invalidateFragments(void*, uint8_t);
extern "C" bool RenderFragmentedFlowScion_hasFragments(const void*);
extern "C" bool RenderFragmentedFlowScion_hasValidFragmentInfo(const void*);
extern "C" bool RenderFragmentedFlowScion_fragmentsHaveUniformLogicalHeight(const void*);
extern "C" bool RenderFragmentedFlowScion_pageLogicalSizeChanged(const void*);
extern "C" void RenderFragmentedFlowScion_removeFlowChildInfo(void*, void*);
extern "C" void RenderFragmentedFlowScion_repaintRectangleInFragments(const void*, LayoutRectRaw);
extern "C" void* RenderMultiColumnSetScion_nextSiblingMultiColumnSet(const void*);
extern "C" void* RenderMultiColumnSetScion_previousSiblingMultiColumnSet(const void*);
extern "C" bool RenderMultiColumnSetScion_containsRendererInFragmentedFlow(const void*, void*);
extern "C" void* RenderBoxScion_previousSiblingBox(const void*);
extern "C" void* RenderBoxScion_previousInFlowSiblingBox(const void*);
extern "C" void RenderBlockFlowScion_setMultiColumnFlow(void*, void*);
extern "C" void RenderBlockFlowScion_clearMultiColumnFlow(void*);
extern "C" void RenderLayerModelObjectScion_destroyLayer(void*);
extern "C" bool RenderBoxScion_shrinkToAvoidFloats(const void*);
extern "C" bool RenderBoxScion_canBeProgramaticallyScrolled(const void*);
extern "C" bool RenderBoxScion_hasTrimmedMargin(const void*, bool hasMarginTrimType, uint8_t marginTrimType);
extern "C" bool RenderElementScion_isFirstLetter(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingTop(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingBottom(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingLeft(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingRight(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingBefore(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingAfter(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingStart(const void*);
extern "C" int32_t RenderBoxModelObjectScion_paddingEnd(const void*);
extern "C" int32_t RenderBoxModelObjectScion_borderBefore(const void*);
extern "C" int32_t RenderBoxModelObjectScion_borderAfter(const void*);
extern "C" int32_t RenderBoxModelObjectScion_borderStart(const void*);
extern "C" int32_t RenderBoxModelObjectScion_borderEnd(const void*);
extern "C" void* RenderBoxModelObjectScion_firstLetterRemainingText(const void*);

// Takes the Swift handle, unlike RenderBoxModelObjectScion_continuation, which maps a C++ renderer
// by its dynamic type and so cannot be called from a base class destructor.
extern "C" void* RenderBoxModelObjectScion_continuationForHandle(const void*);
extern "C" void RenderFragmentedFlowScion_logicalWidthChangedInFragmentsForBlock(const void*, void*, bool*);
extern "C" void RenderBoxScion_removeFloatingOrPositionedChildFromBlockLists(void*);
extern "C" int32_t RenderFragmentedFlowScion_offsetFromLogicalTopOfFirstFragment(const void*, void*);
extern "C" bool RenderObjectScion_isRenderFragmentContainer(const void*);
extern "C" bool RenderObjectScion_isRenderMultiColumnSet(const void*);
extern "C" int32_t RenderFragmentedFlowScion_pageLogicalHeightForOffset(const void*, int32_t);
extern "C" int32_t RenderFragmentedFlowScion_pageRemainingLogicalHeightForOffset(const void*, int32_t, bool);
extern "C" int32_t RenderFragmentedFlowScion_contentLogicalWidthOfFirstFragment(const void*);
extern "C" int32_t RenderFragmentedFlowScion_contentLogicalHeightOfFirstFragment(const void*);
extern "C" void RenderMultiColumnFlowScion_setPageBreak(void*, void*, int32_t, int32_t);
extern "C" void RenderMultiColumnFlowScion_updateMinimumPageHeight(void*, void*, int32_t, int32_t);
extern "C" void RenderMultiColumnFlowScion_updateSpaceShortageForSizeContainment(void*, void*, int32_t, int32_t);
extern "C" void RenderMultiColumnFlowScion_fragmentedFlowDescendantBoxLaidOut(void*, void*);
extern "C" void* RenderMultiColumnFlowScion_fragmentAtBlockOffset(const void*, void*, int32_t, bool);
extern "C" bool RenderMultiColumnFlowScion_isPageLogicalHeightKnown(const void*);
extern "C" bool RenderMultiColumnFlowScion_shouldCheckColumnBreaks(const void*);
extern "C" void RenderMultiColumnFlowScion_setFragmentRangeForBox(void*, void*, void*, void*);
extern "C" bool RenderFragmentContainerScion_isFirstFragment(const void*);
extern "C" bool RenderFragmentContainerScion_isLastFragment(const void*);
extern "C" LayoutRectRaw RenderFragmentContainerScion_fragmentedFlowPortionRect(const void*);
extern "C" void* RenderFragmentContainerScion_fragmentedFlow(const void*);
extern "C" bool RenderFragmentContainerScion_isValid(const void*);
extern "C" int32_t RenderFragmentContainerScion_logicalTopOfFragmentedFlowContentRect(const void*, LayoutRectRaw);
extern "C" int32_t RenderFragmentContainerScion_logicalBottomOfFragmentedFlowContentRect(const void*, LayoutRectRaw);
extern "C" int32_t RenderFragmentContainerScion_pageLogicalWidth(const void*);
extern "C" int32_t RenderFragmentContainerScion_pageLogicalHeight(const void*);
extern "C" int32_t RenderFragmentContainerScion_logicalHeightOfAllFragmentedFlowContent(const void*);
extern "C" int32_t RenderMultiColumnSetScion_pageLogicalWidth(const void*);
extern "C" int32_t RenderMultiColumnSetScion_pageLogicalHeight(const void*);
extern "C" int32_t RenderMultiColumnSetScion_logicalHeightOfAllFragmentedFlowContent(const void*);
extern "C" int32_t RenderMultiColumnSetScion_pageLogicalTopForOffset(const void*, int32_t);
extern "C" void RenderFragmentedFlowScion_clearFragmentsOverflow(void*, void*);
extern "C" void RenderFragmentedFlowScion_addFragmentsVisualEffectOverflow(void*, void*);
extern "C" void RenderFragmentedFlowScion_addFragmentsVisualOverflowFromTheme(void*, void*);
extern "C" int32_t RenderBlockScion_offsetFromLogicalTopOfFirstPage(const void*);
extern "C" void LegacyRenderSVGRootScion_layout(void*);
extern "C" void RenderFragmentedFlowScion_collectLayerFragments(const void*, void*, LayoutRectRaw, LayoutRectRaw);
extern "C" LayoutRectRaw RenderFragmentedFlowScion_fragmentsBoundingBox(void*, LayoutRectRaw);
extern "C" void RenderTableCaptionScion_willBeRemovedFromTree(void*);

extern "C" void RenderTableCaptionScion_insertedIntoTree(void*);

extern "C" int32_t RenderTableCellScion_borderAfter(const void*);

extern "C" int32_t RenderTableCellScion_borderBefore(const void*);

extern "C" int32_t RenderTableCellScion_borderEnd(const void*);

extern "C" int32_t RenderTableCellScion_borderStart(const void*);

extern "C" int32_t RenderTableCellScion_borderBottom(const void*);

extern "C" int32_t RenderTableCellScion_borderTop(const void*);

extern "C" int32_t RenderTableCellScion_borderRight(const void*);

extern "C" int32_t RenderTableCellScion_borderLeft(const void*);

extern "C" int32_t RenderTableCellScion_paddingAfter(const void*);

extern "C" int32_t RenderTableCellScion_paddingBefore(const void*);

extern "C" int32_t RenderTableCellScion_paddingRight(const void*);

extern "C" int32_t RenderTableCellScion_paddingLeft(const void*);

extern "C" int32_t RenderTableCellScion_paddingBottom(const void*);

extern "C" int32_t RenderTableCellScion_paddingTop(const void*);

extern "C" uint32_t RenderTableCellScion_rowIndex(const void*);

extern "C" uint32_t RenderTableCellScion_col(const void*);

extern "C" uint32_t RenderTableCellScion_rowSpan(const void*);

extern "C" uint32_t RenderTableCellScion_colSpan(const void*);

extern "C" int32_t RenderTableCellScion_intrinsicPaddingAfter(const void*);

extern "C" int32_t RenderTableCellScion_intrinsicPaddingBefore(const void*);

extern "C" int32_t RenderTableScion_borderTop(const void*);

extern "C" int32_t RenderTableScion_borderRight(const void*);

extern "C" int32_t RenderTableScion_borderLeft(const void*);

extern "C" int32_t RenderTableScion_borderBottom(const void*);

extern "C" void RenderTableRowScion_didInsertTableCell(void*, void*, void*);

extern "C" void RenderTableSectionScion_willInsertTableRow(void*, void*, void*);

extern "C" void RenderTableScion_willInsertTableColumn(void*, void*, void*);

extern "C" void RenderTableScion_willInsertTableSection(void*, void*, void*);

extern "C" void RenderTableColScion_setWk(void*, void*);

extern "C" void RenderTableRowScion_setWk(void*, void*);

extern "C" void RenderTableSectionScion_setWk(void*, void*);

extern "C" void RenderTableScion_setWk(void*, void*);

extern "C" const void* RenderListMarkerScion_textWithSuffix(const void*);

extern "C" const void* RenderListMarkerScion_textWithoutSuffix(const void*);

extern "C" void* RenderListMarkerScion_listItem(const void*);

extern "C" bool RenderListMarkerScion_isInside(const void*);

extern "C" bool RenderListMarkerScion_isImage(const void*);

extern "C" void RenderListItemScion_updateListMarkerNumbers(void*);

extern "C" void RenderListItemScion_setNotInList(void*, bool);

extern "C" bool RenderListItemScion_notInList(const void*);

extern "C" void* RenderListItemScion_computeMarkerStyle(const void*);

extern "C" void* RenderListItemScion_markerRenderer(const void*);

extern "C" void RenderListItemScion_setMarkerRenderer(void*, void*);

extern "C" bool RenderCombineTextScion_isCombined(const void*);

extern "C" void* RenderTextFragmentScion_firstLetter(const void*);

extern "C" void RenderTextFragmentScion_setFirstLetter(void*, void*);

extern "C" bool RenderTextFragmentScion_canBeSelectionLeaf(const void*);

extern "C" void RenderTextFragmentScion_setAltText(void*, const void*);

extern "C" void* RenderMenuListScion_innerRenderer(const void*);
extern "C" void RenderMenuListScion_setInnerRenderer(void*, void*);
extern "C" void RenderMenuListScion_setOptionsChanged(void*, bool);
extern "C" void RenderMenuListScion_updateFromElement(void*);
extern "C" void RenderMenuListScion_didAttachChild(void*, void*);

extern "C" void RenderButtonScion_updateFromElement(void*);

extern "C" void RenderFileUploadControlScion_updateFromElement(void*);

extern "C" const void* RenderFileUploadControlScion_fileTextValue(const void*);

extern "C" void* RenderButtonScion_innerRenderer(const void*);

extern "C" void RenderButtonScion_setInnerRenderer(void*, void*);

extern "C" void* RenderWidgetScion_widget(const void*);

extern "C" void RenderWidgetScion_setWidget(void*, void*);

extern "C" uint8_t RenderWidgetScion_updateWidgetPosition(void*);

extern "C" bool RenderBoxScion_requiresLayerWithScrollableArea(const void*);

extern "C" bool RenderBoxScion_backgroundIsKnownToBeOpaqueInRect(const void*, LayoutRectRaw);

extern "C" int32_t RenderBoxScion_width(const void*);

extern "C" int32_t RenderBoxScion_height(const void*);

extern "C" int32_t RenderBoxScion_x(const void*);

extern "C" int32_t RenderBoxScion_y(const void*);

extern "C" void RenderBoxScion_setXLayoutUnit(void*, int32_t);

extern "C" void RenderBoxScion_setYLayoutUnit(void*, int32_t);

extern "C" int32_t RenderBoxScion_logicalTop(const void*);

extern "C" int32_t RenderBoxScion_logicalHeight(const void*);

extern "C" LayoutPointRaw RenderBoxScion_location(const void*);

extern "C" LayoutPointRaw RenderBoxScion_contentBoxLocation(const void*);

extern "C" FloatQuadRaw RenderBoxScion_absoluteContentQuad(const void*);

extern "C" LayoutSizeRaw RenderBoxScion_logicalSize(const void*);

extern "C" LayoutSizeRaw RenderBoxScion_contentLogicalSize(const void*);

extern "C" int32_t RenderBoxScion_contentLogicalWidth(const void*);

extern "C" LayoutSizeRaw RenderBoxScion_locationOffset(const void*);

extern "C" LayoutSizeRaw RenderBoxScion_size(const void*);

extern "C" LayoutRectRaw RenderBoxScion_frameRect(const void*);

extern "C" LayoutRectRaw RenderBoxScion_borderBoxRect(const void*);

extern "C" LayoutRectRaw RenderBoxScion_computedCSSContentBoxRect(const void*);

extern "C" LayoutRectRaw RenderBoxScion_layoutOverflowRect(const void*);

extern "C" void* RenderBoxScion_firstChildBox(const void*);

extern "C" void* RenderBoxScion_nextSiblingBox(const void*);

extern "C" void* RenderBoxScion_nextInFlowSiblingBox(const void*);

extern "C" LayoutRectRaw RenderBoxScion_visualOverflowRect(const void*);

extern "C" void RenderBoxScion_applyTransform(const void*, void*, const void*, FloatRectRaw, uint8_t);

extern "C" LayoutRectRaw RenderBoxScion_paddingBoxRect(const void*);

extern "C" LayoutRectRaw RenderBoxScion_paddingBoxRectIncludingScrollbar(const void*);
extern "C" LayoutRectRaw RenderBoxScion_contentBoxRect(const void*);

extern "C" int32_t RenderBoxScion_offsetWidth(const void*);

extern "C" int32_t RenderBoxScion_offsetHeight(const void*);

extern "C" int32_t RenderBoxScion_clientWidth(const void*);

extern "C" int32_t RenderBoxScion_clientHeight(const void*);

extern "C" int32_t RenderBoxScion_clientLogicalWidth(const void*);

extern "C" int32_t RenderBoxScion_clientLogicalHeight(const void*);

extern "C" void RenderBoxScion_setMarginLeft(void*, int32_t);

extern "C" void RenderBoxScion_setMarginRight(void*, int32_t);

extern "C" int32_t RenderBoxScion_marginBefore(const void*, const void*);

extern "C" int32_t RenderBoxScion_marginStart(const void*, const void*);

extern "C" void RenderBoxScion_setMarginBefore(void*, int32_t, const void*);

extern "C" void RenderBoxScion_setMarginAfter(void*, int32_t, const void*);

extern "C" bool RenderBoxScion_hitTestClipPath(const void*, HitTestLocationRaw, LayoutPointRaw);

extern "C" int32_t RenderBoxScion_minPreferredLogicalWidth(const void*);

extern "C" int32_t RenderBoxScion_maxPreferredLogicalWidth(const void*);

extern "C" void RenderBoxScion_computeAndSetBlockDirectionMargins(void*, void*);

extern "C" LayoutRectRaw RenderBoxScion_borderBoxRectInFragment(const void*, void*, bool);

struct OptionalRepaintRectsRaw {
    RepaintRectsRaw rects;
    bool is_valid;
};

struct VisibleRectContextRaw {
    bool hasPositionFixedDescendant;
    bool dirtyRectIsFlipped;
    bool descendantNeedsEnclosingIntRect;
    uint8_t options;
};

extern "C" OptionalRepaintRectsRaw RenderBoxScion_computeVisibleRectsInContainer(const void*, RepaintRectsRaw, const void*, VisibleRectContextRaw);

extern "C" OptionalRepaintRectsRaw RenderObjectScion_computeVisibleRectsInContainer(const void*, RepaintRectsRaw, const void*, VisibleRectContextRaw);

extern "C" bool LegacyRenderSVGRootScion_computeFloatVisibleRectInContainer(const void*, FloatRectRaw*, const void*, VisibleRectContextRaw);

extern "C" void LegacyRenderSVGRootScion_setNeedsBoundariesUpdate(void*);

extern "C" void LegacyRenderSVGRootScion_setNeedsTransformUpdate(void*);

extern "C" RepaintRectsRaw RenderObjectScion_computeRects(const void*, RepaintRectsRaw, const void*, VisibleRectContextRaw);

extern "C" LayoutRectRaw RenderObjectScion_computeRectForRepaint(const void*, LayoutRectRaw, const void*);

extern "C" LayoutRectRaw RenderObjectScion_clippedOverflowRect(const void*, void*, VisibleRectContextRaw);

extern "C" void* RenderObjectScion_previousInFlowSibling(const void*);

extern "C" void* RenderObjectScion_nextInFlowSibling(const void*);

extern "C" RepaintRectsRaw RenderBoxScion_localRectsForRepaint(const void*, bool);

extern "C" bool RenderBoxScion_stretchesToViewport(const void*);

extern "C" int32_t RenderBoxScion_availableLogicalWidth(const void*);

extern "C" bool RenderBoxScion_canBeScrolledAndHasScrollableArea(const void*);

extern "C" bool RenderBoxScion_canAutoscroll(const void*);

extern "C" bool RenderBoxScion_hasAutoScrollbar(const void*, uint8_t);
extern "C" int32_t RenderBoxScion_verticalScrollbarWidth(const void*);
extern "C" int32_t RenderBoxScion_horizontalScrollbarHeight(const void*);

extern "C" bool RenderBoxScion_hasAlwaysPresentScrollbar(const void*, uint8_t);

extern "C" bool RenderBoxScion_scrollsOverflow(const void*);

extern "C" bool RenderBoxScion_scrollsOverflowX(const void*);

extern "C" bool RenderBoxScion_scrollsOverflowY(const void*);

extern "C" LayoutBoxExtentRaw RenderBoxScion_scrollPaddingForViewportRect(void*, LayoutRectRaw);

extern "C" bool RenderBoxScion_isUnsplittableForPagination(const void*);

extern "C" LayoutRectRaw RenderBoxScion_overflowClipRect(const void*, LayoutPointRaw, void*, bool, uint16_t);

extern "C" LayoutRectRaw RenderBoxScion_overflowClipRectForChildLayers(const void*, LayoutPointRaw, void*, bool);

extern "C" bool RenderBoxScion_avoidsFloats(const void*);

extern "C" LayoutSizeRaw RenderBoxScion_contentSize(const void*);

extern "C" void RenderBoxScion_clearOverridingContentSize(void*);

extern "C" void RenderBoxScion_clearOverridingLogicalHeight(void*);

extern "C" void RenderBoxScion_clearOverridingLogicalWidth(void*);

extern "C" OptionalLayoutUnitRaw RenderBoxScion_overridingLogicalWidth(const void*);

extern "C" void RenderBlockScion_markPositionedObjectsForLayout(void*);

extern "C" OptionalLayoutUnitRaw RenderBoxScion_overridingLogicalHeight(const void*);

extern "C" void RenderBoxScion_setLocation(void*, int32_t, int32_t);

extern "C" int32_t RenderBoxScion_marginTop(const void*);

extern "C" int32_t RenderBoxScion_marginBottom(const void*);

extern "C" int32_t RenderBoxScion_marginLeft(const void*);

extern "C" int32_t RenderBoxScion_marginRight(const void*);

extern "C" void RenderBoxScion_updateLogicalHeight(void*);

extern "C" void RenderBoxScion_setOverridingLogicalWidthLength(void*, const void*);

extern "C" void RenderBoxScion_clearOverridingLogicalWidthLength(void*);

extern "C" void RenderBoxScion_setLogicalLeft(void*, int32_t);

extern "C" int32_t RenderBoxScion_marginAfter(const void*, const void*);

extern "C" LayoutSizeRaw RenderBoxScion_cachedSizeForOverflowClip(const void*);

extern "C" int32_t RenderBoxScion_computeLogicalWidthInFragmentUsing(const void*, uint8_t, const void*, int32_t, void*, void*);
extern "C" bool RenderBoxScion_isScrollContainerX(const void*);
extern "C" bool RenderBoxScion_isScrollContainerY(const void*);
extern "C" int32_t RenderBoxScion_contentLogicalHeight(const void*);
extern "C" int32_t RenderBoxScion_paddingBoxWidth(const void*);
extern "C" int32_t RenderBoxScion_paddingBoxHeight(const void*);
extern "C" int32_t RenderBoxScion_scrollbarLogicalHeight(const void*);
extern "C" void RenderBoxScion_setMarginTop(void*, int32_t);
extern "C" void RenderBoxScion_setMarginBottom(void*, int32_t);
extern "C" OptionalLayoutUnitRaw RenderBoxScion_firstLineBaseline(const void*);
extern "C" OptionalLayoutUnitRaw RenderBoxScion_lastLineBaseline(const void*);
extern "C" void RenderBoxScion_markForPaginationRelayoutIfNeeded(void*);
extern "C" LayoutSizeRaw RenderBoxScion_intrinsicSize(const void*);
extern "C" void RenderBoxScion_setOverridingLogicalHeightLength(void*, const void*);
extern "C" void RenderBoxScion_clearOverridingLogicalHeightLength(void*);
extern "C" FloatRectRaw RenderBoxScion_referenceBoxRect(const void*, uint8_t);
extern "C" void RenderBoxScion_clearTrimmedMarginsMarkings(void*);
extern "C" int32_t RenderBoxScion_containingBlockLogicalWidthForContentInFragment(const void*, void*);
extern "C" OptionalLayoutUnitRaw RenderBoxScion_computePercentageLogicalHeight(const void*, const void*, bool);
extern "C" OptionalLayoutUnitRaw RenderBoxScion_computeContentLogicalHeight(const void*, uint8_t, const void*, OptionalLayoutUnitRaw);
extern "C" int32_t RenderBoxScion_constrainLogicalWidthInFragmentByMinMax(const void*, int32_t, int32_t, void*, void*, bool);
extern "C" void RenderBoxScion_computeInlineDirectionMargins(const void*, void*, int32_t, OptionalLayoutUnitRaw, int32_t, int32_t*, int32_t*);
extern "C" void RenderBoxScion_computeBlockDirectionMargins(const void*, void*, int32_t*, int32_t*);
extern "C" void RenderBoxScion_repaintDuringLayoutIfMoved(void*, LayoutRectRaw);
extern "C" void RenderBoxScion_repaintOverhangingFloats(void*, bool);

extern "C" void RenderBlockScion_scrollbarsChanged(void*, bool, bool);

extern "C" void RenderBlockFlowScion_layoutBlock(void*, bool, int32_t);

extern "C" bool RenderObjectScion_isDescendantOf(const void*, const void*);

extern "C" int32_t RenderBoxScion_offsetLeft(const void*);

extern "C" int32_t RenderBoxScion_offsetTop(const void*);

extern "C" LayoutPointRaw RenderBoxScion_flipForWritingModeForChild(const void*, void*, LayoutPointRaw);

extern "C" LayoutRectRaw RenderBoxScion_flipForWritingMode(const void*, LayoutRectRaw);

extern "C" LayoutPointRaw RenderBoxScion_flipForWritingModePoint(const void*, LayoutPointRaw);

extern "C" LayoutPointRaw RenderBoxScion_topLeftLocation(const void*);

extern "C" LayoutSizeRaw RenderBoxScion_topLeftLocationOffset(const void*);

extern "C" LayoutRectRaw RenderBoxScion_visualOverflowRectForPropagation(const void*, const void*);

extern "C" LayoutRectRaw RenderBoxScion_layoutOverflowRectForPropagation(const void*, const void*);

extern "C" bool RenderBoxScion_hasRenderOverflow(const void*);

extern "C" bool RenderBoxScion_hasVisualOverflow(const void*);

extern "C" bool RenderBoxScion_needsPreferredWidthsRecalculation(const void*);

extern "C" IntPointRaw RenderBoxScion_scrollPosition(const void*);

extern "C" bool RenderBoxScion_hasRelativeLogicalHeight(const void*);

extern "C" void RenderBoxScion_styleWillChange(void*, uint8_t, const void*);

extern "C" void RenderBoxScion_willBeDestroyed(void*);

extern "C" void RenderBlockFlowScion_dirtyLineFromChangedChild(void*);

struct PositiveAndNegativeMarginRaw {
    int32_t positive;
    int32_t negative;
};

extern "C" PositiveAndNegativeMarginRaw RenderBlockFlowScion_marginBeforeEstimateForChild(const void*, void*, int32_t, int32_t);

extern "C" bool RenderBoxScion_shouldTrimChildMargin(const void*, uint8_t, void*);

extern "C" void RenderBoxScion_mapLocalToContainer(const void*, void*, void*, uint8_t, bool*);

extern "C" void RenderObjectScion_mapLocalToContainer(const void*, void*, void*, uint8_t, bool*);

extern "C" void RenderBoxScion_mapAbsoluteToLocalPoint(const void*, uint8_t, void*);

extern "C" const void* RenderBoxScion_pushMappingToContainer(const void*, const void*, void*);
extern "C" const void* RenderInlineScion_pushMappingToContainer(const void*, const void*, void*);

extern "C" void RenderBlockScion_insertPositionedObject(void*, void*);

extern "C" void RenderBlockScion_removePositionedObjects(void*, void*, bool);

extern "C" void RenderBlockScion_addPercentHeightDescendant(void*, void*);

extern "C" void RenderBlockScion_setHasMarginBeforeQuirk(void*, bool);

extern "C" void RenderBlockScion_setHasMarginAfterQuirk(void*, bool);

extern "C" bool RenderBlockScion_hasMarginBeforeQuirk(const void*);

extern "C" bool RenderBlockScion_hasMarginAfterQuirk(const void*);

extern "C" void RenderBlockScion_markForPaginationRelayoutIfNeeded(void*);
extern "C" bool RenderBlockScion_hasPercentHeightDescendants(const void*);
extern "C" uint32_t RenderTextScion_countRenderedCharacterOffsetsUntil(const void*, uint32_t);
extern "C" uint32_t RenderTextScion_length(const void*);
extern "C" uint16_t RenderTextScion_characterAt(const void*, uint32_t);
extern "C" const void* RenderTextScion_layoutBox(const void*);
extern "C" int32_t RenderInlineScion_marginLeft(const void*);
extern "C" int32_t RenderInlineScion_marginBottom(const void*);
extern "C" int32_t RenderInlineScion_marginStart(const void*, const void*);
extern "C" int32_t RenderInlineScion_marginEnd(const void*, const void*);
extern "C" int32_t RenderInlineScion_marginBefore(const void*, const void*);
extern "C" int32_t RenderInlineScion_marginAfter(const void*, const void*);

extern "C" int32_t RenderBlockScion_borderTop(const void*);

extern "C" int32_t RenderBlockScion_borderBottom(const void*);

extern "C" int32_t RenderBlockScion_borderLeft(const void*);

extern "C" int32_t RenderBlockScion_borderRight(const void*);

extern "C" int32_t RenderBlockScion_borderBefore(const void*);

extern "C" void RenderBlockScion_setMarginBeforeForChild(const void*, void*, int32_t);

struct FirstLetterRenderObjectsRaw {
    void* firstLetter;
    void* firstLetterContainer;
};

extern "C" FirstLetterRenderObjectsRaw RenderBlockScion_getFirstLetter(const void*, void*);

extern "C" void RenderBlockScion_setMarginAfterForChild(const void*, void*, int32_t);

extern "C" bool RenderBlockScion_canHaveChildren(const void*);

extern "C" bool RenderBlockScion_hasPositionedObjects(const void*);

extern "C" OptionalLayoutUnitRaw RenderBlockScion_availableLogicalHeightForPercentageComputation(const void*);

extern "C" int32_t RenderBlockScion_logicalLeftOffsetForContent(const void*);

extern "C" bool RenderBlockScion_shouldResetChildLogicalHeightBeforeLayout(const void*);

extern "C" void RenderBlockScion_layout(void*);

extern "C" void RenderBlockScion_paint(void*, void*, LayoutPointRaw);

extern "C" const void* RenderBlockScion_debugDescription(const void*);

extern "C" bool RenderBlockScion_isInlineBlockOrInlineTable(const void*);

extern "C" bool RenderBlockScion_isSelfCollapsingBlock(const void*);

extern "C" const void* RenderBlockScion_outlineStyleForRepaint(const void*);

extern "C" void RenderBlockFlowScion_willBeDestroyed(void*);

extern "C" int32_t RenderBlockFlowScion_collapsedMarginAfter(const void*);

extern "C" void* RenderBlockFlowScion_multiColumnFlow(const void*);

extern "C" bool RenderBlockFlowScion_requiresColumns(const void*, int32_t);

extern "C" bool RenderBlockFlowScion_willCreateColumns(const void*, bool hasDesiredColumnCount, uint32_t desiredColumnCount);

extern "C" bool RenderBlockFlowScion_containsFloats(const void*);

extern "C" bool RenderBlockFlowScion_containsFloat(const void*, void*);

extern "C" void RenderBlockFlowScion_deleteLines(void*);

extern "C" void RenderBlockFlowScion_addFloatsToNewParent(const void*, void*);

extern "C" void RenderBlockFlowScion_removeFloatingObjects(void*);

extern "C" int32_t RenderBlockFlowScion_lowestFloatLogicalBottom(void*, uint8_t);
extern "C" PositionRaw RenderBlockFlowScion_positionForPointWithoutFragment(void*, LayoutPointRaw, bool);
extern "C" VisiblePositionRaw RenderBlockFlowScion_positionForPoint(void*, LayoutPointRaw, bool, void*);

extern "C" void RenderBlockFlowScion_setChildrenInline(void*, bool);

extern "C" void* RenderBlockFlowScion_inlineLayout(void*);

extern "C" bool RenderBlockFlowScion_hasInlineLayout(const void*);

extern "C" void RenderBlockFlowScion_invalidateLineLayoutPath(void*, uint8_t);

extern "C" bool RenderBlockFlowScion_shouldInvalidateLineLayoutPath(void*, void*, bool);

extern "C" int64_t RenderBlockFlowScion_lineIndexAfterPageBreak(void*);

extern "C" void RenderBlockFlowScion_lineLayoutStyleWillChange(void*, void*, const void*, uint8_t);

extern "C" bool RenderBlockFlowScion_inlineLayoutHasDetachedContent(const void*);

extern "C" int32_t RenderBlockFlowScion_maxPositiveMarginBefore(const void*);

extern "C" int32_t RenderBlockFlowScion_maxNegativeMarginBefore(const void*);

extern "C" int32_t RenderBlockFlowScion_maxPositiveMarginAfter(const void*);

extern "C" int32_t RenderBlockFlowScion_maxNegativeMarginAfter(const void*);

extern "C" void RenderBlockFlowScion_styleWillChange(void*, uint8_t, const void*);

extern "C" OptionalLayoutUnitRaw RenderBlockFlowScion_firstLineBaseline(const void*);

extern "C" void RenderBlockFlowScion_setWk(void*, void*);

struct ComputedMarginValuesRaw {
    int32_t before;
    int32_t after;
    int32_t start;
    int32_t end;
};

struct LogicalExtentComputedValuesRaw {
    int32_t extent;
    int32_t position;
    struct ComputedMarginValuesRaw margins;
};

extern "C" bool RenderViewScion_printing(const void*);

extern "C" void RenderViewScion_updateHitTestResult(void*, HitTestResultRaw*, LayoutPointRaw);

extern "C" int32_t RenderViewScion_pageOrViewLogicalHeight(const void*);

extern "C" void* RenderViewScion_selection(const void*);

extern "C" bool RenderViewScion_requiresLayer(const void*);

extern "C" bool RenderViewScion_isChildAllowed(const void*, void*, const void*);

extern "C" void RenderViewScion_layout(void*);

extern "C" void RenderViewScion_updateLogicalWidth(void*);

extern "C" struct LogicalExtentComputedValuesRaw RenderViewScion_computeLogicalHeight(const void*, int32_t, int32_t);

extern "C" int32_t RenderViewScion_availableLogicalHeight(void*, bool);

extern "C" int32_t RenderViewScion_viewHeight(const void*);

extern "C" int32_t RenderViewScion_viewWidth(const void*);

extern "C" int32_t RenderViewScion_viewLogicalWidth(const void*);

extern "C" int32_t RenderViewScion_clientLogicalWidthForFixedPosition(const void*);

extern "C" int32_t RenderViewScion_clientLogicalHeightForFixedPosition(const void*);

extern "C" int32_t RenderViewScion_viewLogicalHeight(const void*);

extern "C" void* RenderViewScion_frameView(const void*);

extern "C" const void* RenderViewScion_initialContainingBlock(const void*);

extern "C" void* RenderViewScion_layoutState(const void*);

extern "C" bool RenderViewScion_needsRepaintHackAfterCompositingLayerUpdateForDebugOverlaysOnly(const void*);

extern "C" void RenderViewScion_updateQuirksMode(const void*);

extern "C" bool RenderViewScion_needsEventRegionUpdateForNonCompositedFrame(const void*);

extern "C" void RenderViewScion_setNeedsEventRegionUpdateForNonCompositedFrame(void*, bool);

extern "C" OptionalRepaintRectsRaw RenderViewScion_computeVisibleRectsInContainer(const void*, RepaintRectsRaw, const void*, VisibleRectContextRaw);

extern "C" void RenderViewScion_repaintRootContents(const void*);

extern "C" void RenderViewScion_repaintViewRectangle(const void*, LayoutRectRaw);

extern "C" void RenderViewScion_repaintViewAndCompositedLayers(void*);

extern "C" void RenderViewScion_paint(void*, void*, LayoutPointRaw);

extern "C" void* RenderViewScion_rendererForRootBackground(const void*);

extern "C" struct IntRectRaw RenderViewScion_printRect(const void*);

extern "C" IntRectRaw RenderViewScion_unscaledDocumentRect(const void*);

extern "C" struct LayoutRectRaw RenderViewScion_unextendedBackgroundRect(const void*);

extern "C" struct LayoutRectRaw RenderViewScion_backgroundRect(const void*);

extern "C" IntRectRaw RenderViewScion_documentRect(const void*);

extern "C" bool RenderViewScion_rootElementShouldPaintBaseBackground(const void*);

extern "C" bool RenderViewScion_shouldPaintBaseBackground(const void*);

extern "C" bool RenderViewScion_hasQuotesNeedingUpdate(const void*);

struct FloatSizeRaw {
    float width;
    float height;
};

extern "C" FloatSizeRaw RenderViewScion_sizeForCSSDefaultViewportUnits(const void*);

extern "C" void RenderViewScion_setHasQuotesNeedingUpdate(void*, bool);

extern "C" void RenderViewScion_addCounterNeedingUpdate(void*, void*);

extern "C" void RenderViewScion_takeCountersNeedingUpdate(void*, void*);

extern "C" void RenderViewScion_incrementRendersWithOutline(void*);

extern "C" void RenderViewScion_decrementRendersWithOutline(void*);

extern "C" bool RenderViewScion_hasRenderersWithOutline(const void*);

extern "C" bool RenderViewScion_hasSoftwareFilters(const void*);

extern "C" uint64_t RenderViewScion_rendererCount(const void*);

extern "C" void RenderViewScion_didCreateRenderer(void*);

extern "C" void RenderViewScion_didDestroyRenderer(void*);

extern "C" void RenderViewScion_updateVisibleViewportRect(const void*, IntRectRaw);

extern "C" void RenderViewScion_resumePausedImageAnimationsIfNeeded(const void*, IntRectRaw);

extern "C" void RenderViewScion_layerChildrenChangedDuringStyleChange(void*, void*);

extern "C" void* RenderViewScion_takeStyleChangeLayerTreeMutationRoot(const void*);

extern "C" void* RenderViewScion_viewTransitionRoot(const void*);

extern "C" void RenderViewScion_styleDidChange(void*, uint8_t, const void*);

extern "C" void RenderViewScion_mapLocalToContainer(const void*, void*, void*, uint8_t, bool*);

extern "C" void* RenderViewScion_pushMappingToContainer(const void*, const void*, void*);

extern "C" void RenderViewScion_mapAbsoluteToLocalPoint(const void*, uint8_t, void*);

extern "C" bool RenderViewScion_requiresColumns(const void*, int32_t desiredColumnCount);

extern "C" void RenderViewScion_computeColumnCountAndWidth(void*);

extern "C" void RenderViewScion_updateInitialContainingBlockSize(void*);

extern "C" bool RenderViewScion_shouldUsePrintingLayout(const void*);

extern "C" void RenderViewScion_setWk(void*, void*);

extern "C" void* RepaintRegionAccumulator_create(void*);

extern "C" void RepaintRegionAccumulator_destroy(void*);

extern "C" void RenderViewScion_registerBoxWithScrollSnapPositions(void*, const void*);

extern "C" void RenderViewScion_unregisterBoxWithScrollSnapPositions(void*, const void*);

extern "C" void RenderViewScion_registerContainerQueryBox(void*, const void*);

extern "C" void RenderViewScion_unregisterContainerQueryBox(void*, const void*);

extern "C" void RenderViewScion_boxesWithScrollSnapPositions(const void*, void*);

extern "C" void RenderViewScion_containerQueryBoxes(const void*, void*);

namespace {

WebCore::FloatRect toFloatRect(const FloatRectRaw& r)
{
    return { r.x, r.y, r.width, r.height };
}

FloatRectRaw toFloatRectRaw(const WebCore::FloatRect& r)
{
    return { r.x(), r.y(), r.width(), r.height() };
}

} // namespace

namespace WebCore {

Layout::Box* RenderObjectScion::layoutBox() { return static_cast<Layout::Box*>(const_cast<void*>(RenderObjectScion_layoutBox(m_handle))); }

void RenderObjectScion::setLayoutBox(Layout::Box& box) { RenderObjectScion_setLayoutBox(m_handle, &box); }

void RenderObjectScion::clearLayoutBox() { RenderObjectScion_clearLayoutBox(m_handle); }

RenderElement* RenderObjectScion::parent() const { return static_cast<RenderElement*>(RenderObjectScion_parent(m_handle)); }

RenderObject* RenderObjectScion::previousSibling() const { return static_cast<RenderObject*>(RenderObjectScion_previousSibling(m_handle)); }

RenderObject* RenderObjectScion::nextSibling() const { return static_cast<RenderObject*>(RenderObjectScion_nextSibling(m_handle)); }

int RenderObjectScion::caretMaxOffset() const { return RenderObjectScion_caretMaxOffset(m_handle); }

int RenderObjectScion::previousOffset(int current) const { return RenderObjectScion_previousOffset(m_handle, current); }

int RenderObjectScion::previousOffsetForBackwardDeletion(int current) const { return RenderObjectScion_previousOffsetForBackwardDeletion(m_handle, current); }

int RenderObjectScion::nextOffset(int current) const { return RenderObjectScion_nextOffset(m_handle, current); }

bool RenderObjectScion::usesBoundaryCaching() const { return RenderObjectScion_usesBoundaryCaching(m_handle); }

void RenderObjectScion::imageChanged(CachedImage* image, const IntRect* rect)
{
    RenderObjectScion_imageChanged(m_handle, image, rect, rect ? IntRectRaw { { rect->x(), rect->y() }, { rect->width(), rect->height() } } : IntRectRaw {});
}

RenderObject* RenderObjectScion::firstChildSlow() const { return static_cast<RenderObject*>(RenderObjectScion_firstChildSlow(m_handle)); }

RenderObject* RenderObjectScion::lastChildSlow() const { return static_cast<RenderObject*>(RenderObjectScion_lastChildSlow(m_handle)); }

RenderObject* RenderObjectScion::previousInPreOrder() const { return static_cast<RenderObject*>(RenderObjectScion_previousInPreOrder(m_handle)); }

RenderObject* RenderObjectScion::previousInPreOrder(const RenderObject* stayWithin) const { return static_cast<RenderObject*>(RenderObjectScion_previousInPreOrderStayWithin(m_handle, const_cast<void*>(static_cast<const void*>(stayWithin)))); }

RenderObject* RenderObjectScion::nextInPreOrder() const { return static_cast<RenderObject*>(RenderObjectScion_nextInPreOrder(m_handle)); }

RenderObject* RenderObjectScion::nextInPreOrder(const RenderObject* stayWithin) const { return static_cast<RenderObject*>(RenderObjectScion_nextInPreOrderStayWithin(m_handle, const_cast<void*>(static_cast<const void*>(stayWithin)))); }

RenderObject* RenderObjectScion::nextInPreOrderAfterChildren() const { return static_cast<RenderObject*>(RenderObjectScion_nextInPreOrderAfterChildren(m_handle)); }

RenderElement* RenderObjectScion::firstNonAnonymousAncestor() const { return static_cast<RenderElement*>(RenderObjectScion_firstNonAnonymousAncestor(m_handle)); }

RenderLayer* RenderObjectScion::enclosingLayer() const { return static_cast<RenderLayer*>(RenderObjectScion_enclosingLayer(m_handle)); }

bool RenderObjectScion::useDarkAppearance() const { return RenderObjectScion_useDarkAppearance(m_handle); }

RenderBox& RenderObjectScion::enclosingBox() const { return *static_cast<RenderBox*>(RenderObjectScion_enclosingBox(m_handle)); }

RenderBox* RenderObjectScion::enclosingScrollableContainer() const { return static_cast<RenderBox*>(RenderObjectScion_enclosingScrollableContainer(m_handle)); }

std::optional<bool> RenderObjectScion::wasSkippedDuringLastLayoutDueToContentVisibility() const
{
    bool wasSkipped = false;
    if (!RenderObjectScion_wasSkippedDuringLastLayoutDueToContentVisibility(m_handle, &wasSkipped))
        return std::nullopt;
    return wasSkipped;
}

bool RenderObjectScion::shouldUseTransformFromContainer(const RenderObject* containerObject) const { return RenderObjectScion_shouldUseTransformFromContainer(m_handle, containerObject); }

RenderFragmentedFlow* RenderObjectScion::enclosingFragmentedFlow() const { return static_cast<RenderFragmentedFlow*>(RenderObjectScion_enclosingFragmentedFlow(m_handle)); }

bool RenderObjectScion::canHaveGeneratedChildren() const { return RenderObjectScion_canHaveGeneratedChildren(m_handle); }

bool RenderObjectScion::isPseudoElement() const { return RenderObjectScion_isPseudoElement(m_handle); }

bool RenderObjectScion::isRenderElement() const { return RenderObjectScion_isRenderElement(m_handle); }

bool RenderObjectScion::isRenderReplaced() const { return RenderObjectScion_isRenderReplaced(m_handle); }

bool RenderObjectScion::isRenderBoxModelObject() const { return RenderObjectScion_isRenderBoxModelObject(m_handle); }

bool RenderObjectScion::isRenderBlock() const { return RenderObjectScion_isRenderBlock(m_handle); }

bool RenderObjectScion::isRenderBlockFlow() const { return RenderObjectScion_isRenderBlockFlow(m_handle); }

bool RenderObjectScion::isRenderInline() const { return RenderObjectScion_isRenderInline(m_handle); }

bool RenderObjectScion::isRenderLayerModelObject() const { return RenderObjectScion_isRenderLayerModelObject(m_handle); }

bool RenderObjectScion::isRenderQuote() const { return RenderObjectScion_isRenderQuote(m_handle); }

bool RenderObjectScion::isRenderDetailsMarker() const { return RenderObjectScion_isRenderDetailsMarker(m_handle); }

bool RenderObjectScion::isRenderEmbeddedObject() const { return RenderObjectScion_isRenderEmbeddedObject(m_handle); }

bool RenderObjectScion::isFieldset() const { return RenderObjectScion_isFieldset(m_handle); }

bool RenderObjectScion::isRenderFileUploadControl() const { return RenderObjectScion_isRenderFileUploadControl(m_handle); }

bool RenderObjectScion::isRenderFrameSet() const { return RenderObjectScion_isRenderFrameSet(m_handle); }

bool RenderObjectScion::isRenderListBox() const { return RenderObjectScion_isRenderListBox(m_handle); }

bool RenderObjectScion::isRenderListItem() const { return RenderObjectScion_isRenderListItem(m_handle); }

bool RenderObjectScion::isRenderListMarker() const { return RenderObjectScion_isRenderListMarker(m_handle); }

bool RenderObjectScion::isRenderMedia() const { return RenderObjectScion_isRenderMedia(m_handle); }

bool RenderObjectScion::isRenderMenuList() const { return RenderObjectScion_isRenderMenuList(m_handle); }

bool RenderObjectScion::isRenderMeter() const { return RenderObjectScion_isRenderMeter(m_handle); }

bool RenderObjectScion::isRenderButton() const { return RenderObjectScion_isRenderButton(m_handle); }

bool RenderObjectScion::isRenderIFrame() const { return RenderObjectScion_isRenderIFrame(m_handle); }

bool RenderObjectScion::isRenderImage() const { return RenderObjectScion_isRenderImage(m_handle); }

bool RenderObjectScion::isRenderTextFragment() const { return RenderObjectScion_isRenderTextFragment(m_handle); }

bool RenderObjectScion::isRenderReplica() const { return RenderObjectScion_isRenderReplica(m_handle); }

bool RenderObjectScion::isRenderTable() const { return RenderObjectScion_isRenderTable(m_handle); }

bool RenderObjectScion::isRenderTableCell() const { return RenderObjectScion_isRenderTableCell(m_handle); }

bool RenderObjectScion::isRenderTableCol() const { return RenderObjectScion_isRenderTableCol(m_handle); }

bool RenderObjectScion::isRenderTableCaption() const { return RenderObjectScion_isRenderTableCaption(m_handle); }

bool RenderObjectScion::isRenderTableSection() const { return RenderObjectScion_isRenderTableSection(m_handle); }

bool RenderObjectScion::isRenderTextControl() const { return RenderObjectScion_isRenderTextControl(m_handle); }

bool RenderObjectScion::isRenderSVGShape() const { return RenderObjectScion_isRenderSVGShape(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGResourceFilterPrimitive() const { return RenderObjectScion_isLegacyRenderSVGResourceFilterPrimitive(m_handle); }

bool RenderObjectScion::isRenderTextControlMultiLine() const { return RenderObjectScion_isRenderTextControlMultiLine(m_handle); }

bool RenderObjectScion::isRenderTextControlSingleLine() const { return RenderObjectScion_isRenderTextControlSingleLine(m_handle); }

bool RenderObjectScion::isRenderSearchField() const { return RenderObjectScion_isRenderSearchField(m_handle); }

bool RenderObjectScion::isRenderTextControlInnerBlock() const { return RenderObjectScion_isRenderTextControlInnerBlock(m_handle); }

bool RenderObjectScion::isRenderVideo() const { return RenderObjectScion_isRenderVideo(m_handle); }

bool RenderObjectScion::isRenderViewTransitionCapture() const { return RenderObjectScion_isRenderViewTransitionCapture(m_handle); }

bool RenderObjectScion::isRenderWidget() const { return RenderObjectScion_isRenderWidget(m_handle); }

bool RenderObjectScion::isRenderHTMLCanvas() const { return RenderObjectScion_isRenderHTMLCanvas(m_handle); }

bool RenderObjectScion::isRenderGrid() const { return RenderObjectScion_isRenderGrid(m_handle); }

bool RenderObjectScion::isRenderMultiColumnFlow() const { return RenderObjectScion_isRenderMultiColumnFlow(m_handle); }

bool RenderObjectScion::isRenderMultiColumnSpannerPlaceholder() const { return RenderObjectScion_isRenderMultiColumnSpannerPlaceholder(m_handle); }

bool RenderObjectScion::isRenderScrollbarPart() const { return RenderObjectScion_isRenderScrollbarPart(m_handle); }

bool RenderObjectScion::isDocumentElementRenderer() const { return RenderObjectScion_isDocumentElementRenderer(m_handle); }

bool RenderObjectScion::isBody() const { return RenderObjectScion_isBody(m_handle); }

bool RenderObjectScion::isHR() const { return RenderObjectScion_isHR(m_handle); }

bool RenderObjectScion::beingDestroyed() const { return RenderObjectScion_beingDestroyed(m_handle); }

RenderObjectScion::~RenderObjectScion() { RenderObjectScion_setWasDeleted(m_handle); }

bool RenderObjectScion::hasRareData() const { return RenderObjectScion_hasRareData(m_handle); }

bool RenderObjectScion::isAnonymousForPercentageResolution() const { return RenderObjectScion_isAnonymousForPercentageResolution(m_handle); }

bool RenderObjectScion::isRenderTextOrLineBreak() const { return RenderObjectScion_isRenderTextOrLineBreak(m_handle); }

void RenderObjectScion::setIsExcludedFromNormalLayout(bool excluded) { RenderObjectScion_setIsExcludedFromNormalLayout(m_handle, excluded); }

bool RenderObjectScion::isLegend() const { return RenderObjectScion_isLegend(m_handle); }

bool RenderObjectScion::isHTMLMarquee() const { return RenderObjectScion_isHTMLMarquee(m_handle); }

bool RenderObjectScion::isTablePart() const { return RenderObjectScion_isTablePart(m_handle); }

extern "C" bool RenderObjectScion_isBeforeContent(const void*);
extern "C" bool RenderObjectScion_isBeforeOrAfterContent(const void*);
extern "C" void RenderObjectScion_getTransformFromContainer(const void*, LayoutSizeRaw, void*);

bool RenderObjectScion::isBeforeContent() const { return RenderObjectScion_isBeforeContent(m_handle); }

bool RenderObjectScion::isBeforeOrAfterContent() const { return RenderObjectScion_isBeforeOrAfterContent(m_handle); }

void RenderObjectScion::getTransformFromContainer(const LayoutSize& offsetInContainer, TransformationMatrix& transform) const
{
    RenderObjectScion_getTransformFromContainer(m_handle, { offsetInContainer.width().rawValue(), offsetInContainer.height().rawValue() }, &transform);
}

bool RenderObjectScion::isAfterContent() const { return RenderObjectScion_isAfterContent(m_handle); }

bool RenderObjectScion::everHadLayout() const { return RenderObjectScion_everHadLayout(m_handle); }

bool RenderObjectScion::childrenInline() const { return RenderObjectScion_childrenInline(m_handle); }

void RenderObjectScion::setChildrenInline(bool b) { RenderObjectScion_setChildrenInline(m_handle, b); }

void RenderObjectScion::setFragmentedFlowState(RenderObject::FragmentedFlowState state)
{
    RenderObjectScion_setFragmentedFlowState(m_handle, state == RenderObject::FragmentedFlowState::InsideFlow);
}

void RenderObjectScion::setFragmentedFlowStateIncludingDescendants(RenderObject::FragmentedFlowState state, RenderObject::SkipDescendentFragmentedFlow skipDescendentFragmentedFlow)
{
    RenderObjectScion_setFragmentedFlowStateIncludingDescendants(m_handle, state == RenderObject::FragmentedFlowState::InsideFlow, skipDescendentFragmentedFlow == RenderObject::SkipDescendentFragmentedFlow::Yes);
}

void RenderObjectScion::setHasOutlineAutoAncestor(bool hasOutlineAutoAncestor)
{
    RenderObjectScion_setHasOutlineAutoAncestor(m_handle, hasOutlineAutoAncestor);
}

RenderObject::FragmentedFlowState RenderObjectScion::fragmentedFlowState() const
{
    return RenderObjectScion_fragmentedFlowState(m_handle)
        ? RenderObject::FragmentedFlowState::InsideFlow
        : RenderObject::FragmentedFlowState::NotInsideFlow;
}

bool RenderObjectScion::isRenderMathMLFenced() const { return RenderObjectScion_isRenderMathMLFenced(m_handle); }

bool RenderObjectScion::isRenderSVGModelObject() const { return RenderObjectScion_isRenderSVGModelObject(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGRoot() const { return RenderObjectScion_isLegacyRenderSVGRoot(m_handle); }
bool RenderObjectScion::isRenderSVGBlock() const { return RenderObjectScion_isRenderSVGBlock(m_handle); }

bool RenderObjectScion::isRenderSVGRoot() const { return RenderObjectScion_isRenderSVGRoot(m_handle); }

bool RenderObjectScion::isRenderSVGContainer() const { return RenderObjectScion_isRenderSVGContainer(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGContainer() const { return RenderObjectScion_isLegacyRenderSVGContainer(m_handle); }

bool RenderObjectScion::isRenderSVGViewportContainer() const { return RenderObjectScion_isRenderSVGViewportContainer(m_handle); }

bool RenderObjectScion::isRenderSVGGradientStop() const { return RenderObjectScion_isRenderSVGGradientStop(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGHiddenContainer() const { return RenderObjectScion_isLegacyRenderSVGHiddenContainer(m_handle); }

bool RenderObjectScion::isRenderSVGHiddenContainer() const { return RenderObjectScion_isRenderSVGHiddenContainer(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGShape() const { return RenderObjectScion_isLegacyRenderSVGShape(m_handle); }

bool RenderObjectScion::isRenderSVGText() const { return RenderObjectScion_isRenderSVGText(m_handle); }

bool RenderObjectScion::isRenderSVGInline() const { return RenderObjectScion_isRenderSVGInline(m_handle); }

bool RenderObjectScion::isRenderSVGInlineText() const { return RenderObjectScion_isRenderSVGInlineText(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGImage() const { return RenderObjectScion_isLegacyRenderSVGImage(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGForeignObject() const { return RenderObjectScion_isLegacyRenderSVGForeignObject(m_handle); }

bool RenderObjectScion::isLegacyRenderSVGResourceContainer() const { return RenderObjectScion_isLegacyRenderSVGResourceContainer(m_handle); }

bool RenderObjectScion::isRenderOrLegacyRenderSVGRoot() const { return RenderObjectScion_isRenderOrLegacyRenderSVGRoot(m_handle); }

bool RenderObjectScion::isRenderOrLegacyRenderSVGModelObject() const { return RenderObjectScion_isRenderOrLegacyRenderSVGModelObject(m_handle); }

bool RenderObjectScion::isSVGLayerAwareRenderer() const { return RenderObjectScion_isSVGLayerAwareRenderer(m_handle); }

bool RenderObjectScion::isSVGRenderer() const { return RenderObjectScion_isSVGRenderer(m_handle); }

void RenderObjectScion::invalidateCachedBoundaries() { RenderObjectScion_invalidateCachedBoundaries(m_handle); }

bool RenderObjectScion::hasIntrinsicAspectRatio() const { return RenderObjectScion_hasIntrinsicAspectRatio(m_handle); }

bool RenderObjectScion::isAnonymous() const { return RenderObjectScion_isAnonymous(m_handle); }

bool RenderObjectScion::isAnonymousBlock() const { return RenderObjectScion_isAnonymousBlock(m_handle); }

bool RenderObjectScion::isFloating() const { return RenderObjectScion_isFloating(m_handle); }

bool RenderObjectScion::isPositioned() const { return RenderObjectScion_isPositioned(m_handle); }

bool RenderObjectScion::isInFlowPositioned() const { return RenderObjectScion_isInFlowPositioned(m_handle); }

bool RenderObjectScion::isOutOfFlowPositioned() const { return RenderObjectScion_isOutOfFlowPositioned(m_handle); }

bool RenderObjectScion::isFixedPositioned() const { return RenderObjectScion_isFixedPositioned(m_handle); }

bool RenderObjectScion::isAbsolutelyPositioned() const { return RenderObjectScion_isAbsolutelyPositioned(m_handle); }

bool RenderObjectScion::isAtomicInlineLevelBox() const { return RenderObjectScion_isAtomicInlineLevelBox(m_handle); }

bool RenderObjectScion::isRelativelyPositioned() const { return RenderObjectScion_isRelativelyPositioned(m_handle); }

bool RenderObjectScion::isStickilyPositioned() const { return RenderObjectScion_isStickilyPositioned(m_handle); }

bool RenderObjectScion::shouldUsePositionedClipping() const { return RenderObjectScion_shouldUsePositionedClipping(m_handle); }

bool RenderObjectScion::isRenderText() const { return RenderObjectScion_isRenderText(m_handle); }

bool RenderObjectScion::isRenderLineBreak() const { return RenderObjectScion_isRenderLineBreak(m_handle); }

bool RenderObjectScion::isBR() const { return RenderObjectScion_isBR(m_handle); }

bool RenderObjectScion::isLineBreakOpportunity() const { return RenderObjectScion_isLineBreakOpportunity(m_handle); }

bool RenderObjectScion::isRenderBox() const { return RenderObjectScion_isRenderBox(m_handle); }

bool RenderObjectScion::isRenderTableRow() const { return RenderObjectScion_isRenderTableRow(m_handle); }

bool RenderObjectScion::isRenderView() const { return RenderObjectScion_isRenderView(m_handle); }

bool RenderObjectScion::isInline() const { return RenderObjectScion_isInline(m_handle); }

bool RenderObjectScion::isReplacedOrInlineBlock() const { return RenderObjectScion_isReplacedOrInlineBlock(m_handle); }

bool RenderObjectScion::isHorizontalWritingMode() const { return RenderObjectScion_isHorizontalWritingMode(m_handle); }

bool RenderObjectScion::hasReflection() const { return RenderObjectScion_hasReflection(m_handle); }

bool RenderObjectScion::isRenderFragmentedFlow() const { return RenderObjectScion_isRenderFragmentedFlow(m_handle); }

bool RenderObjectScion::hasOutlineAutoAncestor() const { return RenderObjectScion_hasOutlineAutoAncestor(m_handle); }

bool RenderObjectScion::isExcludedFromNormalLayout() const { return RenderObjectScion_isExcludedFromNormalLayout(m_handle); }

bool RenderObjectScion::isExcludedAndPlacedInBorder() const { return RenderObjectScion_isExcludedAndPlacedInBorder(m_handle); }

bool RenderObjectScion::hasLayer() const { return RenderObjectScion_hasLayer(m_handle); }

bool RenderObjectScion::hasVisibleBoxDecorations() const { return RenderObjectScion_hasVisibleBoxDecorations(m_handle); }

bool RenderObjectScion::needsLayout() const { return RenderObjectScion_needsLayout(m_handle); }

bool RenderObjectScion::selfNeedsLayout() const { return RenderObjectScion_selfNeedsLayout(m_handle); }

bool RenderObjectScion::needsPositionedMovementLayout() const { return RenderObjectScion_needsPositionedMovementLayout(m_handle); }

bool RenderObjectScion::posChildNeedsLayout() const { return RenderObjectScion_posChildNeedsLayout(m_handle); }

bool RenderObjectScion::needsSimplifiedNormalFlowLayout() const { return RenderObjectScion_needsSimplifiedNormalFlowLayout(m_handle); }

bool RenderObjectScion::needsSimplifiedNormalFlowLayoutOnly() const { return RenderObjectScion_needsSimplifiedNormalFlowLayoutOnly(m_handle); }

bool RenderObjectScion::normalChildNeedsLayout() const { return RenderObjectScion_normalChildNeedsLayout(m_handle); }

bool RenderObjectScion::preferredLogicalWidthsDirty() const { return RenderObjectScion_preferredLogicalWidthsDirty(m_handle); }

bool RenderObjectScion::isSelectionBorder() const { return RenderObjectScion_isSelectionBorder(m_handle); }

bool RenderObjectScion::hasNonVisibleOverflow() const { return RenderObjectScion_hasNonVisibleOverflow(m_handle); }

bool RenderObjectScion::hasPotentiallyScrollableOverflow() const { return RenderObjectScion_hasPotentiallyScrollableOverflow(m_handle); }

bool RenderObjectScion::hasTransformRelatedProperty() const { return RenderObjectScion_hasTransformRelatedProperty(m_handle); }

bool RenderObjectScion::isTransformed() const { return RenderObjectScion_isTransformed(m_handle); }

bool RenderObjectScion::hasTransformOrPerspective() const { return RenderObjectScion_hasTransformOrPerspective(m_handle); }

bool RenderObjectScion::capturedInViewTransition() const { return RenderObjectScion_capturedInViewTransition(m_handle); }

bool RenderObjectScion::effectiveCapturedInViewTransition() const { return RenderObjectScion_effectiveCapturedInViewTransition(m_handle); }

RenderView& RenderObjectScion::view() const { return *static_cast<RenderView*>(RenderObjectScion_view(m_handle)); }

bool RenderObjectScion::isRooted() const { return RenderObjectScion_isRooted(m_handle); }

Node* RenderObjectScion::node() const { return static_cast<Node*>(RenderObjectScion_node(m_handle)); }

Node* RenderObjectScion::generatingNode() const { return static_cast<Node*>(RenderObjectScion_generatingNode(m_handle)); }

OptionSet<StyleColorOptions> RenderObjectScion::styleColorOptions() const { return OptionSet<StyleColorOptions>::fromRaw(RenderObjectScion_styleColorOptions(m_handle)); }

Node* RenderObjectScion::nonPseudoNode() const { return static_cast<Node*>(RenderObjectScion_nonPseudoNode(m_handle)); }

Document& RenderObjectScion::document() const { return *static_cast<Document*>(RenderObjectScion_document(m_handle)); }

Ref<Document> RenderObjectScion::protectedDocument() const { return document(); }

LocalFrame& RenderObjectScion::frame() { return *static_cast<LocalFrame*>(RenderObjectScion_frame(m_handle)); }

Page& RenderObjectScion::page() const { return *const_cast<Page*>(static_cast<const Page*>(RenderObjectScion_page(m_handle))); }

Settings& RenderObjectScion::settings() const { return *const_cast<Settings*>(static_cast<const Settings*>(RenderObjectScion_settings(m_handle))); }

RenderElement* RenderObjectScion::container() const { return static_cast<RenderElement*>(RenderObjectScion_container(m_handle)); }

RenderBoxModelObject* RenderObjectScion::offsetParent() const { return static_cast<RenderBoxModelObject*>(RenderObjectScion_offsetParent(m_handle)); }

RenderElement* RenderObjectScion::markContainingBlocksForLayout(RenderElement* layoutRoot) { return static_cast<RenderElement*>(RenderObjectScion_markContainingBlocksForLayout(m_handle, layoutRoot)); }

void RenderObjectScion::setNeedsLayout(MarkingBehavior markParents) { RenderObjectScion_setNeedsLayout(m_handle, markParents == MarkContainingBlockChain); }

void RenderObjectScion::clearNeedsLayout(RenderObject::HadSkippedLayout hadSkippedLayout)
{
    RenderObjectScion_clearNeedsLayout(m_handle, hadSkippedLayout == RenderObject::HadSkippedLayout::Yes);
}

void RenderObjectScion::setPreferredLogicalWidthsDirty(bool shouldBeDirty, MarkingBehavior markParents) { RenderObjectScion_setPreferredLogicalWidthsDirty(m_handle, shouldBeDirty, markParents == MarkContainingBlockChain); }

void RenderObjectScion::setNeedsLayoutAndPrefWidthsRecalc() { RenderObjectScion_setNeedsLayoutAndPrefWidthsRecalc(m_handle); }

void RenderObjectScion::invalidateBackgroundObscurationStatus() { RenderObjectScion_invalidateBackgroundObscurationStatus(m_handle); }

bool RenderObjectScion::isComposited() const { return RenderObjectScion_isComposited(m_handle); }

namespace {

LayoutPointRaw convertLayoutPoint(const LayoutPoint& point) { return { point.x().rawValue(), point.y().rawValue() }; }

LayoutRectRaw convertLayoutRect(const LayoutRect& r)
{
    return { r.x().rawValue(), r.y().rawValue(), r.width().rawValue(), r.height().rawValue() };
}

FloatPointRaw convertFloatPoint(const FloatPoint& point) { return { point.x(), point.y() }; }

FloatQuadRaw convertFloatQuad(const FloatQuad& q)
{
    return {
        convertFloatPoint(q.p1()),
        convertFloatPoint(q.p2()),
        convertFloatPoint(q.p3()),
        convertFloatPoint(q.p4())
    };
}

HitTestLocationRaw convertHitTestLocation(const HitTestLocation& hitTestLocation)
{
    return {
        convertLayoutPoint(hitTestLocation.point()),
        convertLayoutRect(hitTestLocation.boundingBox()),
        convertFloatPoint(hitTestLocation.transformedPoint()),
        convertFloatQuad(hitTestLocation.transformedRect()),
        hitTestLocation.isRectBasedTest(),
        hitTestLocation.isRectilinear()
    };
}

LayoutPoint convertLayoutPoint(const LayoutPointRaw& point) { return { LayoutUnit::fromRawValue(point.x), LayoutUnit::fromRawValue(point.y) }; }

LayoutRect convertLayoutRect(const LayoutRectRaw& r)
{
    return { LayoutUnit::fromRawValue(r.x), LayoutUnit::fromRawValue(r.y), LayoutUnit::fromRawValue(r.width), LayoutUnit::fromRawValue(r.height) };
}

FloatPoint convertFloatPoint(const FloatPointRaw& point) { return { point.x, point.y }; }

FloatQuad convertFloatQuad(const FloatQuadRaw& q)
{
    return {
        convertFloatPoint(q.p1),
        convertFloatPoint(q.p2),
        convertFloatPoint(q.p3),
        convertFloatPoint(q.p4)
    };
}

HitTestLocation convertHitTestLocation(const HitTestLocationRaw& hitTestLocation)
{
    return {
        convertLayoutPoint(hitTestLocation.point),
        convertLayoutRect(hitTestLocation.boundingBox),
        convertFloatPoint(hitTestLocation.transformedPoint),
        convertFloatQuad(hitTestLocation.transformedRect),
        hitTestLocation.isRectBased,
        hitTestLocation.isRectilinear
    };
}

} // namespace

extern "C" WEBCORE_EXPORT void FloatQuadVector_append(void* vectorRaw, FloatQuadRaw quad)
{
    static_cast<Vector<FloatQuad>*>(vectorRaw)->append(convertFloatQuad(quad));
}

String innerTextIfTruncatedScion(const HitTestResult& result, TextDirection& dir)
{
    HitTestResultRaw resultRaw { convertHitTestLocation(result.hitTestLocation()), result.innerNode(), result.innerNonSharedNode(), convertLayoutPoint(result.localPoint()) };
    uint8_t dirRaw = static_cast<uint8_t>(dir);
    // The Swift side hands over a heap-allocated copy.
    std::unique_ptr<const String> text(static_cast<const String*>(HitTestResultScion_innerTextIfTruncated(resultRaw, &dirRaw)));
    dir = static_cast<TextDirection>(dirRaw);
    return *text;
}

extern "C" WEBCORE_EXPORT bool RenderObject_hitTest(void* p, HitTestRequestRaw requestRaw, HitTestResultRaw* resultRaw, HitTestLocationRaw locationInContainerRaw, LayoutPointRaw accumulatedOffsetRaw, uint8_t hitTestFilterRaw)
{
    HitTestRequest request(requestRaw.source ? HitTestSource::User : HitTestSource::Script, OptionSet<HitTestRequest::Type>::fromRaw(requestRaw.type));
    HitTestResult result(convertHitTestLocation(resultRaw->hitTestLocation));
    result.setInnerNode(static_cast<Node*>(resultRaw->innerNode));
    result.setInnerNonSharedNode(static_cast<Node*>(resultRaw->innerNonSharedNode));
    result.setLocalPoint(convertLayoutPoint(resultRaw->localPoint));
    result.setIsOverWidget(resultRaw->isOverWidget);
    bool testResult = static_cast<RenderObject*>(p)->hitTest(request, result, convertHitTestLocation(locationInContainerRaw), convertLayoutPoint(accumulatedOffsetRaw), static_cast<HitTestFilter>(hitTestFilterRaw));
    resultRaw->hitTestLocation = convertHitTestLocation(result.hitTestLocation());
    resultRaw->innerNode = result.innerNode();
    resultRaw->innerNonSharedNode = result.innerNonSharedNode();
    resultRaw->localPoint = convertLayoutPoint(result.localPoint());
    if (result.scrollbar())
        resultRaw->scrollbar = result.scrollbar();
    resultRaw->isOverWidget = result.isOverWidget();
    return testResult;
}

bool RenderObjectScion::hitTest(const HitTestRequest& request, HitTestResult& result, const HitTestLocation& locationInContainer, const LayoutPoint& accumulatedOffset, HitTestFilter hitTestFilter)
{
    HitTestRequestRaw requestRaw { request.type().toRaw(), request.userTriggered() };
    HitTestResultRaw resultRaw { convertHitTestLocation(result.hitTestLocation()), result.innerNode(), result.innerNonSharedNode(), convertLayoutPoint(result.localPoint()) };
    resultRaw.isOverWidget = result.isOverWidget();
    bool testResult = RenderObjectScion_hitTest(
        m_handle,
        requestRaw,
        &resultRaw,
        convertHitTestLocation(locationInContainer),
        convertLayoutPoint(accumulatedOffset),
        static_cast<uint8_t>(hitTestFilter));
    result.setHitTestLocation(convertHitTestLocation(resultRaw.hitTestLocation));
    result.setInnerNode(static_cast<Node*>(resultRaw.innerNode));
    result.setInnerNonSharedNode(static_cast<Node*>(resultRaw.innerNonSharedNode));
    result.setLocalPoint(convertLayoutPoint(resultRaw.localPoint));
    if (resultRaw.scrollbar)
        result.setScrollbar(static_cast<Scrollbar*>(resultRaw.scrollbar));
    result.setIsOverWidget(resultRaw.isOverWidget);
    return testResult;
}

RenderBlock* RenderObjectScion::containingBlock() const { return static_cast<RenderBlock*>(RenderObjectScion_containingBlock(m_handle)); }

FloatPoint RenderObjectScion::localToAbsolute(const FloatPoint& localPoint, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    return convertFloatPoint(RenderObjectScion_localToAbsolute(m_handle, convertFloatPoint(localPoint), mode.toRaw(), wasFixed));
}

bool RenderObjectScion::canUpdateSelectionOnRootLineBoxes() const
{
    return RenderObjectScion_canUpdateSelectionOnRootLineBoxes(m_handle);
}

FloatQuad RenderObjectScion::localToContainerQuad(const FloatQuad& quad, const RenderLayerModelObject* container, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    return convertFloatQuad(RenderObjectScion_localToContainerQuad(m_handle, convertFloatQuad(quad), const_cast<RenderLayerModelObject*>(container), mode.toRaw(), wasFixed));
}

FloatPoint RenderObjectScion::localToContainerPoint(const FloatPoint& point, const RenderLayerModelObject* container, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    const auto raw = RenderObjectScion_localToContainerPoint(m_handle, FloatPointRaw { point.x(), point.y() }, const_cast<RenderLayerModelObject*>(container), mode.toRaw(), wasFixed);
    return { raw.x, raw.y };
}

RenderObject* RenderObjectScion::childAt(unsigned index) const
{
    return static_cast<RenderObject*>(RenderObjectScion_childAt(m_handle, index));
}

RenderObject* RenderObjectScion::firstLeafChild() const
{
    return static_cast<RenderObject*>(RenderObjectScion_firstLeafChild(m_handle));
}

RenderObject* RenderObjectScion::lastLeafChild() const
{
    return static_cast<RenderObject*>(RenderObjectScion_lastLeafChild(m_handle));
}

FloatQuad RenderObjectScion::localToAbsoluteQuad(const FloatQuad& quad, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    return convertFloatQuad(RenderObjectScion_localToAbsoluteQuad(m_handle, convertFloatQuad(quad), mode.toRaw(), wasFixed));
}

FloatPoint RenderObjectScion::absoluteToLocal(const FloatPoint& containerPoint, OptionSet<MapCoordinatesMode> mode) const
{
    return convertFloatPoint(RenderObjectScion_absoluteToLocal(m_handle, convertFloatPoint(containerPoint), mode.toRaw()));
}

FloatQuad RenderObjectScion::absoluteToLocalQuad(const FloatQuad& quad, OptionSet<MapCoordinatesMode> mode) const
{
    return convertFloatQuad(RenderObjectScion_absoluteToLocalQuad(m_handle, convertFloatQuad(quad), mode.toRaw()));
}

const RenderStyle& RenderObjectScion::style() const { return *static_cast<const RenderStyle*>(RenderObjectScion_style(m_handle)); }

const RenderStyle& RenderObjectScion::firstLineStyle() const { return *static_cast<const RenderStyle*>(RenderObjectScion_firstLineStyle(m_handle)); }

const RenderStyle& RenderObjectScion::outlineStyleForRepaint() const { return *static_cast<const RenderStyle*>(RenderObjectScion_outlineStyleForRepaint(m_handle)); }

RenderObject::RepaintContainerStatus RenderObjectScion::containerForRepaint() const
{
    const auto r = RenderObjectScion_containerForRepaint(m_handle);
    return { r.fullRepaintIsScheduled, static_cast<const RenderLayerModelObject*>(r.renderer) };
}

namespace {

LayoutRect convertLayoutRectRaw(const LayoutRectRaw& r)
{
    return { LayoutUnit::fromRawValue(r.x), LayoutUnit::fromRawValue(r.y), LayoutUnit::fromRawValue(r.width), LayoutUnit::fromRawValue(r.height) };
}

} // namespace

void RenderObjectScion::repaintUsingContainer(SingleThreadWeakPtr<const RenderLayerModelObject>&& repaintContainer, const LayoutRect& r, bool shouldClipToLayer) const
{
    RenderObjectScion_repaintUsingContainer(m_handle, const_cast<RenderLayerModelObject*>(repaintContainer.get()), convertLayoutRect(r), shouldClipToLayer);
}

void RenderObjectScion::repaint(RenderObject::ForceRepaint forceRepaint) const
{
    RenderObjectScion_repaint(m_handle, forceRepaint == RenderObject::ForceRepaint::Yes);
}

void RenderObjectScion::repaintRectangle(const LayoutRect& repaintRect, bool shouldClipToLayer) const
{
    RenderObjectScion_repaintRectangle(m_handle, convertLayoutRect(repaintRect), shouldClipToLayer);
}

LayoutRect RenderObjectScion::clippedOverflowRectForRepaint(const RenderLayerModelObject* repaintContainer) const
{
    return convertLayoutRectRaw(
        RenderObjectScion_clippedOverflowRectForRepaint(
            m_handle, const_cast<RenderLayerModelObject*>(repaintContainer)));
}

LayoutRect RenderObjectScion::absoluteClippedOverflowRectForRepaint() const
{
    return convertLayoutRectRaw(RenderObjectScion_absoluteClippedOverflowRectForRepaint(m_handle));
}

void RenderBoxScion::absoluteQuads(Vector<FloatQuad>& quads, bool* wasFixed) const
{
    RenderObjectScion_absoluteQuads(m_handle, &quads, wasFixed);
}

void RenderInlineScion::absoluteQuads(Vector<FloatQuad>& quads, bool* wasFixed) const
{
    RenderObjectScion_absoluteQuads(m_handle, &quads, wasFixed);
}

void RenderLineBreakScion::absoluteQuads(Vector<FloatQuad>& quads, bool* wasFixed) const
{
    RenderObjectScion_absoluteQuads(m_handle, &quads, wasFixed);
}

void RenderBlockScion::absoluteQuads(Vector<FloatQuad>& quads, bool* wasFixed) const
{
    RenderObjectScion_absoluteQuads(m_handle, &quads, wasFixed);
}

void RenderViewScion::absoluteQuads(Vector<FloatQuad>& quads, bool* wasFixed) const
{
    RenderObjectScion_absoluteQuads(m_handle, &quads, wasFixed);
}

void RenderTextScion::absoluteQuads(Vector<FloatQuad>& quads, bool* wasFixed) const
{
    RenderObjectScion_absoluteQuads(m_handle, &quads, wasFixed);
}

Position RenderTextScion::positionForPoint(const LayoutPoint& point, HitTestSource source)
{
    return positionFromRaw(RenderTextScion_positionForPointWithoutFragment(m_handle, { point.x().rawValue(), point.y().rawValue() }, static_cast<bool>(source)));
}

VisiblePosition RenderTextScion::positionForPoint(const LayoutPoint& point, HitTestSource source, const RenderFragmentContainer* fragment)
{
    auto raw = RenderTextScion_positionForPoint(m_handle, { point.x().rawValue(), point.y().rawValue() }, static_cast<bool>(source), fragment ? fragment->scion() : nullptr);
    return { positionFromRaw(raw.deepPosition), static_cast<Affinity>(raw.affinity) };
}

Vector<FloatQuad> RenderTextScion::absoluteQuadsForRange(unsigned startOffset, unsigned endOffset, OptionSet<RenderObject::BoundingRectBehavior> behavior, bool* wasFixed) const
{
    Vector<FloatQuad> quads;
    RenderTextScion_absoluteQuadsForRange(m_handle, startOffset, endOffset, behavior.toRaw(), &quads, wasFixed);
    return quads;
}

LayoutRect RenderTextScion::collectSelectionGeometriesForLineBoxes(const RenderLayerModelObject* repaintContainer, bool clipToVisibleContent, Vector<FloatQuad>* quads) const
{
    return convertLayoutRectRaw(RenderTextScion_collectSelectionGeometriesForLineBoxes(m_handle, repaintContainer ? repaintContainer->scion() : nullptr, clipToVisibleContent, quads));
}

bool RenderObjectScion::isDescendantOf(const RenderObject* ancestor) const
{
    return RenderObjectScion_isDescendantOf(m_handle, ancestor);
}

IntRect RenderObjectScion::absoluteBoundingBoxRect(bool useTransforms, bool* wasFixed) const
{
    const auto r = RenderObjectScion_absoluteBoundingBoxRect(m_handle, useTransforms, wasFixed);
    return { { r.location.x, r.location.y }, { r.size.width, r.size.height } };
}

namespace {

RenderObject::RepaintRects convertRepaintRectsRaw(const RepaintRectsRaw& rects)
{
    return { convertLayoutRectRaw(rects.clippedOverflowRect), rects.outlineBoundsRect.is_valid ? convertLayoutRectRaw(rects.outlineBoundsRect.rect) : LayoutRect {} };
}

} // namespace

RenderObject::RepaintRects RenderObjectScion::rectsForRepaintingAfterLayout(const RenderLayerModelObject* repaintContainer, RepaintOutlineBounds repaintOutlineBounds) const
{
    return convertRepaintRectsRaw(
        RenderObjectScion_rectsForRepaintingAfterLayout(
            m_handle, const_cast<RenderLayerModelObject*>(repaintContainer), repaintOutlineBounds == RepaintOutlineBounds::Yes));
}

bool RenderObjectScion::isFloatingOrOutOfFlowPositioned() const { return RenderObjectScion_isFloatingOrOutOfFlowPositioned(m_handle); }

bool RenderObjectScion::isInFlow() const { return RenderObjectScion_isInFlow(m_handle); }

RenderObject::HighlightState RenderObjectScion::selectionState() const
{
    return static_cast<RenderObject::HighlightState>(RenderObjectScion_selectionState(m_handle));
}

void RenderObjectScion::setSelectionState(RenderObject::HighlightState state)
{
    RenderObjectScion_setSelectionState(m_handle, static_cast<uint8_t>(state));
}

void RenderObjectScion::setSelectionStateIfNeeded(RenderObject::HighlightState state)
{
    RenderObjectScion_setSelectionStateIfNeeded(m_handle, static_cast<uint8_t>(state));
}

void RenderBoxModelObjectScion::setSelectionState(RenderObject::HighlightState state)
{
    RenderObjectScion_setSelectionState(m_handle, static_cast<uint8_t>(state));
}

void RenderTextScion::setSelectionState(RenderObject::HighlightState state)
{
    RenderObjectScion_setSelectionState(m_handle, static_cast<uint8_t>(state));
}

bool RenderObjectScion::renderTreeBeingDestroyed() const { return RenderObjectScion_renderTreeBeingDestroyed(m_handle); }

void RenderObjectScion::destroy() { RenderObjectScion_destroy(m_handle); }

bool RenderObjectScion::isRenderDeprecatedFlexibleBox() const { return RenderObjectScion_isRenderDeprecatedFlexibleBox(m_handle); }

bool RenderObjectScion::isRenderFlexibleBox() const { return RenderObjectScion_isRenderFlexibleBox(m_handle); }

bool RenderObjectScion::isFlexibleBoxIncludingDeprecated() const { return RenderObjectScion_isFlexibleBoxIncludingDeprecated(m_handle); }

bool RenderObjectScion::isRenderCombineText() const { return RenderObjectScion_isRenderCombineText(m_handle); }

void RenderObjectScion::insertedIntoTree() { RenderObjectScion_insertedIntoTree(m_handle); }

void RenderObjectScion::willBeRemovedFromTree() { RenderObjectScion_willBeRemovedFromTree(m_handle); }

void RenderObjectScion::resetFragmentedFlowStateOnRemoval() { RenderObjectScion_resetFragmentedFlowStateOnRemoval(m_handle); }

void RenderObjectScion::initializeFragmentedFlowStateOnInsertion() { RenderObjectScion_initializeFragmentedFlowStateOnInsertion(m_handle); }

bool RenderObjectScion::isSkippedContent() const { return RenderObjectScion_isSkippedContent(m_handle); }

bool RenderObjectScion::isSkippedContentRoot() const { return RenderObjectScion_isSkippedContentRoot(m_handle); }

LayoutSize RenderObjectScion::offsetFromAncestorContainer(const RenderElement& container) const
{
    const auto offset = RenderObjectScion_offsetFromAncestorContainer(m_handle, const_cast<RenderElement*>(&container));
    return { LayoutUnit::fromRawValue(offset.width), LayoutUnit::fromRawValue(offset.height) };
}

bool RenderObjectScion::isSkippedContentForLayout() const { return RenderObjectScion_isSkippedContentForLayout(m_handle); }

PointerEvents RenderObjectScion::usedPointerEvents() const { return static_cast<PointerEvents>(RenderObjectScion_usedPointerEvents(m_handle)); }

void RenderObjectScion::setPreviousSibling(RenderObject* previous) { RenderObjectScion_setPreviousSibling(m_handle, previous); }

void RenderObjectScion::setNextSibling(RenderObject* next) { RenderObjectScion_setNextSibling(m_handle, next); }

void RenderObjectScion::setParent(RenderElement* parent) { RenderObjectScion_setParent(m_handle, parent); }

void RenderObjectScion::setNormalChildNeedsLayoutBit(bool b) { RenderObjectScion_setNormalChildNeedsLayoutBit(m_handle, b); }

void RenderObjectScion::setPosChildNeedsLayoutBit(bool b) { RenderObjectScion_setPosChildNeedsLayoutBit(m_handle, b); }

void RenderObjectScion::setNeedsSimplifiedNormalFlowLayoutBit(bool b) { RenderObjectScion_setNeedsSimplifiedNormalFlowLayoutBit(m_handle, b); }

bool RenderObjectScion::isSetNeedsLayoutForbidden() const { return RenderObjectScion_isSetNeedsLayoutForbidden(m_handle); }

#if ASSERT_ENABLED
void RenderObjectScion::setNeedsLayoutIsForbidden(bool flag) const { RenderObjectScion_setNeedsLayoutIsForbidden(m_handle, flag); }
#endif

const RenderStyle& RenderElementScion::style() const
{
    return *static_cast<const RenderStyle*>(RenderElementScion_style(m_handle));
}

const RenderStyle& RenderElementScion::firstLineStyle() const
{
    return *static_cast<const RenderStyle*>(RenderElementScion_firstLineStyle(m_handle));
}

RenderStyle& RenderElementScion::mutableStyle()
{
    return *static_cast<RenderStyle*>(const_cast<void*>(RenderElementScion_mutableStyle(m_handle)));
}

void RenderElementScion::initializeStyle()
{
    RenderElementScion_initializeStyle(m_handle);
}

extern "C" bool RenderObjectScion_isBlockLevelBox(const void*);
extern "C" void RenderElementScion_paintAsInlineBlock(void*, void*, LayoutPointRaw);

bool RenderObjectScion::isBlockLevelBox() const
{
    return RenderObjectScion_isBlockLevelBox(m_handle);
}

void RenderElementScion::paintAsInlineBlock(PaintInfo& paintInfo, const LayoutPoint& childPoint)
{
    RenderElementScion_paintAsInlineBlock(m_handle, &paintInfo, convertLayoutPoint(childPoint));
}

void RenderElementScion::setStyle(RenderStyle&& style, StyleDifference minimalStyleDifference)
{
    RenderElementScion_setStyle(m_handle, &style, static_cast<uint8_t>(minimalStyleDifference));
}

namespace {

StyleScrollbarStateRaw convertToStyleScrollbarStateRaw(const WebCore::StyleScrollbarState& s)
{
    return {
        static_cast<uint32_t>(s.scrollbarPart),
        static_cast<uint32_t>(s.hoveredPart),
        static_cast<uint32_t>(s.pressedPart),
        s.orientation == WebCore::ScrollbarOrientation::Vertical,
        static_cast<uint8_t>(s.buttonsPlacement),
        s.enabled,
        s.scrollCornerIsVisible
    };
}

PseudoElementRequestRaw convertToPseudoElementRequestRaw(const Style::PseudoElementRequest& s)
{
    return {
        { static_cast<uint32_t>(s.identifier().pseudoId), &s.identifier().nameArgument },
        s.scrollbarState()
            ? OptionalStyleScrollbarStateRaw { convertToStyleScrollbarStateRaw(*s.scrollbarState()), true }
            : OptionalStyleScrollbarStateRaw { {}, false }
    };
}

} // namespace

RenderStyle* RenderElementScion::getUncachedPseudoStyle(const Style::PseudoElementRequest& pseudoElementRequest, const RenderStyle* parentStyle, const RenderStyle* ownStyle) const
{
    const auto r = const_cast<void*>(RenderElementScion_getUncachedPseudoStyle(m_handle, convertToPseudoElementRequestRaw(pseudoElementRequest), parentStyle, ownStyle));
    return static_cast<RenderStyle*>(r);
}

Element* RenderElementScion::element() const
{
    return static_cast<Element*>(RenderElementScion_element(m_handle));
}

RefPtr<Element> RenderElementScion::protectedElement() const
{
    return element();
}

RenderObject* RenderElementScion::firstChild() const
{
    return static_cast<RenderObject*>(RenderElementScion_firstChild(m_handle));
}

RenderObject* RenderElementScion::lastChild() const
{
    return static_cast<RenderObject*>(RenderElementScion_lastChild(m_handle));
}

Layout::ElementBox* RenderElementScion::layoutBox()
{
    return static_cast<Layout::ElementBox*>(const_cast<void*>(RenderElementScion_layoutBox(m_handle)));
}

const Layout::Box* RenderElementScion::layoutBox() const
{
    return static_cast<const Layout::ElementBox*>(RenderElementScion_layoutBox(m_handle));
}

bool RenderElementScion::canContainFixedPositionObjects() const
{
    return RenderElementScion_canContainFixedPositionObjects(m_handle);
}

bool RenderElementScion::canContainAbsolutelyPositionedObjects() const
{
    return RenderElementScion_canContainAbsolutelyPositionedObjects(m_handle);
}

bool RenderElementScion::shouldApplyLayoutContainment() const
{
    return RenderElementScion_shouldApplyLayoutContainment(m_handle);
}

bool RenderElementScion::shouldApplySizeContainment() const
{
    return RenderElementScion_shouldApplySizeContainment(m_handle);
}

bool RenderElementScion::shouldApplyStyleContainment() const
{
    return RenderElementScion_shouldApplyStyleContainment(m_handle);
}

bool RenderElementScion::shouldApplyPaintContainment() const
{
    return RenderElementScion_shouldApplyPaintContainment(m_handle);
}

const RenderStyle* RenderElementScion::spellingErrorPseudoStyle() const
{
    return static_cast<const RenderStyle*>(RenderElementScion_spellingErrorPseudoStyle(m_handle));
}

const RenderStyle* RenderElementScion::grammarErrorPseudoStyle() const
{
    return static_cast<const RenderStyle*>(RenderElementScion_grammarErrorPseudoStyle(m_handle));
}

void RenderElementScion::didAttachChild(RenderObject& child)
{
    RenderElementScion_didAttachChild(m_handle, &child);
}

extern "C" void RenderElementScion_moveLayers(void*, void*);

void RenderElementScion::moveLayers(RenderLayer& newParent)
{
    RenderElementScion_moveLayers(m_handle, &newParent);
}

void RenderElementScion::removeLayers()
{
    RenderElementScion_removeLayers(m_handle);
}

void RenderElementScion::setChildNeedsLayout(MarkingBehavior markParents)
{
    RenderElementScion_setChildNeedsLayout(m_handle, markParents == MarkContainingBlockChain);
}

void RenderElementScion::setOutOfFlowChildNeedsStaticPositionLayout()
{
    RenderElementScion_setOutOfFlowChildNeedsStaticPositionLayout(m_handle);
}

extern "C" void* RenderElementScion_layerParent(const void*);
extern "C" void* RenderElementScion_layerNextSibling(const void*, void*);

RenderLayer* RenderElementScion::layerParent() const
{
    return static_cast<RenderLayer*>(RenderElementScion_layerParent(m_handle));
}

RenderLayer* RenderElementScion::layerNextSibling(RenderLayer& parentLayer) const
{
    return static_cast<RenderLayer*>(RenderElementScion_layerNextSibling(m_handle, &parentLayer));
}

bool RenderElementScion::hasEligibleContainmentForSizeQuery() const
{
    return RenderElementScion_hasEligibleContainmentForSizeQuery(m_handle);
}

bool RenderElementScion::shouldApplyLayoutOrPaintContainment() const
{
    return RenderElementScion_shouldApplyLayoutOrPaintContainment(m_handle);
}

void RenderElementScion::setNeedsSimplifiedNormalFlowLayout()
{
    RenderElementScion_setNeedsSimplifiedNormalFlowLayout(m_handle);
}

namespace {

RepaintRectsRaw convertRepaintRects(const RenderObject::RepaintRects& rects)
{
    return { convertLayoutRect(rects.clippedOverflowRect), { convertLayoutRect(rects.outlineBoundsRect.value_or({})), static_cast<bool>(rects.outlineBoundsRect) } };
}

} // namespace

void RenderElementScion::layoutIfNeeded() { RenderElementScion_layoutIfNeeded(m_handle); }

bool RenderElementScion::repaintAfterLayoutIfNeeded(SingleThreadWeakPtr<const RenderLayerModelObject>&& repaintContainer, RequiresFullRepaint requiresFullRepaint, const RenderObject::RepaintRects& oldRects, const RenderObject::RepaintRects& newRects)
{
    if (repaintContainer && repaintContainer->scion() && is<RenderView>(repaintContainer.get())) {
        return RenderElementScion_repaintAfterLayoutIfNeeded(
            m_handle,
            repaintContainer->scion(),
            true,
            requiresFullRepaint == RequiresFullRepaint::Yes,
            convertRepaintRects(oldRects),
            convertRepaintRects(newRects));
    }
    const auto repaintsContainerRaw = static_cast<const void*>(repaintContainer.get());
    return RenderElementScion_repaintAfterLayoutIfNeeded(
        m_handle,
        const_cast<void*>(repaintsContainerRaw),
        false,
        requiresFullRepaint == RequiresFullRepaint::Yes,
        convertRepaintRects(oldRects),
        convertRepaintRects(newRects));
}

bool RenderElementScion::createsGroup() const
{
    return RenderElementScion_createsGroup(m_handle);
}

bool RenderElementScion::isTransparent() const
{
    return RenderElementScion_isTransparent(m_handle);
}

float RenderElementScion::opacity() const
{
    return RenderElementScion_opacity(m_handle);
}

bool RenderElementScion::visibleToHitTesting(const std::optional<HitTestRequest>& request) const
{
    return RenderElementScion_visibleToHitTesting(m_handle,
        { request
                ? HitTestRequestRaw { request->type().toRaw(), request->userTriggered() }
                : HitTestRequestRaw {},
            static_cast<bool>(request) });
}

bool RenderElementScion::hasBackground() const
{
    return RenderElementScion_hasBackground(m_handle);
}

bool RenderElementScion::hasMask() const
{
    return RenderElementScion_hasMask(m_handle);
}

bool RenderElementScion::hasClip() const
{
    return RenderElementScion_hasClip(m_handle);
}

bool RenderElementScion::hasClipOrNonVisibleOverflow() const
{
    return RenderElementScion_hasClipOrNonVisibleOverflow(m_handle);
}

bool RenderElementScion::hasClipPath() const
{
    return RenderElementScion_hasClipPath(m_handle);
}

bool RenderElementScion::isViewTransitionRoot() const
{
    return RenderElementScion_isViewTransitionRoot(m_handle);
}

bool RenderElementScion::requiresRenderingConsolidationForViewTransition() const
{
    return RenderElementScion_requiresRenderingConsolidationForViewTransition(m_handle);
}

bool RenderElementScion::hasOutline() const
{
    return RenderElementScion_hasOutline(m_handle);
}

bool RenderElementScion::hasSelfPaintingLayer() const
{
    return RenderElementScion_hasSelfPaintingLayer(m_handle);
}

bool RenderElementScion::checkForRepaintDuringLayout() const
{
    return RenderElementScion_checkForRepaintDuringLayout(m_handle);
}

WebCore::MarginRect RenderElementScion::absoluteAnchorRectWithScrollMargin(bool* insideFixed) const
{
    const auto margin = RenderElementScion_absoluteAnchorRectWithScrollMargin(m_handle, insideFixed);
    return { convertLayoutRectRaw(margin.marginRect), convertLayoutRectRaw(margin.anchorRect) };
}

bool RenderElementScion::hasFilter() const
{
    return RenderElementScion_hasFilter(m_handle);
}

bool RenderElementScion::hasBackdropFilter() const
{
    return RenderElementScion_hasBackdropFilter(m_handle);
}

bool RenderElementScion::hasBlendMode() const
{
    return RenderElementScion_hasBlendMode(m_handle);
}

void RenderElementScion::setIsContinuation()
{
    RenderElementScion_setIsContinuation(m_handle);
}

void RenderElementScion::setIsFirstLetter()
{
    RenderElementScion_setIsFirstLetter(m_handle);
}

Element* RenderElementScion::generatingElement() const
{
    return static_cast<Element*>(RenderElementScion_generatingElement(m_handle));
}

bool RenderElementScion::hasCounterNodeMap() const
{
    return RenderElementScion_hasCounterNodeMap(m_handle);
}

void RenderElementScion::setHasCounterNodeMap(bool f)
{
    RenderElementScion_setHasCounterNodeMap(m_handle, f);
}

bool RenderElementScion::hasContinuationChainNode() const
{
    return RenderElementScion_hasContinuationChainNode(m_handle);
}

bool RenderElementScion::isContinuation() const
{
    return RenderElementScion_isContinuation(m_handle);
}

void RenderElementScion::attachRendererInternal(RenderObject* child, RenderObject* beforeChild)
{
    RenderElementScion_attachRendererInternal(m_handle, child, beforeChild);
}

RenderPtr<RenderObject> RenderElementScion::detachRendererInternal(RenderObject& renderer)
{
    return RenderPtr<RenderObject>(static_cast<RenderObject*>(RenderElementScion_detachRendererInternal(m_handle, &renderer)));
}

FloatRect RenderElementScion::transformReferenceBoxRect(const RenderStyle& style) const
{
    return toFloatRect(RenderElementScion_transformReferenceBoxRect(m_handle, &style));
}

SingleThreadWeakPtr<RenderBlockFlow> RenderElementScion::backdropRenderer() const
{
    return { static_cast<RenderBlockFlow*>(RenderElementScion_backdropRenderer(m_handle)) };
}

Overflow RenderElementScion::effectiveOverflowX() const
{
    return static_cast<Overflow>(RenderElementScion_effectiveOverflowX(m_handle));
}

Overflow RenderElementScion::effectiveOverflowY() const
{
    return static_cast<Overflow>(RenderElementScion_effectiveOverflowY(m_handle));
}

bool RenderElementScion::isWritingModeRoot() const
{
    return RenderElementScion_isWritingModeRoot(m_handle);
}

bool RenderElementScion::createsNewFormattingContext() const
{
    return RenderElementScion_createsNewFormattingContext(m_handle);
}

bool RenderElementScion::hasCachedSVGResource() const
{
    return RenderElementScion_hasCachedSVGResource(m_handle);
}

void RenderElementScion::insertedIntoTree()
{
    RenderElementScion_insertedIntoTree(m_handle);
}

void RenderElementScion::willBeRemovedFromTree()
{
    RenderElementScion_willBeRemovedFromTree(m_handle);
}

bool RenderElementScion::renderBlockHasRareData() const
{
    return RenderElementScion_renderBlockHasRareData(m_handle);
}

bool RenderElementScion::didVisitSinceLayout(RenderElement::LayoutIdentifier identifier) const
{
    return RenderElementScion_didVisitSinceLayout(m_handle, identifier);
}

ImageOrientation RenderElementScion::imageOrientation() const
{
    return static_cast<ImageOrientation::Orientation>(RenderElementScion_imageOrientation(m_handle));
}

void RenderElementScion::didRemoveCachedImageClient(CachedImage& cachedImage)
{
    RenderElementScion_didRemoveCachedImageClient(m_handle, &cachedImage);
}

RenderObject* RenderElementScion::firstChildSlow() const
{
    return static_cast<RenderObject*>(RenderElementScion_firstChildSlow(m_handle));
}

void RenderElementScion::setFirstChild(RenderObject* firstChild)
{
    RenderElementScion_setFirstChild(m_handle, firstChild);
}

void RenderElementScion::setLastChild(RenderObject* lastChild)
{
    RenderElementScion_setLastChild(m_handle, lastChild);
}

Text* RenderTextScion::textNode() const
{
    return static_cast<Text*>(RenderTextScion_textNode(m_handle));
}

const RenderStyle& RenderTextScion::style() const
{
    return *static_cast<const RenderStyle*>(RenderTextScion_style(m_handle));
}

const RenderStyle& RenderTextScion::firstLineStyle() const
{
    return *static_cast<const RenderStyle*>(RenderTextScion_firstLineStyle(m_handle));
}

const RenderStyle* RenderTextScion::spellingErrorPseudoStyle() const
{
    return static_cast<const RenderStyle*>(RenderTextScion_spellingErrorPseudoStyle(m_handle));
}

const RenderStyle* RenderTextScion::grammarErrorPseudoStyle() const
{
    return static_cast<const RenderStyle*>(RenderTextScion_grammarErrorPseudoStyle(m_handle));
}

const String& RenderTextScion::text() const
{
    return *static_cast<const String*>(RenderTextScion_text(m_handle));
}

String RenderTextScion::originalText() const
{
    std::unique_ptr<const String> text(static_cast<const String*>(RenderTextScion_originalText(m_handle)));
    return *text;
}

String RenderTextScion::textWithoutConvertingBackslashToYenSymbol() const
{
    return *static_cast<const String*>(RenderTextScion_textWithoutConvertingBackslashToYenSymbol(m_handle));
}

IntRect RenderTextScion::linesBoundingBox() const
{
    const auto r = RenderTextScion_linesBoundingBox(m_handle);
    return { { r.location.x, r.location.y }, { r.size.width, r.size.height } };
}

void RenderTextScion::setTextWithOffset(const String& newText, unsigned offset, bool force)
{
    RenderTextScion_setTextWithOffset(m_handle, &newText, offset, force);
}

void RenderTextScion::setText(const String& newContent, bool force)
{
    RenderTextScion_setText(m_handle, &newContent, force);
}

bool RenderTextScion::hasRenderedText() const
{
    return RenderTextScion_hasRenderedText(m_handle);
}

bool RenderTextScion::needsVisualReordering() const
{
    return RenderTextScion_needsVisualReordering(m_handle);
}

void RenderTextScion::setNeedsVisualReordering()
{
    RenderTextScion_setNeedsVisualReordering(m_handle);
}

bool RenderTextScion::canUseSimpleFontCodePath() const
{
    return RenderTextScion_canUseSimpleFontCodePath(m_handle);
}

void RenderTextScion::styleDidChange(StyleDifference diff, const RenderStyle* oldStyle)
{
    RenderTextScion_styleDidChange(m_handle, static_cast<uint8_t>(diff), oldStyle);
}

bool RenderTextScion::containsOnlyCollapsibleWhitespace() const
{
    return RenderTextScion_containsOnlyCollapsibleWhitespace(m_handle);
}

RenderText::Widths RenderTextScion::trimmedPreferredWidths(float leadWidth, bool& stripFrontSpaces)
{
    const auto raw = RenderTextScion_trimmedPreferredWidths(m_handle, leadWidth, &stripFrontSpaces);
    RenderText::Widths widths;
    widths.min = raw.min;
    widths.max = raw.max;
    widths.beginMin = raw.beginMin;
    widths.endMin = raw.endMin;
    widths.beginMax = raw.beginMax;
    widths.endMax = raw.endMax;
    widths.beginWS = raw.beginWS;
    widths.endWS = raw.endWS;
    widths.endZeroSpace = raw.endZeroSpace;
    widths.hasBreakableChar = raw.hasBreakableChar;
    widths.hasBreak = raw.hasBreak;
    widths.endsWithBreak = raw.endsWithBreak;
    return widths;
}

RenderInline* RenderTextScion::inlineWrapperForDisplayContents()
{
    return static_cast<RenderInline*>(RenderTextScion_inlineWrapperForDisplayContents(m_handle));
}

void RenderTextScion::setInlineWrapperForDisplayContents(RenderInline* wrapper)
{
    RenderTextScion_setInlineWrapperForDisplayContents(m_handle, wrapper);
}

void RenderTextScion::resetMinMaxWidth()
{
    RenderTextScion_resetMinMaxWidth(m_handle);
}

void RenderTextScion::removeAndDestroyLegacyTextBoxes()
{
    RenderTextScion_removeAndDestroyLegacyTextBoxes(m_handle);
}

int RenderTextScion::previousOffset(int current) const
{
    return RenderTextScion_previousOffset(m_handle, current);
}

int RenderTextScion::previousOffsetForBackwardDeletion(int current) const
{
    return RenderTextScion_previousOffsetForBackwardDeletion(m_handle, current);
}

int RenderTextScion::nextOffset(int current) const
{
    return RenderTextScion_nextOffset(m_handle, current);
}

void RenderTextScion::setCanUseSimplifiedTextMeasuring(bool canUseSimplifiedTextMeasuring)
{
    RenderTextScion_setCanUseSimplifiedTextMeasuring(m_handle, canUseSimplifiedTextMeasuring);
}

std::optional<bool> RenderTextScion::canUseSimplifiedTextMeasuring() const
{
    const auto b = RenderTextScion_canUseSimplifiedTextMeasuring(m_handle);
    return b.is_valid ? std::make_optional(b.value) : std::nullopt;
}

void RenderTextScion::setHasPositionDependentContentWidth(bool hasPositionDependentContentWidth)
{
    RenderTextScion_setHasPositionDependentContentWidth(m_handle, hasPositionDependentContentWidth);
}

std::optional<bool> RenderTextScion::hasPositionDependentContentWidth() const
{
    const auto b = RenderTextScion_hasPositionDependentContentWidth(m_handle);
    return b.is_valid ? std::make_optional(b.value) : std::nullopt;
}

void RenderTextScion::setHasStrongDirectionalityContent(bool hasStrongDirectionalityContent)
{
    RenderTextScion_setHasStrongDirectionalityContent(m_handle, hasStrongDirectionalityContent);
}

std::optional<bool> RenderTextScion::hasStrongDirectionalityContent() const
{
    const auto b = RenderTextScion_hasStrongDirectionalityContent(m_handle);
    return b.is_valid ? std::make_optional(b.value) : std::nullopt;
}

void RenderTextScion::setWk(void* wk)
{
    RenderTextScion_setWk(wk, m_handle);
}

RenderLayer* RenderLayerModelObjectScion::layer() const
{
    return static_cast<RenderLayer*>(RenderLayerModelObjectNative_layer(m_handle));
}

CheckedPtr<RenderLayer> RenderLayerModelObjectScion::checkedLayer() const
{
    return layer();
}

bool RenderLayerModelObjectScion::hasSelfPaintingLayer() const
{
    return RenderLayerModelObjectScion_hasSelfPaintingLayer(m_handle);
}

bool RenderLayerModelObjectScion::shouldPlaceVerticalScrollbarOnLeft() const
{
    return RenderLayerModelObjectScion_shouldPlaceVerticalScrollbarOnLeft(m_handle);
}

bool RenderBoxModelObjectScion::hasAcceleratedCompositing() const
{
    return RenderBoxModelObjectScion_hasAcceleratedCompositing(m_handle);
}

LayoutSize RenderBoxModelObjectScion::offsetForInFlowPosition() const
{
    const auto offset = RenderBoxModelObjectScion_offsetForInFlowPosition(m_handle);
    return { LayoutUnit::fromRawValue(offset.width), LayoutUnit::fromRawValue(offset.height) };
}

LayoutUnit RenderBoxModelObjectScion::borderAndPaddingLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderAndPaddingLogicalWidth(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::verticalMarginExtent() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_verticalMarginExtent(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::horizontalMarginExtent() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_horizontalMarginExtent(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderTop() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderTop(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderBottom() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderBottom(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderLeft(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderRight() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderRight(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderAndPaddingBefore() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderAndPaddingBefore(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderAndPaddingLogicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderAndPaddingLogicalHeight(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::horizontalBorderAndPaddingExtent() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_horizontalBorderAndPaddingExtent(m_handle));
}

void RenderBoxModelObjectScion::setFirstLetterRemainingText(RenderTextFragment& remainingText)
{
    RenderBoxModelObjectScion_setFirstLetterRemainingText(m_handle, &remainingText);
}

LayoutUnit RenderBoxModelObjectScion::borderAndPaddingAfter() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderAndPaddingAfter(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderLogicalLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderLogicalLeft(m_handle));
}

IntRect RenderInlineScion::linesBoundingBox() const
{
    const auto r = RenderInlineScion_linesBoundingBox(m_handle);
    return { { r.location.x, r.location.y }, { r.size.width, r.size.height } };
}

LayoutRect RenderInlineScion::linesVisualOverflowBoundingBox() const
{
    return convertLayoutRectRaw(RenderInlineScion_linesVisualOverflowBoundingBox(m_handle));
}

LayoutSize RenderInlineScion::offsetForInFlowPositionedInline(const RenderBox* child) const
{
    const auto offset = RenderInlineScion_offsetForInFlowPositionedInline(m_handle, const_cast<RenderBox*>(child));
    return { LayoutUnit::fromRawValue(offset.width), LayoutUnit::fromRawValue(offset.height) };
}

RenderObject::RepaintRects RenderInlineScion::rectsForRepaintingAfterLayout(const RenderLayerModelObject* repaintContainer, RepaintOutlineBounds repaintOutlineBounds) const
{
    return convertRepaintRectsRaw(
        RenderInlineScion_rectsForRepaintingAfterLayout(
            m_handle, const_cast<RenderLayerModelObject*>(repaintContainer), repaintOutlineBounds == RepaintOutlineBounds::Yes));
}

LayoutUnit RenderInlineScion::offsetLeft() const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_offsetLeft(m_handle));
}

LayoutUnit RenderInlineScion::offsetTop() const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_offsetTop(m_handle));
}

LayoutUnit RenderInlineScion::offsetWidth() const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_offsetWidth(m_handle));
}

LayoutUnit RenderInlineScion::offsetHeight() const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_offsetHeight(m_handle));
}

void RenderInlineScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderInlineScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

void RenderInlineScion::setWk(void* wk)
{
    RenderInlineScion_setWk(wk, m_handle);
}

IntRect RenderLineBreakScion::linesBoundingBox() const
{
    const auto r = RenderLineBreakScion_linesBoundingBox(m_handle);
    return { { r.location.x, r.location.y }, { r.size.width, r.size.height } };
}

bool RenderLineBreakScion::isBR() const
{
    return RenderLineBreakScion_isBR(m_handle);
}

bool RenderLineBreakScion::isWBR() const
{
    return RenderLineBreakScion_isWBR(m_handle);
}

void RenderLineBreakScion::setWk(void* wk)
{
    RenderLineBreakScion_setWk(wk, m_handle);
}

void RenderIFrameScion::setWk(void* wk)
{
    RenderIFrameScion_setWk(wk, m_handle);
}

LayoutSize RenderReplacedScion::intrinsicSize() const
{
    const auto size = RenderReplacedScion_intrinsicSize(m_handle);
    return { LayoutUnit::fromRawValue(size.width), LayoutUnit::fromRawValue(size.height) };
}

LayoutRect RenderReplacedScion::replacedContentRect() const
{
    return convertLayoutRectRaw(RenderReplacedScion_replacedContentRect(m_handle));
}

void RenderReplacedScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderReplacedScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

LayoutRect RenderReplacedScion::selectionRectForRepaint(const RenderLayerModelObject* repaintContainer, bool clipToVisibleContent)
{
    return convertLayoutRectRaw(
        RenderReplacedScion_selectionRectForRepaint(
            m_handle, const_cast<RenderLayerModelObject*>(repaintContainer), clipToVisibleContent));
}

void RenderMultiColumnSpannerPlaceholderScion::setWk(void* wk)
{
    RenderMultiColumnSpannerPlaceholderScion_setWk(wk, m_handle);
}

HTMLCanvasElement& RenderHTMLCanvasScion::canvasElement() const
{
    return *static_cast<HTMLCanvasElement*>(RenderHTMLCanvasScion_canvasElement(m_handle));
}

void RenderHTMLCanvasScion::setWk(void* wk)
{
    RenderHTMLCanvasScion_setWk(wk, m_handle);
}

void LegacyRenderSVGRootScion::setWk(void* wk)
{
    LegacyRenderSVGRootScion_setWk(wk, m_handle);
}

bool LegacyRenderSVGRootScion::isLayoutSizeChanged() const
{
    return LegacyRenderSVGRootScion_isLayoutSizeChanged(m_handle);
}

bool LegacyRenderSVGRootScion::isInLayout() const
{
    return LegacyRenderSVGRootScion_isInLayout(m_handle);
}

AffineTransform LegacyRenderSVGRootScion::localToBorderBoxTransform() const
{
    double t[6];
    LegacyRenderSVGRootScion_localToBorderBoxTransform(m_handle, t);
    return { t[0], t[1], t[2], t[3], t[4], t[5] };
}

AffineTransform LegacyRenderSVGRootScion::localToParentTransform() const
{
    double t[6];
    LegacyRenderSVGRootScion_localToParentTransform(m_handle, t);
    return { t[0], t[1], t[2], t[3], t[4], t[5] };
}

void RenderImageScion::setWk(void* wk)
{
    RenderImageScion_setWk(wk, m_handle);
}

void RenderImageScion::setImageResource(RenderImageResource& imageResource)
{
    RenderImageScion_setImageResource(m_handle, &imageResource);
}

RenderImageResource& RenderImageScion::imageResource() const
{
    return *static_cast<RenderImageResource*>(RenderImageScion_imageResource(m_handle));
}

void RenderImageScion::intrinsicSizeChanged()
{
    RenderImageScion_intrinsicSizeChanged(m_handle);
}

void RenderImageScion::notifyFinished(CachedResource& newImage)
{
    RenderImageScion_notifyFinished(m_handle, &newImage);
}

uint8_t RenderImageScion::setImageSizeForAltText(CachedImage* newImage)
{
    return RenderImageScion_setImageSizeForAltText(m_handle, newImage);
}

void RenderImageScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderImageScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

void RenderImageScion::imageChanged(WrappedImagePtr newImage, const IntRect* rect)
{
    RenderImageScion_imageChanged(m_handle, newImage, rect, rect ? IntRectRaw { { rect->x(), rect->y() }, { rect->width(), rect->height() } } : IntRectRaw {});
}

RenderStyle RenderListItemScion::computeMarkerStyle() const
{
    // The Swift side hands over ownership of the style.
    std::unique_ptr<RenderStyle> style(static_cast<RenderStyle*>(RenderListItemScion_computeMarkerStyle(m_handle)));
    return WTFMove(*style);
}

void RenderListItemScion::setNotInList(bool notInList)
{
    RenderListItemScion_setNotInList(m_handle, notInList);
}

bool RenderListItemScion::notInList() const
{
    return RenderListItemScion_notInList(m_handle);
}

void RenderListItemScion::updateListMarkerNumbers()
{
    RenderListItemScion_updateListMarkerNumbers(m_handle);
}

RenderListMarker* RenderListItemScion::markerRenderer() const
{
    return static_cast<RenderListMarker*>(RenderListItemScion_markerRenderer(m_handle));
}

void RenderListItemScion::setMarkerRenderer(RenderListMarker& marker)
{
    RenderListItemScion_setMarkerRenderer(m_handle, &marker);
}

bool RenderListMarkerScion::isImage() const
{
    return RenderListMarkerScion_isImage(m_handle);
}

bool RenderListMarkerScion::isInside() const
{
    return RenderListMarkerScion_isInside(m_handle);
}

const RenderListItem* RenderListMarkerScion::listItem() const
{
    return static_cast<const RenderListItem*>(RenderListMarkerScion_listItem(m_handle));
}

// The Swift side hands over a heap-allocated view into the marker's own text.
static StringView adoptStringView(const void* raw)
{
    std::unique_ptr<const StringView> view(static_cast<const StringView*>(raw));
    return *view;
}

StringView RenderListMarkerScion::textWithSuffix() const
{
    return adoptStringView(RenderListMarkerScion_textWithSuffix(m_handle));
}

StringView RenderListMarkerScion::textWithoutSuffix() const
{
    return adoptStringView(RenderListMarkerScion_textWithoutSuffix(m_handle));
}

void RenderTableScion::setWk(void* wk)
{
    RenderTableScion_setWk(wk, m_handle);
}

void RenderTableSectionScion::setWk(void* wk)
{
    RenderTableSectionScion_setWk(wk, m_handle);
}

void RenderTableRowScion::setWk(void* wk)
{
    RenderTableRowScion_setWk(wk, m_handle);
}

void RenderTableColScion::setWk(void* wk)
{
    RenderTableColScion_setWk(wk, m_handle);
}

void RenderTableScion::willInsertTableSection(RenderTableSection& child, RenderObject* beforeChild)
{
    RenderTableScion_willInsertTableSection(m_handle, &child, beforeChild);
}

void RenderTableScion::willInsertTableColumn(RenderTableCol& child, RenderObject* beforeChild)
{
    RenderTableScion_willInsertTableColumn(m_handle, &child, beforeChild);
}

void RenderTableSectionScion::willInsertTableRow(RenderTableRow& child, RenderObject* beforeChild)
{
    RenderTableSectionScion_willInsertTableRow(m_handle, &child, beforeChild);
}

void RenderTableRowScion::didInsertTableCell(RenderTableCell& child, RenderObject* beforeChild)
{
    RenderTableRowScion_didInsertTableCell(m_handle, &child, beforeChild);
}

LayoutUnit RenderTableScion::borderBottom() const
{
    return LayoutUnit::fromRawValue(RenderTableScion_borderBottom(m_handle));
}

LayoutUnit RenderTableScion::borderLeft() const
{
    return LayoutUnit::fromRawValue(RenderTableScion_borderLeft(m_handle));
}

LayoutUnit RenderTableScion::borderRight() const
{
    return LayoutUnit::fromRawValue(RenderTableScion_borderRight(m_handle));
}

LayoutUnit RenderTableScion::borderTop() const
{
    return LayoutUnit::fromRawValue(RenderTableScion_borderTop(m_handle));
}

LayoutUnit RenderTableCellScion::intrinsicPaddingBefore() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_intrinsicPaddingBefore(m_handle));
}

LayoutUnit RenderTableCellScion::intrinsicPaddingAfter() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_intrinsicPaddingAfter(m_handle));
}

unsigned RenderTableCellScion::colSpan() const
{
    return RenderTableCellScion_colSpan(m_handle);
}

unsigned RenderTableCellScion::rowSpan() const
{
    return RenderTableCellScion_rowSpan(m_handle);
}

unsigned RenderTableCellScion::col() const
{
    return RenderTableCellScion_col(m_handle);
}

unsigned RenderTableCellScion::rowIndex() const
{
    return RenderTableCellScion_rowIndex(m_handle);
}

LayoutUnit RenderTableCellScion::paddingTop() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_paddingTop(m_handle));
}

LayoutUnit RenderTableCellScion::paddingBottom() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_paddingBottom(m_handle));
}

LayoutUnit RenderTableCellScion::paddingLeft() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_paddingLeft(m_handle));
}

LayoutUnit RenderTableCellScion::paddingRight() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_paddingRight(m_handle));
}

LayoutUnit RenderTableCellScion::paddingBefore() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_paddingBefore(m_handle));
}

LayoutUnit RenderTableCellScion::paddingAfter() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_paddingAfter(m_handle));
}

LayoutUnit RenderTableCellScion::borderLeft() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderLeft(m_handle));
}

LayoutUnit RenderTableCellScion::borderRight() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderRight(m_handle));
}

LayoutUnit RenderTableCellScion::borderTop() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderTop(m_handle));
}

LayoutUnit RenderTableCellScion::borderBottom() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderBottom(m_handle));
}

LayoutUnit RenderTableCellScion::borderStart() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderStart(m_handle));
}

LayoutUnit RenderTableCellScion::borderEnd() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderEnd(m_handle));
}

LayoutUnit RenderTableCellScion::borderBefore() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderBefore(m_handle));
}

LayoutUnit RenderTableCellScion::borderAfter() const
{
    return LayoutUnit::fromRawValue(RenderTableCellScion_borderAfter(m_handle));
}

RenderBlockFlow* RenderMultiColumnFlowScion::multiColumnBlockFlow() const
{
    return static_cast<RenderBlockFlow*>(RenderMultiColumnFlowScion_multiColumnBlockFlow(m_handle));
}

RenderMultiColumnSet* RenderMultiColumnFlowScion::firstMultiColumnSet() const
{
    return static_cast<RenderMultiColumnSet*>(RenderMultiColumnFlowScion_firstMultiColumnSet(m_handle));
}

RenderMultiColumnSet* RenderMultiColumnFlowScion::lastMultiColumnSet() const
{
    return static_cast<RenderMultiColumnSet*>(RenderMultiColumnFlowScion_lastMultiColumnSet(m_handle));
}

unsigned RenderMultiColumnFlowScion::columnCount() const
{
    return RenderMultiColumnFlowScion_columnCount(m_handle);
}

LayoutUnit RenderMultiColumnFlowScion::columnWidth() const
{
    return LayoutUnit::fromRawValue(RenderMultiColumnFlowScion_columnWidth(m_handle));
}

LayoutUnit RenderMultiColumnFlowScion::columnHeightAvailable() const
{
    return LayoutUnit::fromRawValue(RenderMultiColumnFlowScion_columnHeightAvailable(m_handle));
}

bool RenderMultiColumnFlowScion::inBalancingPass() const
{
    return RenderMultiColumnFlowScion_inBalancingPass(m_handle);
}

bool RenderMultiColumnFlowScion::shouldRelayoutForPagination() const
{
    return RenderMultiColumnFlowScion_shouldRelayoutForPagination(m_handle);
}

bool RenderMultiColumnFlowScion::progressionIsInline() const
{
    return RenderMultiColumnFlowScion_progressionIsInline(m_handle);
}

bool RenderMultiColumnFlowScion::progressionIsReversed() const
{
    return RenderMultiColumnFlowScion_progressionIsReversed(m_handle);
}

void RenderFragmentedFlowScion::invalidateFragments(MarkingBehavior markingParents)
{
    RenderFragmentedFlowScion_invalidateFragments(m_handle, static_cast<uint8_t>(markingParents));
}

bool RenderFragmentedFlowScion::hasFragments() const
{
    return RenderFragmentedFlowScion_hasFragments(m_handle);
}

bool RenderFragmentedFlowScion::hasValidFragmentInfo() const
{
    return RenderFragmentedFlowScion_hasValidFragmentInfo(m_handle);
}

bool RenderFragmentedFlowScion::fragmentsHaveUniformLogicalHeight() const
{
    return RenderFragmentedFlowScion_fragmentsHaveUniformLogicalHeight(m_handle);
}

bool RenderFragmentedFlowScion::pageLogicalSizeChanged() const
{
    return RenderFragmentedFlowScion_pageLogicalSizeChanged(m_handle);
}

void RenderFragmentedFlowScion::removeFlowChildInfo(RenderElement& child)
{
    RenderFragmentedFlowScion_removeFlowChildInfo(m_handle, const_cast<void*>(static_cast<const void*>(&child)));
}

void RenderFragmentedFlowScion::repaintRectangleInFragments(const LayoutRect& repaintRect) const
{
    RenderFragmentedFlowScion_repaintRectangleInFragments(m_handle, convertLayoutRect(repaintRect));
}

RenderMultiColumnSet* RenderMultiColumnSetScion::nextSiblingMultiColumnSet() const
{
    return static_cast<RenderMultiColumnSet*>(RenderMultiColumnSetScion_nextSiblingMultiColumnSet(m_handle));
}

RenderMultiColumnSet* RenderMultiColumnSetScion::previousSiblingMultiColumnSet() const
{
    return static_cast<RenderMultiColumnSet*>(RenderMultiColumnSetScion_previousSiblingMultiColumnSet(m_handle));
}

bool RenderMultiColumnSetScion::containsRendererInFragmentedFlow(const RenderObject& renderer) const
{
    return RenderMultiColumnSetScion_containsRendererInFragmentedFlow(m_handle, const_cast<void*>(static_cast<const void*>(&renderer)));
}

RenderBox* RenderBoxScion::previousSiblingBox() const
{
    return static_cast<RenderBox*>(RenderBoxScion_previousSiblingBox(m_handle));
}

RenderBox* RenderBoxScion::previousInFlowSiblingBox() const
{
    return static_cast<RenderBox*>(RenderBoxScion_previousInFlowSiblingBox(m_handle));
}

void RenderBlockFlowScion::setMultiColumnFlow(RenderMultiColumnFlow& fragmentedFlow)
{
    RenderBlockFlowScion_setMultiColumnFlow(m_handle, const_cast<void*>(static_cast<const void*>(&fragmentedFlow)));
}

void RenderBlockFlowScion::clearMultiColumnFlow()
{
    RenderBlockFlowScion_clearMultiColumnFlow(m_handle);
}

void RenderLayerModelObjectScion::destroyLayer()
{
    RenderLayerModelObjectScion_destroyLayer(m_handle);
}

bool RenderBoxScion::shrinkToAvoidFloats() const
{
    return RenderBoxScion_shrinkToAvoidFloats(m_handle);
}

bool RenderBoxScion::canBeProgramaticallyScrolled() const
{
    return RenderBoxScion_canBeProgramaticallyScrolled(m_handle);
}

bool RenderBoxScion::hasTrimmedMargin(std::optional<MarginTrimType> marginTrimType) const
{
    return RenderBoxScion_hasTrimmedMargin(m_handle, marginTrimType.has_value(), marginTrimType ? static_cast<uint8_t>(*marginTrimType) : 0);
}

bool RenderElementScion::isFirstLetter() const
{
    return RenderElementScion_isFirstLetter(m_handle);
}

LayoutUnit RenderBoxModelObjectScion::paddingTop() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingTop(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::paddingBottom() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingBottom(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::paddingLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingLeft(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::paddingRight() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingRight(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::paddingBefore() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingBefore(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::paddingAfter() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingAfter(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::paddingStart() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingStart(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::paddingEnd() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_paddingEnd(m_handle));
}

extern "C" int32_t RenderBoxModelObjectScion_marginLogicalHeight(const void*);
extern "C" int32_t RenderBoxModelObjectScion_marginLogicalWidth(const void*);

LayoutUnit RenderBoxModelObjectScion::marginLogicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_marginLogicalHeight(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::marginLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_marginLogicalWidth(m_handle));
}

extern "C" int32_t RenderBoxModelObjectScion_borderAndPaddingLogicalLeft(const void*);
extern "C" int32_t RenderBoxModelObjectScion_borderAndPaddingLogicalRight(const void*);

LayoutUnit RenderBoxModelObjectScion::borderAndPaddingLogicalLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderAndPaddingLogicalLeft(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderAndPaddingLogicalRight() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderAndPaddingLogicalRight(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderBefore() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderBefore(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderAfter() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderAfter(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderStart() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderStart(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::borderEnd() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_borderEnd(m_handle));
}

RenderTextFragment* RenderBoxModelObjectScion::firstLetterRemainingText() const
{
    return static_cast<RenderTextFragment*>(RenderBoxModelObjectScion_firstLetterRemainingText(m_handle));
}

RenderBoxModelObject* RenderBoxModelObjectScion::continuation() const
{
    return static_cast<RenderBoxModelObject*>(RenderBoxModelObjectScion_continuationForHandle(m_handle));
}

void RenderFragmentedFlowScion::logicalWidthChangedInFragmentsForBlock(const RenderBlock& block, bool& relayoutChildren) const
{
    RenderFragmentedFlowScion_logicalWidthChangedInFragmentsForBlock(m_handle, const_cast<void*>(static_cast<const void*>(&block)), &relayoutChildren);
}

void RenderBoxScion::removeFloatingOrPositionedChildFromBlockLists()
{
    RenderBoxScion_removeFloatingOrPositionedChildFromBlockLists(m_handle);
}

LayoutUnit RenderFragmentedFlowScion::offsetFromLogicalTopOfFirstFragment(const RenderBlock* currentBlock) const
{
    return LayoutUnit::fromRawValue(RenderFragmentedFlowScion_offsetFromLogicalTopOfFirstFragment(m_handle, const_cast<void*>(static_cast<const void*>(currentBlock))));
}

bool RenderObjectScion::isRenderFragmentContainer() const
{
    return RenderObjectScion_isRenderFragmentContainer(m_handle);
}

bool RenderObjectScion::isRenderMultiColumnSet() const
{
    return RenderObjectScion_isRenderMultiColumnSet(m_handle);
}

LayoutUnit RenderFragmentedFlowScion::pageLogicalHeightForOffset(LayoutUnit offset) const
{
    return LayoutUnit::fromRawValue(RenderFragmentedFlowScion_pageLogicalHeightForOffset(m_handle, offset.rawValue()));
}

LayoutUnit RenderFragmentedFlowScion::pageRemainingLogicalHeightForOffset(LayoutUnit offset, bool includePageBoundary) const
{
    return LayoutUnit::fromRawValue(RenderFragmentedFlowScion_pageRemainingLogicalHeightForOffset(m_handle, offset.rawValue(), includePageBoundary));
}

LayoutUnit RenderFragmentedFlowScion::contentLogicalWidthOfFirstFragment() const
{
    return LayoutUnit::fromRawValue(RenderFragmentedFlowScion_contentLogicalWidthOfFirstFragment(m_handle));
}

LayoutUnit RenderFragmentedFlowScion::contentLogicalHeightOfFirstFragment() const
{
    return LayoutUnit::fromRawValue(RenderFragmentedFlowScion_contentLogicalHeightOfFirstFragment(m_handle));
}

void RenderMultiColumnFlowScion::setPageBreak(const RenderBlock* block, LayoutUnit offset, LayoutUnit spaceShortage)
{
    RenderMultiColumnFlowScion_setPageBreak(m_handle, const_cast<void*>(static_cast<const void*>(block)), offset.rawValue(), spaceShortage.rawValue());
}

void RenderMultiColumnFlowScion::updateMinimumPageHeight(const RenderBlock* block, LayoutUnit offset, LayoutUnit minHeight)
{
    RenderMultiColumnFlowScion_updateMinimumPageHeight(m_handle, const_cast<void*>(static_cast<const void*>(block)), offset.rawValue(), minHeight.rawValue());
}

void RenderMultiColumnFlowScion::updateSpaceShortageForSizeContainment(const RenderBlock* block, LayoutUnit offset, LayoutUnit shortage)
{
    RenderMultiColumnFlowScion_updateSpaceShortageForSizeContainment(m_handle, const_cast<void*>(static_cast<const void*>(block)), offset.rawValue(), shortage.rawValue());
}

void RenderMultiColumnFlowScion::fragmentedFlowDescendantBoxLaidOut(RenderBox* descendant)
{
    RenderMultiColumnFlowScion_fragmentedFlowDescendantBoxLaidOut(m_handle, const_cast<void*>(static_cast<const void*>(descendant)));
}

RenderFragmentContainer* RenderMultiColumnFlowScion::fragmentAtBlockOffset(const RenderBox* box, LayoutUnit offset, bool extendLastFragment) const
{
    return static_cast<RenderFragmentContainer*>(RenderMultiColumnFlowScion_fragmentAtBlockOffset(m_handle, const_cast<void*>(static_cast<const void*>(box)), offset.rawValue(), extendLastFragment));
}

bool RenderMultiColumnFlowScion::isPageLogicalHeightKnown() const
{
    return RenderMultiColumnFlowScion_isPageLogicalHeightKnown(m_handle);
}

bool RenderMultiColumnFlowScion::shouldCheckColumnBreaks() const
{
    return RenderMultiColumnFlowScion_shouldCheckColumnBreaks(m_handle);
}

void RenderMultiColumnFlowScion::setFragmentRangeForBox(const RenderBox& box, RenderFragmentContainer* startFragment, RenderFragmentContainer* endFragment)
{
    RenderMultiColumnFlowScion_setFragmentRangeForBox(m_handle, const_cast<void*>(static_cast<const void*>(&box)), const_cast<void*>(static_cast<const void*>(startFragment)), const_cast<void*>(static_cast<const void*>(endFragment)));
}

bool RenderFragmentContainerScion::isFirstFragment() const
{
    return RenderFragmentContainerScion_isFirstFragment(m_handle);
}

bool RenderFragmentContainerScion::isLastFragment() const
{
    return RenderFragmentContainerScion_isLastFragment(m_handle);
}

LayoutRect RenderFragmentContainerScion::fragmentedFlowPortionRect() const
{
    return convertLayoutRect(RenderFragmentContainerScion_fragmentedFlowPortionRect(m_handle));
}

RenderFragmentedFlow* RenderFragmentContainerScion::fragmentedFlow() const
{
    return static_cast<RenderFragmentedFlow*>(RenderFragmentContainerScion_fragmentedFlow(m_handle));
}

bool RenderFragmentContainerScion::isValid() const
{
    return RenderFragmentContainerScion_isValid(m_handle);
}

LayoutUnit RenderFragmentContainerScion::logicalTopOfFragmentedFlowContentRect(const LayoutRect& rect) const
{
    return LayoutUnit::fromRawValue(RenderFragmentContainerScion_logicalTopOfFragmentedFlowContentRect(m_handle, convertLayoutRect(rect)));
}

LayoutUnit RenderFragmentContainerScion::logicalBottomOfFragmentedFlowContentRect(const LayoutRect& rect) const
{
    return LayoutUnit::fromRawValue(RenderFragmentContainerScion_logicalBottomOfFragmentedFlowContentRect(m_handle, convertLayoutRect(rect)));
}

LayoutUnit RenderFragmentContainerScion::pageLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderFragmentContainerScion_pageLogicalWidth(m_handle));
}

LayoutUnit RenderFragmentContainerScion::pageLogicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderFragmentContainerScion_pageLogicalHeight(m_handle));
}

LayoutUnit RenderFragmentContainerScion::logicalHeightOfAllFragmentedFlowContent() const
{
    return LayoutUnit::fromRawValue(RenderFragmentContainerScion_logicalHeightOfAllFragmentedFlowContent(m_handle));
}

LayoutUnit RenderMultiColumnSetScion::pageLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderMultiColumnSetScion_pageLogicalWidth(m_handle));
}

LayoutUnit RenderMultiColumnSetScion::pageLogicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderMultiColumnSetScion_pageLogicalHeight(m_handle));
}

LayoutUnit RenderMultiColumnSetScion::logicalHeightOfAllFragmentedFlowContent() const
{
    return LayoutUnit::fromRawValue(RenderMultiColumnSetScion_logicalHeightOfAllFragmentedFlowContent(m_handle));
}

LayoutUnit RenderMultiColumnSetScion::pageLogicalTopForOffset(LayoutUnit offset) const
{
    return LayoutUnit::fromRawValue(RenderMultiColumnSetScion_pageLogicalTopForOffset(m_handle, offset.rawValue()));
}

void RenderFragmentedFlowScion::clearFragmentsOverflow(const RenderBox& box)
{
    RenderFragmentedFlowScion_clearFragmentsOverflow(m_handle, const_cast<void*>(static_cast<const void*>(&box)));
}

void RenderFragmentedFlowScion::addFragmentsVisualEffectOverflow(const RenderBox& box)
{
    RenderFragmentedFlowScion_addFragmentsVisualEffectOverflow(m_handle, const_cast<void*>(static_cast<const void*>(&box)));
}

void RenderFragmentedFlowScion::addFragmentsVisualOverflowFromTheme(const RenderBlock& block)
{
    RenderFragmentedFlowScion_addFragmentsVisualOverflowFromTheme(m_handle, const_cast<void*>(static_cast<const void*>(&block)));
}

LayoutUnit RenderBlockScion::offsetFromLogicalTopOfFirstPage() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_offsetFromLogicalTopOfFirstPage(m_handle));
}

void LegacyRenderSVGRootScion::layout()
{
    LegacyRenderSVGRootScion_layout(m_handle);
}

void RenderFragmentedFlowScion::collectLayerFragments(void* layerFragments, const LayoutRect& layerBoundingBox, const LayoutRect& dirtyRect) const
{
    RenderFragmentedFlowScion_collectLayerFragments(m_handle, layerFragments, convertLayoutRect(layerBoundingBox), convertLayoutRect(dirtyRect));
}

LayoutRect RenderFragmentedFlowScion::fragmentsBoundingBox(const LayoutRect& layerBoundingBox)
{
    return convertLayoutRect(RenderFragmentedFlowScion_fragmentsBoundingBox(m_handle, convertLayoutRect(layerBoundingBox)));
}

void RenderTableCaptionScion::insertedIntoTree()
{
    RenderTableCaptionScion_insertedIntoTree(m_handle);
}

void RenderTableCaptionScion::willBeRemovedFromTree()
{
    RenderTableCaptionScion_willBeRemovedFromTree(m_handle);
}

extern "C" void* RenderTableCellScion_row(const void*);

RenderTableRow* RenderTableCellScion::row() const
{
    return static_cast<RenderTableRow*>(RenderTableCellScion_row(m_handle));
}

extern "C" void* RenderTableCellScion_nextCell(const void*);

RenderTableCell* RenderTableCellScion::nextCell() const
{
    return static_cast<RenderTableCell*>(RenderTableCellScion_nextCell(m_handle));
}

extern "C" void* RenderTableCellScion_previousCell(const void*);

RenderTableCell* RenderTableCellScion::previousCell() const
{
    return static_cast<RenderTableCell*>(RenderTableCellScion_previousCell(m_handle));
}

void RenderTableCellScion::willBeRemovedFromTree()
{
    RenderTableCellScion_willBeRemovedFromTree(m_handle);
}

bool RenderTableColScion::isTableColumnGroupWithColumnChildren() const
{
    return RenderTableColScion_isTableColumnGroupWithColumnChildren(m_handle);
}

bool RenderTableColScion::isTableColumn() const
{
    return RenderTableColScion_isTableColumn(m_handle);
}

bool RenderTableColScion::isTableColumnGroup() const
{
    return RenderTableColScion_isTableColumnGroup(m_handle);
}

bool RenderTableColScion::isChildAllowed(const RenderObject& child, const RenderStyle& style) const
{
    return RenderTableColScion_isChildAllowed(m_handle, const_cast<void*>(static_cast<const void*>(&child)), &style);
}

bool RenderTableColScion::canHaveChildren() const
{
    return RenderTableColScion_canHaveChildren(m_handle);
}

void RenderTableColScion::insertedIntoTree()
{
    RenderTableColScion_insertedIntoTree(m_handle);
}

void RenderTableColScion::willBeRemovedFromTree()
{
    RenderTableColScion_willBeRemovedFromTree(m_handle);
}

extern "C" void* RenderTableRowScion_firstCell(const void*);

RenderTableCell* RenderTableRowScion::firstCell() const
{
    return static_cast<RenderTableCell*>(RenderTableRowScion_firstCell(m_handle));
}

extern "C" void* RenderTableRowScion_lastCell(const void*);

RenderTableCell* RenderTableRowScion::lastCell() const
{
    return static_cast<RenderTableCell*>(RenderTableRowScion_lastCell(m_handle));
}

extern "C" void* RenderTableRowScion_nextRow(const void*);

RenderTableRow* RenderTableRowScion::nextRow() const
{
    return static_cast<RenderTableRow*>(RenderTableRowScion_nextRow(m_handle));
}

extern "C" void* RenderTableRowScion_previousRow(const void*);

RenderTableRow* RenderTableRowScion::previousRow() const
{
    return static_cast<RenderTableRow*>(RenderTableRowScion_previousRow(m_handle));
}

void RenderTableRowScion::willBeRemovedFromTree()
{
    RenderTableRowScion_willBeRemovedFromTree(m_handle);
}

extern "C" void* RenderTableSectionScion_firstRow(const void*);

RenderTableRow* RenderTableSectionScion::firstRow() const
{
    return static_cast<RenderTableRow*>(RenderTableSectionScion_firstRow(m_handle));
}

extern "C" void* RenderTableSectionScion_lastRow(const void*);

RenderTableRow* RenderTableSectionScion::lastRow() const
{
    return static_cast<RenderTableRow*>(RenderTableSectionScion_lastRow(m_handle));
}

void RenderTableSectionScion::willBeRemovedFromTree()
{
    RenderTableSectionScion_willBeRemovedFromTree(m_handle);
}

void RenderListMarkerScion::setWk(void* wk)
{
    RenderListMarkerScion_setWk(wk, m_handle);
}

void RenderFlexibleBoxScion::clearCachedFlexItemIntrinsicContentLogicalHeight(const RenderBox& flexItem)
{
    RenderFlexibleBoxScion_clearCachedFlexItemIntrinsicContentLogicalHeight(m_handle, &flexItem);
}

void RenderFlexibleBoxScion::clearCachedMainSizeForFlexItem(const RenderBox& flexItem)
{
    RenderFlexibleBoxScion_clearCachedMainSizeForFlexItem(m_handle, &flexItem);
}

void RenderFlexibleBoxScion::setWk(void* wk)
{
    RenderFlexibleBoxScion_setWk(wk, m_handle);
}

void RenderDeprecatedFlexibleBoxScion::setWk(void* wk)
{
    RenderDeprecatedFlexibleBoxScion_setWk(wk, m_handle);
}

bool RenderDeprecatedFlexibleBoxScion::isStretchingChildren() const
{
    return RenderDeprecatedFlexibleBoxScion_isStretchingChildren(m_handle);
}

void RenderGridScion::setWk(void* wk)
{
    RenderGridScion_setWk(wk, m_handle);
}

extern "C" void RenderGridScion_dirtyGrid(void*, bool);

void RenderGridScion::dirtyGrid(bool subgridChanged)
{
    RenderGridScion_dirtyGrid(m_handle, subgridChanged);
}

bool RenderCombineTextScion::isCombined() const
{
    return RenderCombineTextScion_isCombined(m_handle);
}

RenderBoxModelObject* RenderTextFragmentScion::firstLetter() const
{
    return static_cast<RenderBoxModelObject*>(RenderTextFragmentScion_firstLetter(m_handle));
}

void RenderTextFragmentScion::setFirstLetter(RenderBoxModelObject& firstLetter)
{
    RenderTextFragmentScion_setFirstLetter(m_handle, &firstLetter);
}

bool RenderTextFragmentScion::canBeSelectionLeaf() const
{
    return RenderTextFragmentScion_canBeSelectionLeaf(m_handle);
}

RenderBlock* RenderMenuListScion::innerRenderer() const
{
    return static_cast<RenderBlock*>(RenderMenuListScion_innerRenderer(m_handle));
}

void RenderMenuListScion::setInnerRenderer(RenderBlock& innerRenderer)
{
    RenderMenuListScion_setInnerRenderer(m_handle, &innerRenderer);
}

void RenderMenuListScion::setOptionsChanged(bool changed)
{
    RenderMenuListScion_setOptionsChanged(m_handle, changed);
}

void RenderMenuListScion::updateFromElement()
{
    RenderMenuListScion_updateFromElement(m_handle);
}

void RenderMenuListScion::didAttachChild(RenderObject& child)
{
    RenderMenuListScion_didAttachChild(m_handle, &child);
}

void RenderButtonScion::updateFromElement()
{
    RenderButtonScion_updateFromElement(m_handle);
}

void RenderFileUploadControlScion::updateFromElement()
{
    RenderFileUploadControlScion_updateFromElement(m_handle);
}

String RenderFileUploadControlScion::fileTextValue() const
{
    // The Swift side hands over a heap-allocated copy.
    std::unique_ptr<const String> value(static_cast<const String*>(RenderFileUploadControlScion_fileTextValue(m_handle)));
    return *value;
}

RenderBlock* RenderButtonScion::innerRenderer() const
{
    return static_cast<RenderBlock*>(RenderButtonScion_innerRenderer(m_handle));
}

void RenderButtonScion::setInnerRenderer(RenderBlock& innerRenderer)
{
    RenderButtonScion_setInnerRenderer(m_handle, &innerRenderer);
}

void RenderTextFragmentScion::setAltText(const String& altText)
{
    RenderTextFragmentScion_setAltText(m_handle, &altText);
}

Widget* RenderWidgetScion::widget() const
{
    return static_cast<Widget*>(RenderWidgetScion_widget(m_handle));
}

void RenderWidgetScion::setWidget(Widget* widget)
{
    RenderWidgetScion_setWidget(m_handle, widget);
}

uint8_t RenderWidgetScion::updateWidgetPosition()
{
    return RenderWidgetScion_updateWidgetPosition(m_handle);
}

bool RenderBoxScion::requiresLayerWithScrollableArea() const
{
    return RenderBoxScion_requiresLayerWithScrollableArea(m_handle);
}

bool RenderBoxScion::backgroundIsKnownToBeOpaqueInRect(const LayoutRect& localRect) const
{
    return RenderBoxScion_backgroundIsKnownToBeOpaqueInRect(m_handle, convertLayoutRect(localRect));
}

LayoutUnit RenderBoxScion::x() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_x(m_handle));
}

LayoutUnit RenderBoxScion::y() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_y(m_handle));
}

LayoutUnit RenderBoxScion::width() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_width(m_handle));
}

LayoutUnit RenderBoxScion::height() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_height(m_handle));
}

void RenderBoxScion::setXLayoutUnit(LayoutUnit x)
{
    RenderBoxScion_setXLayoutUnit(m_handle, x.rawValue());
}

void RenderBoxScion::setYLayoutUnit(LayoutUnit y)
{
    RenderBoxScion_setYLayoutUnit(m_handle, y.rawValue());
}

LayoutUnit RenderBoxScion::logicalTop() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_logicalTop(m_handle));
}

extern "C" void RenderBoxScion_setLogicalTop(void*, int32_t);
extern "C" void RenderBoxScion_setLogicalHeight(void*, int32_t);
extern "C" void RenderBoxScion_setLogicalLocation(void*, LayoutPointRaw);
extern "C" int32_t RenderBoxScion_logicalLeft(const void*);

void RenderBoxScion::setLogicalTop(LayoutUnit top)
{
    RenderBoxScion_setLogicalTop(m_handle, top.rawValue());
}

void RenderBoxScion::setLogicalHeight(LayoutUnit height)
{
    RenderBoxScion_setLogicalHeight(m_handle, height.rawValue());
}

void RenderBoxScion::setLogicalLocation(LayoutPoint location)
{
    RenderBoxScion_setLogicalLocation(m_handle, convertLayoutPoint(location));
}

LayoutUnit RenderBoxScion::logicalLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_logicalLeft(m_handle));
}

extern "C" int32_t RenderBoxScion_logicalWidth(const void*);

LayoutUnit RenderBoxScion::logicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_logicalWidth(m_handle));
}

extern "C" void RenderBoxScion_setOverridingLogicalHeight(void*, int32_t);
extern "C" void RenderBoxScion_setOverridingLogicalWidth(void*, int32_t);

void RenderBoxScion::setOverridingLogicalHeight(LayoutUnit height)
{
    RenderBoxScion_setOverridingLogicalHeight(m_handle, height.rawValue());
}

void RenderBoxScion::setOverridingLogicalWidth(LayoutUnit width)
{
    RenderBoxScion_setOverridingLogicalWidth(m_handle, width.rawValue());
}

LayoutUnit RenderBoxScion::logicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_logicalHeight(m_handle));
}

LayoutPoint RenderBoxScion::location() const
{
    const auto point = RenderBoxScion_location(m_handle);
    return { LayoutUnit::fromRawValue(point.x), LayoutUnit::fromRawValue(point.y) };
}

LayoutPoint RenderBoxScion::contentBoxLocation() const
{
    const auto point = RenderBoxScion_contentBoxLocation(m_handle);
    return { LayoutUnit::fromRawValue(point.x), LayoutUnit::fromRawValue(point.y) };
}

FloatQuad RenderBoxScion::absoluteContentQuad() const
{
    return convertFloatQuad(RenderBoxScion_absoluteContentQuad(m_handle));
}

LayoutSize RenderBoxScion::locationOffset() const
{
    const auto size = RenderBoxScion_locationOffset(m_handle);
    return { LayoutUnit::fromRawValue(size.width), LayoutUnit::fromRawValue(size.height) };
}

LayoutSize RenderBoxScion::logicalSize() const
{
    const auto size = RenderBoxScion_logicalSize(m_handle);
    return { LayoutUnit::fromRawValue(size.width), LayoutUnit::fromRawValue(size.height) };
}

LayoutSize RenderBoxScion::contentLogicalSize() const
{
    const auto size = RenderBoxScion_contentLogicalSize(m_handle);
    return { LayoutUnit::fromRawValue(size.width), LayoutUnit::fromRawValue(size.height) };
}

LayoutUnit RenderBoxScion::contentLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_contentLogicalWidth(m_handle));
}

LayoutSize RenderBoxScion::size() const
{
    const auto sizeRaw = RenderBoxScion_size(m_handle);
    return { LayoutUnit::fromRawValue(sizeRaw.width), LayoutUnit::fromRawValue(sizeRaw.height) };
}

LayoutRect RenderBoxScion::frameRect() const
{
    return convertLayoutRectRaw(RenderBoxScion_frameRect(m_handle));
}

extern "C" LayoutRectRaw RenderBoxScion_borderBoundingBox(const void*);

LayoutRect RenderBoxScion::borderBoundingBox() const
{
    return convertLayoutRectRaw(RenderBoxScion_borderBoundingBox(m_handle));
}

extern "C" int32_t RenderBoxScion_scrollLeft(const void*);

int RenderBoxScion::scrollLeft() const
{
    return RenderBoxScion_scrollLeft(m_handle);
}

extern "C" int32_t RenderBoxScion_scrollTop(const void*);

int RenderBoxScion::scrollTop() const
{
    return RenderBoxScion_scrollTop(m_handle);
}

LayoutRect RenderBoxScion::borderBoxRect() const
{
    return convertLayoutRectRaw(RenderBoxScion_borderBoxRect(m_handle));
}

LayoutRect RenderBoxScion::computedCSSContentBoxRect() const
{
    return convertLayoutRectRaw(RenderBoxScion_computedCSSContentBoxRect(m_handle));
}

RenderBox* RenderBoxScion::firstChildBox() const
{
    return static_cast<RenderBox*>(RenderBoxScion_firstChildBox(m_handle));
}

RenderBox* RenderBoxScion::nextSiblingBox() const
{
    return static_cast<RenderBox*>(RenderBoxScion_nextSiblingBox(m_handle));
}

RenderBox* RenderBoxScion::nextInFlowSiblingBox() const
{
    return static_cast<RenderBox*>(RenderBoxScion_nextInFlowSiblingBox(m_handle));
}

LayoutRect RenderBoxScion::layoutOverflowRect() const
{
    return convertLayoutRectRaw(RenderBoxScion_layoutOverflowRect(m_handle));
}

LayoutRect RenderBoxScion::visualOverflowRect() const
{
    return convertLayoutRectRaw(RenderBoxScion_visualOverflowRect(m_handle));
}

void RenderBoxScion::applyTransform(TransformationMatrix& t, const RenderStyle& style, const FloatRect& boundingBox, OptionSet<RenderStyle::TransformOperationOption> options) const
{
    RenderBoxScion_applyTransform(m_handle, &t, &style, toFloatRectRaw(boundingBox), options.toRaw());
}

LayoutRect RenderBoxScion::paddingBoxRect() const
{
    return convertLayoutRectRaw(RenderBoxScion_paddingBoxRect(m_handle));
}

LayoutRect RenderBoxScion::paddingBoxRectIncludingScrollbar() const
{
    return convertLayoutRectRaw(RenderBoxScion_paddingBoxRectIncludingScrollbar(m_handle));
}

LayoutRect RenderBoxScion::contentBoxRect() const
{
    return convertLayoutRectRaw(RenderBoxScion_contentBoxRect(m_handle));
}

LayoutUnit RenderBoxScion::offsetWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_offsetWidth(m_handle));
}

LayoutUnit RenderBoxScion::offsetHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_offsetHeight(m_handle));
}

LayoutUnit RenderBoxScion::clientWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_clientWidth(m_handle));
}

LayoutUnit RenderBoxScion::clientHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_clientHeight(m_handle));
}

LayoutUnit RenderBoxScion::clientLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_clientLogicalWidth(m_handle));
}

LayoutUnit RenderBoxScion::clientLogicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_clientLogicalHeight(m_handle));
}

void RenderBoxScion::setMarginLeft(LayoutUnit margin)
{
    RenderBoxScion_setMarginLeft(m_handle, margin.rawValue());
}

void RenderBoxScion::setMarginRight(LayoutUnit margin)
{
    RenderBoxScion_setMarginRight(m_handle, margin.rawValue());
}

LayoutUnit RenderBoxScion::marginBefore(const RenderStyle* overrideStyle) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginBefore(m_handle, overrideStyle));
}

extern "C" bool RenderBoxScion_isGridItem(const void*);
extern "C" bool RenderBoxScion_isFlexItem(const void*);

bool RenderBoxScion::isGridItem() const
{
    return RenderBoxScion_isGridItem(m_handle);
}

bool RenderBoxScion::isFlexItem() const
{
    return RenderBoxScion_isFlexItem(m_handle);
}

extern "C" int32_t RenderBoxScion_marginEnd(const void*, const void*);
extern "C" int32_t RenderBoxScion_marginLogicalLeft(const void*, const void*);
extern "C" void RenderBoxScion_setMarginStart(void*, int32_t, const void*);
extern "C" void RenderBoxScion_setMarginEnd(void*, int32_t, const void*);

LayoutUnit RenderBoxScion::marginEnd(const RenderStyle* overrideStyle) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginEnd(m_handle, overrideStyle));
}

LayoutUnit RenderBoxScion::marginLogicalLeft(const RenderStyle* overrideStyle) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginLogicalLeft(m_handle, overrideStyle));
}

void RenderBoxScion::setMarginStart(LayoutUnit value, const RenderStyle* overrideStyle)
{
    RenderBoxScion_setMarginStart(m_handle, value.rawValue(), overrideStyle);
}

void RenderBoxScion::setMarginEnd(LayoutUnit value, const RenderStyle* overrideStyle)
{
    RenderBoxScion_setMarginEnd(m_handle, value.rawValue(), overrideStyle);
}

LayoutUnit RenderBoxScion::marginStart(const RenderStyle* overrideStyle) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginStart(m_handle, overrideStyle));
}

void RenderBoxScion::setMarginBefore(LayoutUnit value, const RenderStyle* overrideStyle)
{
    RenderBoxScion_setMarginBefore(m_handle, value.rawValue(), overrideStyle);
}

void RenderBoxScion::setMarginAfter(LayoutUnit value, const RenderStyle* overrideStyle)
{
    RenderBoxScion_setMarginAfter(m_handle, value.rawValue(), overrideStyle);
}

bool RenderBoxScion::hitTestClipPath(const HitTestLocation& hitTestLocation, const LayoutPoint& accumulatedOffset) const
{
    return RenderBoxScion_hitTestClipPath(m_handle, convertHitTestLocation(hitTestLocation), convertLayoutPoint(accumulatedOffset));
}

LayoutUnit RenderBoxScion::minPreferredLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_minPreferredLogicalWidth(m_handle));
}

LayoutUnit RenderBoxScion::maxPreferredLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_maxPreferredLogicalWidth(m_handle));
}

void RenderBoxScion::computeAndSetBlockDirectionMargins(const RenderBlock& containingBlock)
{
    RenderBoxScion_computeAndSetBlockDirectionMargins(m_handle, const_cast<void*>(static_cast<const void*>(&containingBlock)));
}

LayoutRect RenderBoxScion::borderBoxRectInFragment(const RenderFragmentContainer* fragment, WebCore::RenderBox::RenderBoxFragmentInfoFlags flags) const
{
    return convertLayoutRectRaw(RenderBoxScion_borderBoxRectInFragment(m_handle, const_cast<RenderFragmentContainer*>(fragment), flags == WebCore::RenderBox::RenderBoxFragmentInfoFlags::CacheRenderBoxFragmentInfo));
}

RenderObject::RepaintRects RenderBoxScion::localRectsForRepaint(RepaintOutlineBounds repaintOutlineBounds) const
{
    return convertRepaintRectsRaw(RenderBoxScion_localRectsForRepaint(m_handle, repaintOutlineBounds == RepaintOutlineBounds::Yes));
}

namespace {

VisibleRectContextRaw convertVisibleRectContext(WebCore::RenderObject::VisibleRectContext context)
{
    return { context.hasPositionFixedDescendant, context.dirtyRectIsFlipped, context.descendantNeedsEnclosingIntRect, static_cast<uint8_t>(context.options.toRaw()) };
}

} // namespace

RenderObject* RenderObjectScion::previousInFlowSibling() const
{
    return static_cast<RenderObject*>(RenderObjectScion_previousInFlowSibling(m_handle));
}

RenderObject* RenderObjectScion::nextInFlowSibling() const
{
    return static_cast<RenderObject*>(RenderObjectScion_nextInFlowSibling(m_handle));
}

LayoutRect RenderObjectScion::clippedOverflowRect(const RenderLayerModelObject* repaintContainer, RenderObject::VisibleRectContext context) const
{
    return convertLayoutRectRaw(
        RenderObjectScion_clippedOverflowRect(
            m_handle, const_cast<RenderLayerModelObject*>(repaintContainer), convertVisibleRectContext(context)));
}

WebCore::RenderObject::RepaintRects RenderObjectScion::computeRects(const WebCore::RenderObject::RepaintRects& rects, const RenderLayerModelObject* repaintContainer, WebCore::RenderObject::VisibleRectContext context) const
{
    return convertRepaintRectsRaw(RenderObjectScion_computeRects(m_handle, convertRepaintRects(rects), repaintContainer ? repaintContainer->scion() : nullptr, convertVisibleRectContext(context)));
}

LayoutRect RenderObjectScion::computeRectForRepaint(const LayoutRect& rect, const RenderLayerModelObject* repaintContainer) const
{
    return convertLayoutRectRaw(RenderObjectScion_computeRectForRepaint(m_handle, convertLayoutRect(rect), repaintContainer ? repaintContainer->scion() : nullptr));
}

std::optional<WebCore::RenderObject::RepaintRects> RenderObjectScion::computeVisibleRectsInContainer(const WebCore::RenderObject::RepaintRects& rects, const RenderLayerModelObject* container, WebCore::RenderObject::VisibleRectContext context) const
{
    if (container && !container->scion()) {
        ASSERT_NOT_REACHED();
    }
    const auto raw = RenderObjectScion_computeVisibleRectsInContainer(m_handle, convertRepaintRects(rects), container ? container->scion() : nullptr, convertVisibleRectContext(context));
    if (!raw.is_valid) {
        return {};
    }
    return convertRepaintRectsRaw(raw.rects);
}

std::optional<WebCore::RenderObject::RepaintRects> RenderBoxScion::computeVisibleRectsInContainer(const WebCore::RenderObject::RepaintRects& rects, const RenderLayerModelObject* container, WebCore::RenderObject::VisibleRectContext context) const
{
    if (container && !container->scion()) {
        ASSERT_NOT_REACHED();
    }
    const auto rectsRaw = convertRepaintRects(rects);
    const auto contextRaw = convertVisibleRectContext(context);
    const auto raw = RenderBoxScion_computeVisibleRectsInContainer(m_handle, rectsRaw, container ? container->scion() : nullptr, contextRaw);
    if (!raw.is_valid) {
        return {};
    }
    return convertRepaintRectsRaw(raw.rects);
}

extern "C" bool RenderBoxScion_applyCachedClipAndScrollPosition(const void*, RepaintRectsRaw*, void*, VisibleRectContextRaw);

bool RenderBoxScion::applyCachedClipAndScrollPosition(RenderObject::RepaintRects& rects, const RenderLayerModelObject* container, RenderObject::VisibleRectContext context) const
{
    auto rectsRaw = convertRepaintRects(rects);
    const bool intersects = RenderBoxScion_applyCachedClipAndScrollPosition(m_handle, &rectsRaw, const_cast<RenderLayerModelObject*>(container), convertVisibleRectContext(context));
    rects = convertRepaintRectsRaw(rectsRaw);
    return intersects;
}

extern "C" WEBCORE_EXPORT OptionalRepaintRectsRaw RenderObject_computeVisibleRectsInContainer(const void* objectRaw, RepaintRectsRaw rectsRaw, const void* containerRaw, VisibleRectContextRaw contextRaw)
{
    RenderObject::VisibleRectContext context { contextRaw.hasPositionFixedDescendant, contextRaw.dirtyRectIsFlipped, OptionSet<RenderObject::VisibleRectContextOption>::fromRaw(contextRaw.options) };
    context.descendantNeedsEnclosingIntRect = contextRaw.descendantNeedsEnclosingIntRect;
    const auto result = static_cast<const RenderObject*>(objectRaw)->computeVisibleRectsInContainer(convertRepaintRectsRaw(rectsRaw), static_cast<const RenderLayerModelObject*>(containerRaw), context);
    if (!result)
        return { {}, false };
    return { convertRepaintRects(*result), true };
}

extern "C" WEBCORE_EXPORT LayoutRectRaw RenderObject_absoluteClippedOverflowRectForRepaint(const void* p)
{
    return convertLayoutRect(static_cast<const RenderObject*>(p)->absoluteClippedOverflowRectForRepaint());
}

extern "C" WEBCORE_EXPORT LayoutRectRaw RenderObject_clippedOverflowRect(const void* objectRaw, const void* repaintContainerRaw, VisibleRectContextRaw contextRaw)
{
    RenderObject::VisibleRectContext context { contextRaw.hasPositionFixedDescendant, contextRaw.dirtyRectIsFlipped, OptionSet<RenderObject::VisibleRectContextOption>::fromRaw(contextRaw.options) };
    context.descendantNeedsEnclosingIntRect = contextRaw.descendantNeedsEnclosingIntRect;
    return convertLayoutRect(static_cast<const RenderObject*>(objectRaw)->clippedOverflowRect(static_cast<const RenderLayerModelObject*>(repaintContainerRaw), context));
}

extern "C" bool RenderBoxScion_sizesLogicalWidthToFitContent(const void*, uint8_t);

bool RenderBoxScion::sizesLogicalWidthToFitContent(uint8_t widthType) const
{
    return RenderBoxScion_sizesLogicalWidthToFitContent(m_handle, widthType);
}

extern "C" int32_t RenderBoxScion_constrainLogicalHeightByMinMax(const void*, int32_t, OptionalLayoutUnitRaw);

static OptionalLayoutUnitRaw convertOptionalLayoutUnit(std::optional<LayoutUnit> value)
{
    return { value ? value->rawValue() : 0, !!value };
}

LayoutUnit RenderBoxScion::constrainLogicalHeightByMinMax(LayoutUnit logicalHeight, std::optional<LayoutUnit> intrinsicContentHeight) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_constrainLogicalHeightByMinMax(m_handle, logicalHeight.rawValue(), convertOptionalLayoutUnit(intrinsicContentHeight)));
}

extern "C" bool RenderBoxScion_hasRelativeLogicalWidth(const void*);

bool RenderBoxScion::hasRelativeLogicalWidth() const
{
    return RenderBoxScion_hasRelativeLogicalWidth(m_handle);
}

extern "C" WEBCORE_EXPORT bool RenderBox_hasRelativeLogicalWidth(const void* box)
{
    return static_cast<const RenderBox*>(box)->hasRelativeLogicalWidth();
}

extern "C" void RenderBoxScion_setScrollLeft(void*, int, const void*);

void RenderBoxScion::setScrollLeft(int newLeft, const void* options)
{
    RenderBoxScion_setScrollLeft(m_handle, newLeft, options);
}

extern "C" void RenderBoxScion_setScrollTop(void*, int, const void*);

void RenderBoxScion::setScrollTop(int newTop, const void* options)
{
    RenderBoxScion_setScrollTop(m_handle, newTop, options);
}

extern "C" bool RenderBoxScion_hasHorizontalOverflow(const void*);

extern "C" void RenderBoxScion_setScrollPosition(void*, int32_t, int32_t, const void*);
extern "C" bool RenderBoxScion_isScrollableOrRubberbandableBox(const void*);

void RenderBoxScion::setScrollPosition(const ScrollPosition& position, const void* options)
{
    RenderBoxScion_setScrollPosition(m_handle, position.x(), position.y(), options);
}

bool RenderBoxScion::isScrollableOrRubberbandableBox() const
{
    return RenderBoxScion_isScrollableOrRubberbandableBox(m_handle);
}

bool RenderBoxScion::hasHorizontalOverflow() const
{
    return RenderBoxScion_hasHorizontalOverflow(m_handle);
}

extern "C" bool RenderBoxScion_hasVerticalOverflow(const void*);

bool RenderBoxScion::hasVerticalOverflow() const
{
    return RenderBoxScion_hasVerticalOverflow(m_handle);
}

// values[0]: the entry exists, values[1]: the entry holds a value, values[2]: the raw value.
extern "C" void RenderBoxScion_overridingContainingBlockContentLogicalWidth(const void*, int32_t*);
extern "C" void RenderBoxScion_overridingContainingBlockContentLogicalHeight(const void*, int32_t*);
extern "C" void RenderBoxScion_setOverridingContainingBlockContentLogicalWidth(void*, OptionalLayoutUnitRaw);
extern "C" void RenderBoxScion_setOverridingContainingBlockContentLogicalHeight(void*, OptionalLayoutUnitRaw);
extern "C" void RenderBoxScion_clearOverridingContainingBlockContentSize(void*);
extern "C" void RenderBoxScion_clearOverridingContainingBlockContentLogicalHeight(void*);

namespace {

std::optional<std::optional<LayoutUnit>> convertContainingBlockOverride(const int32_t values[3])
{
    if (!values[0])
        return {};
    if (!values[1])
        return std::optional<LayoutUnit> {};
    return std::optional<LayoutUnit> { LayoutUnit::fromRawValue(values[2]) };
}

} // namespace

std::optional<std::optional<LayoutUnit>> RenderBoxScion::overridingContainingBlockContentLogicalWidth() const
{
    int32_t values[3] = {};
    RenderBoxScion_overridingContainingBlockContentLogicalWidth(m_handle, values);
    return convertContainingBlockOverride(values);
}

std::optional<std::optional<LayoutUnit>> RenderBoxScion::overridingContainingBlockContentLogicalHeight() const
{
    int32_t values[3] = {};
    RenderBoxScion_overridingContainingBlockContentLogicalHeight(m_handle, values);
    return convertContainingBlockOverride(values);
}

void RenderBoxScion::setOverridingContainingBlockContentLogicalWidth(std::optional<LayoutUnit> logicalWidth)
{
    RenderBoxScion_setOverridingContainingBlockContentLogicalWidth(m_handle, convertOptionalLayoutUnit(logicalWidth));
}

void RenderBoxScion::setOverridingContainingBlockContentLogicalHeight(std::optional<LayoutUnit> logicalHeight)
{
    RenderBoxScion_setOverridingContainingBlockContentLogicalHeight(m_handle, convertOptionalLayoutUnit(logicalHeight));
}

void RenderBoxScion::clearOverridingContainingBlockContentSize()
{
    RenderBoxScion_clearOverridingContainingBlockContentSize(m_handle);
}

void RenderBoxScion::clearOverridingContainingBlockContentLogicalHeight()
{
    RenderBoxScion_clearOverridingContainingBlockContentLogicalHeight(m_handle);
}

bool RenderBoxScion::stretchesToViewport() const
{
    return RenderBoxScion_stretchesToViewport(m_handle);
}

LayoutUnit RenderBoxScion::availableLogicalWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_availableLogicalWidth(m_handle));
}

bool RenderBoxScion::canBeScrolledAndHasScrollableArea() const
{
    return RenderBoxScion_canBeScrolledAndHasScrollableArea(m_handle);
}

bool RenderBoxScion::canAutoscroll() const
{
    return RenderBoxScion_canAutoscroll(m_handle);
}

int RenderBoxScion::verticalScrollbarWidth() const
{
    return RenderBoxScion_verticalScrollbarWidth(m_handle);
}

int RenderBoxScion::horizontalScrollbarHeight() const
{
    return RenderBoxScion_horizontalScrollbarHeight(m_handle);
}

bool RenderBoxScion::hasAutoScrollbar(ScrollbarOrientation orientation) const
{
    return RenderBoxScion_hasAutoScrollbar(m_handle, static_cast<uint8_t>(orientation));
}

bool RenderBoxScion::hasAlwaysPresentScrollbar(ScrollbarOrientation orientation) const
{
    return RenderBoxScion_hasAlwaysPresentScrollbar(m_handle, static_cast<uint8_t>(orientation));
}

bool RenderBoxScion::scrollsOverflow() const
{
    return RenderBoxScion_scrollsOverflow(m_handle);
}

bool RenderBoxScion::scrollsOverflowX() const
{
    return RenderBoxScion_scrollsOverflowX(m_handle);
}

bool RenderBoxScion::scrollsOverflowY() const
{
    return RenderBoxScion_scrollsOverflowY(m_handle);
}

LayoutBoxExtent RenderBoxScion::scrollPaddingForViewportRect(const LayoutRect& viewportRect)
{
    const auto padding = RenderBoxScion_scrollPaddingForViewportRect(m_handle, convertLayoutRect(viewportRect));
    return {
        LayoutUnit::fromRawValue(padding.top),
        LayoutUnit::fromRawValue(padding.right),
        LayoutUnit::fromRawValue(padding.bottom),
        LayoutUnit::fromRawValue(padding.left)
    };
}

bool RenderBoxScion::isUnsplittableForPagination() const
{
    return RenderBoxScion_isUnsplittableForPagination(m_handle);
}

LayoutRect RenderBoxScion::overflowClipRect(const LayoutPoint& location, RenderFragmentContainer* fragment, WebCore::OverlayScrollbarSizeRelevancy relevancy, PaintPhase phase) const
{
    return convertLayoutRectRaw(RenderBoxScion_overflowClipRect(m_handle, convertLayoutPoint(location), fragment, relevancy == WebCore::OverlayScrollbarSizeRelevancy::IncludeOverlayScrollbarSize, static_cast<uint16_t>(phase)));
}

LayoutRect RenderBoxScion::overflowClipRectForChildLayers(const LayoutPoint& location, RenderFragmentContainer* fragment, OverlayScrollbarSizeRelevancy relevancy) const
{
    return convertLayoutRectRaw(RenderBoxScion_overflowClipRectForChildLayers(m_handle, convertLayoutPoint(location), fragment, relevancy == WebCore::OverlayScrollbarSizeRelevancy::IncludeOverlayScrollbarSize));
}

bool RenderBoxScion::avoidsFloats() const
{
    return RenderBoxScion_avoidsFloats(m_handle);
}

void RenderBoxScion::clearOverridingContentSize()
{
    RenderBoxScion_clearOverridingContentSize(m_handle);
}

void RenderBoxScion::clearOverridingLogicalHeight()
{
    RenderBoxScion_clearOverridingLogicalHeight(m_handle);
}

void RenderBoxScion::clearOverridingLogicalWidth()
{
    RenderBoxScion_clearOverridingLogicalWidth(m_handle);
}

LayoutSize RenderBoxScion::contentSize() const
{
    const auto sizeRaw = RenderBoxScion_contentSize(m_handle);
    return { LayoutUnit::fromRawValue(sizeRaw.width), LayoutUnit::fromRawValue(sizeRaw.height) };
}

void RenderBoxScion::setLogicalLeft(LayoutUnit left)
{
    RenderBoxScion_setLogicalLeft(m_handle, left.rawValue());
}

LayoutUnit RenderBoxScion::marginAfter(const RenderStyle* overrideStyle) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginAfter(m_handle, overrideStyle));
}

LayoutUnit RenderBoxScion::computeLogicalWidthInFragmentUsing(WebCore::RenderBox::SizeType widthType, const Length& logicalWidth, LayoutUnit availableLogicalWidth, const RenderBlock& containingBlock, RenderFragmentContainer* fragment) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_computeLogicalWidthInFragmentUsing(m_handle, static_cast<uint8_t>(widthType), &logicalWidth, availableLogicalWidth.rawValue(), const_cast<RenderBlock*>(&containingBlock), fragment));
}

static OptionalLayoutUnitRaw toOptionalLayoutUnitRaw(std::optional<LayoutUnit> value)
{
    return { value ? value->rawValue() : 0, value.has_value() };
}

static std::optional<LayoutUnit> fromOptionalLayoutUnitRaw(OptionalLayoutUnitRaw raw)
{
    if (!raw.is_valid)
        return std::nullopt;
    return LayoutUnit::fromRawValue(raw.value);
}

bool RenderBoxScion::isScrollContainerX() const
{
    return RenderBoxScion_isScrollContainerX(m_handle);
}

bool RenderBoxScion::isScrollContainerY() const
{
    return RenderBoxScion_isScrollContainerY(m_handle);
}

LayoutUnit RenderBoxScion::contentLogicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_contentLogicalHeight(m_handle));
}

LayoutUnit RenderBoxScion::paddingBoxWidth() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_paddingBoxWidth(m_handle));
}

LayoutUnit RenderBoxScion::paddingBoxHeight() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_paddingBoxHeight(m_handle));
}

int RenderBoxScion::scrollbarLogicalHeight() const
{
    return RenderBoxScion_scrollbarLogicalHeight(m_handle);
}

void RenderBoxScion::setMarginTop(LayoutUnit margin)
{
    RenderBoxScion_setMarginTop(m_handle, margin.rawValue());
}

void RenderBoxScion::setMarginBottom(LayoutUnit margin)
{
    RenderBoxScion_setMarginBottom(m_handle, margin.rawValue());
}

std::optional<LayoutUnit> RenderBoxScion::firstLineBaseline() const
{
    return fromOptionalLayoutUnitRaw(RenderBoxScion_firstLineBaseline(m_handle));
}

std::optional<LayoutUnit> RenderBoxScion::lastLineBaseline() const
{
    return fromOptionalLayoutUnitRaw(RenderBoxScion_lastLineBaseline(m_handle));
}

void RenderBoxScion::markForPaginationRelayoutIfNeeded()
{
    RenderBoxScion_markForPaginationRelayoutIfNeeded(m_handle);
}

LayoutSize RenderBoxScion::intrinsicSize() const
{
    const auto size = RenderBoxScion_intrinsicSize(m_handle);
    return { LayoutUnit::fromRawValue(size.width), LayoutUnit::fromRawValue(size.height) };
}

void RenderBoxScion::setOverridingLogicalHeightLength(const Length& length)
{
    RenderBoxScion_setOverridingLogicalHeightLength(m_handle, &length);
}

void RenderBoxScion::clearOverridingLogicalHeightLength()
{
    RenderBoxScion_clearOverridingLogicalHeightLength(m_handle);
}

FloatRect RenderBoxScion::referenceBoxRect(CSSBoxType boxType) const
{
    const auto rect = RenderBoxScion_referenceBoxRect(m_handle, static_cast<uint8_t>(boxType));
    return { rect.x, rect.y, rect.width, rect.height };
}

void RenderBoxScion::clearTrimmedMarginsMarkings()
{
    RenderBoxScion_clearTrimmedMarginsMarkings(m_handle);
}

LayoutUnit RenderBoxScion::containingBlockLogicalWidthForContentInFragment(RenderFragmentContainer* fragment) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_containingBlockLogicalWidthForContentInFragment(m_handle, fragment));
}

std::optional<LayoutUnit> RenderBoxScion::computePercentageLogicalHeight(const Length& height, bool updateDescendants) const
{
    return fromOptionalLayoutUnitRaw(RenderBoxScion_computePercentageLogicalHeight(m_handle, &height, updateDescendants));
}

std::optional<LayoutUnit> RenderBoxScion::computeContentLogicalHeight(WebCore::RenderBox::SizeType heightType, const Length& height, std::optional<LayoutUnit> intrinsicContentHeight) const
{
    return fromOptionalLayoutUnitRaw(RenderBoxScion_computeContentLogicalHeight(m_handle, static_cast<uint8_t>(heightType), &height, toOptionalLayoutUnitRaw(intrinsicContentHeight)));
}

LayoutUnit RenderBoxScion::constrainLogicalWidthInFragmentByMinMax(LayoutUnit logicalWidth, LayoutUnit availableWidth, const RenderBlock& containingBlock, RenderFragmentContainer* fragment, bool allowIntrinsic) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_constrainLogicalWidthInFragmentByMinMax(m_handle, logicalWidth.rawValue(), availableWidth.rawValue(), const_cast<RenderBlock*>(&containingBlock), fragment, allowIntrinsic));
}

void RenderBoxScion::computeInlineDirectionMargins(const RenderBlock& containingBlock, LayoutUnit containerWidth, std::optional<LayoutUnit> availableSpaceAdjustedWithFloats, LayoutUnit childWidth, LayoutUnit& marginStart, LayoutUnit& marginEnd) const
{
    int32_t start = marginStart.rawValue();
    int32_t end = marginEnd.rawValue();
    RenderBoxScion_computeInlineDirectionMargins(m_handle, const_cast<RenderBlock*>(&containingBlock), containerWidth.rawValue(), toOptionalLayoutUnitRaw(availableSpaceAdjustedWithFloats), childWidth.rawValue(), &start, &end);
    marginStart = LayoutUnit::fromRawValue(start);
    marginEnd = LayoutUnit::fromRawValue(end);
}

void RenderBoxScion::computeBlockDirectionMargins(const RenderBlock& containingBlock, LayoutUnit& marginBefore, LayoutUnit& marginAfter) const
{
    int32_t before = marginBefore.rawValue();
    int32_t after = marginAfter.rawValue();
    RenderBoxScion_computeBlockDirectionMargins(m_handle, const_cast<RenderBlock*>(&containingBlock), &before, &after);
    marginBefore = LayoutUnit::fromRawValue(before);
    marginAfter = LayoutUnit::fromRawValue(after);
}

void RenderBoxScion::repaintDuringLayoutIfMoved(const LayoutRect& oldRect)
{
    RenderBoxScion_repaintDuringLayoutIfMoved(m_handle, { oldRect.x().rawValue(), oldRect.y().rawValue(), oldRect.width().rawValue(), oldRect.height().rawValue() });
}

void RenderBoxScion::repaintOverhangingFloats(bool paintAllDescendants)
{
    RenderBoxScion_repaintOverhangingFloats(m_handle, paintAllDescendants);
}

LayoutSize RenderBoxScion::cachedSizeForOverflowClip() const
{
    const auto size = RenderBoxScion_cachedSizeForOverflowClip(m_handle);
    return { LayoutUnit::fromRawValue(size.width), LayoutUnit::fromRawValue(size.height) };
}

void RenderBlockFlowScion::layoutBlock(bool relayoutChildren, LayoutUnit pageLogicalHeight)
{
    RenderBlockFlowScion_layoutBlock(m_handle, relayoutChildren, pageLogicalHeight.rawValue());
}

void RenderBlockScion::markPositionedObjectsForLayout()
{
    RenderBlockScion_markPositionedObjectsForLayout(m_handle);
}

void RenderBlockScion::scrollbarsChanged(bool horizontalScrollbarChanged, bool verticalScrollbarChanged)
{
    RenderBlockScion_scrollbarsChanged(m_handle, horizontalScrollbarChanged, verticalScrollbarChanged);
}

std::optional<LayoutUnit> RenderBoxScion::overridingLogicalWidth() const
{
    const auto width = RenderBoxScion_overridingLogicalWidth(m_handle);
    if (!width.is_valid) {
        return std::nullopt;
    }
    return LayoutUnit::fromRawValue(width.value);
}

void RenderBoxScion::setLocation(const LayoutPoint& location)
{
    RenderBoxScion_setLocation(m_handle, location.x().rawValue(), location.y().rawValue());
}

LayoutUnit RenderBoxScion::marginTop() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginTop(m_handle));
}

LayoutUnit RenderBoxScion::marginBottom() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginBottom(m_handle));
}

LayoutUnit RenderBoxScion::marginLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginLeft(m_handle));
}

LayoutUnit RenderBoxScion::marginRight() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_marginRight(m_handle));
}

void RenderBoxScion::updateLogicalHeight()
{
    RenderBoxScion_updateLogicalHeight(m_handle);
}

void RenderBoxScion::setOverridingLogicalWidthLength(const Length& length)
{
    RenderBoxScion_setOverridingLogicalWidthLength(m_handle, &length);
}

void RenderBoxScion::clearOverridingLogicalWidthLength()
{
    RenderBoxScion_clearOverridingLogicalWidthLength(m_handle);
}

std::optional<LayoutUnit> RenderBoxScion::overridingLogicalHeight() const
{
    const auto height = RenderBoxScion_overridingLogicalHeight(m_handle);
    if (!height.is_valid) {
        return std::nullopt;
    }
    return LayoutUnit::fromRawValue(height.value);
}

LayoutUnit RenderBoxScion::offsetLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_offsetLeft(m_handle));
}

LayoutUnit RenderBoxScion::offsetTop() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_offsetTop(m_handle));
}

LayoutPoint RenderBoxScion::flipForWritingModeForChild(const RenderBox& child, const LayoutPoint& point) const
{
    return convertLayoutPoint(RenderBoxScion_flipForWritingModeForChild(m_handle, const_cast<RenderBox*>(&child), convertLayoutPoint(point)));
}

void RenderBoxScion::flipForWritingMode(LayoutRect& rect) const
{
    rect = convertLayoutRectRaw(RenderBoxScion_flipForWritingMode(m_handle, convertLayoutRect(rect)));
}

LayoutPoint RenderBoxScion::flipForWritingMode(const LayoutPoint& position) const
{
    return convertLayoutPoint(RenderBoxScion_flipForWritingModePoint(m_handle, convertLayoutPoint(position)));
}

LayoutPoint RenderBoxScion::topLeftLocation() const
{
    const auto point = RenderBoxScion_topLeftLocation(m_handle);
    return { LayoutUnit::fromRawValue(point.x), LayoutUnit::fromRawValue(point.y) };
}

LayoutSize RenderBoxScion::topLeftLocationOffset() const
{
    const auto topLeft = RenderBoxScion_topLeftLocationOffset(m_handle);
    return { LayoutUnit::fromRawValue(topLeft.width), LayoutUnit::fromRawValue(topLeft.height) };
}

LayoutRect RenderBoxScion::visualOverflowRectForPropagation(const RenderStyle* parentStyle) const
{
    const auto rect = RenderBoxScion_visualOverflowRectForPropagation(m_handle, parentStyle);
    return convertLayoutRect(rect);
}

LayoutRect RenderBoxScion::layoutOverflowRectForPropagation(const RenderStyle* parentStyle) const
{
    const auto rect = RenderBoxScion_layoutOverflowRectForPropagation(m_handle, parentStyle);
    return convertLayoutRect(rect);
}

bool RenderBoxScion::hasRenderOverflow() const
{
    return RenderBoxScion_hasRenderOverflow(m_handle);
}

bool RenderBoxScion::hasVisualOverflow() const
{
    return RenderBoxScion_hasVisualOverflow(m_handle);
}

bool RenderBoxScion::needsPreferredWidthsRecalculation() const
{
    return RenderBoxScion_needsPreferredWidthsRecalculation(m_handle);
}

ScrollPosition RenderBoxScion::scrollPosition() const
{
    const auto position = RenderBoxScion_scrollPosition(m_handle);
    return { position.x, position.y };
}

bool RenderBoxScion::hasRelativeLogicalHeight() const
{
    return RenderBoxScion_hasRelativeLogicalHeight(m_handle);
}

void RenderBoxScion::styleWillChange(StyleDifference diff, const RenderStyle& newStyle)
{
    RenderBoxScion_styleWillChange(m_handle, static_cast<uint8_t>(diff), &newStyle);
}

void RenderBoxScion::willBeDestroyed()
{
    RenderBoxScion_willBeDestroyed(m_handle);
}

bool RenderBoxScion::shouldTrimChildMargin(MarginTrimType marginTrimType, const RenderBox& child) const
{
    return RenderBoxScion_shouldTrimChildMargin(m_handle, static_cast<uint8_t>(marginTrimType), const_cast<void*>(static_cast<const void*>(&child)));
}

void RenderObjectScion::mapLocalToContainer(const RenderLayerModelObject* ancestorContainer, TransformState& transformState, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    RenderObjectScion_mapLocalToContainer(m_handle, const_cast<RenderLayerModelObject*>(ancestorContainer), &transformState, mode.toRaw(), wasFixed);
}

void RenderBoxScion::mapLocalToContainer(const RenderLayerModelObject* ancestorContainer, TransformState& transformState, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    RenderBoxScion_mapLocalToContainer(m_handle, const_cast<RenderLayerModelObject*>(ancestorContainer), &transformState, mode.toRaw(), wasFixed);
}

void RenderBoxScion::mapAbsoluteToLocalPoint(OptionSet<MapCoordinatesMode> mode, TransformState& transformState) const
{
    RenderBoxScion_mapAbsoluteToLocalPoint(m_handle, mode.toRaw(), &transformState);
}

const RenderObject* RenderBoxScion::pushMappingToContainer(const RenderLayerModelObject* ancestorToStopAt, RenderGeometryMap& geometryMap) const
{
    return static_cast<const RenderObject*>(RenderBoxScion_pushMappingToContainer(m_handle, ancestorToStopAt ? ancestorToStopAt->scion() : nullptr, &geometryMap));
}

const RenderObject* RenderInlineScion::pushMappingToContainer(const RenderLayerModelObject* ancestorToStopAt, RenderGeometryMap& geometryMap) const
{
    return static_cast<const RenderObject*>(RenderInlineScion_pushMappingToContainer(m_handle, ancestorToStopAt ? ancestorToStopAt->scion() : nullptr, &geometryMap));
}

void RenderBlockScion::insertPositionedObject(RenderBox& positioned)
{
    assert(!positioned.scion());
    RenderBlockScion_insertPositionedObject(m_handle, &positioned);
}

void RenderBlockScion::removePositionedObjects(const RenderBlock* newContainingBlockCandidate, WebCore::ContainingBlockState containingBlockState)
{
    RenderBlockScion_removePositionedObjects(m_handle, const_cast<RenderBlock*>(newContainingBlockCandidate), containingBlockState == WebCore::SameContainingBlock);
}

void RenderBlockScion::addPercentHeightDescendant(RenderBox& descendant)
{
    assert(!descendant.scion());
    RenderBlockScion_addPercentHeightDescendant(m_handle, &descendant);
}

void RenderBlockScion::setHasMarginBeforeQuirk(bool b)
{
    RenderBlockScion_setHasMarginBeforeQuirk(m_handle, b);
}

void RenderBlockScion::setHasMarginAfterQuirk(bool b)
{
    RenderBlockScion_setHasMarginAfterQuirk(m_handle, b);
}

bool RenderBlockScion::hasMarginBeforeQuirk() const
{
    return RenderBlockScion_hasMarginBeforeQuirk(m_handle);
}

bool RenderBlockScion::hasMarginAfterQuirk() const
{
    return RenderBlockScion_hasMarginAfterQuirk(m_handle);
}

void RenderBlockScion::markForPaginationRelayoutIfNeeded()
{
    RenderBlockScion_markForPaginationRelayoutIfNeeded(m_handle);
}

bool RenderBlockScion::hasPercentHeightDescendants() const
{
    return RenderBlockScion_hasPercentHeightDescendants(m_handle);
}

unsigned RenderTextScion::countRenderedCharacterOffsetsUntil(unsigned offset) const
{
    return RenderTextScion_countRenderedCharacterOffsetsUntil(m_handle, offset);
}

unsigned RenderTextScion::length() const
{
    return RenderTextScion_length(m_handle);
}

UChar RenderTextScion::characterAt(unsigned i) const
{
    return RenderTextScion_characterAt(m_handle, i);
}

Layout::InlineTextBox* RenderTextScion::layoutBox() const
{
    return static_cast<Layout::InlineTextBox*>(const_cast<void*>(RenderTextScion_layoutBox(m_handle)));
}

LayoutUnit RenderInlineScion::marginLeft() const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_marginLeft(m_handle));
}

LayoutUnit RenderInlineScion::marginBottom() const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_marginBottom(m_handle));
}

LayoutUnit RenderInlineScion::marginStart(const RenderStyle* otherStyle) const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_marginStart(m_handle, otherStyle));
}

LayoutUnit RenderInlineScion::marginEnd(const RenderStyle* otherStyle) const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_marginEnd(m_handle, otherStyle));
}

LayoutUnit RenderInlineScion::marginBefore(const RenderStyle* otherStyle) const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_marginBefore(m_handle, otherStyle));
}

LayoutUnit RenderInlineScion::marginAfter(const RenderStyle* otherStyle) const
{
    return LayoutUnit::fromRawValue(RenderInlineScion_marginAfter(m_handle, otherStyle));
}

extern "C" int32_t RenderBlockScion_intrinsicBorderForFieldset(const void*);

LayoutUnit RenderBlockScion::intrinsicBorderForFieldset() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_intrinsicBorderForFieldset(m_handle));
}

LayoutUnit RenderBlockScion::borderTop() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_borderTop(m_handle));
}

LayoutUnit RenderBlockScion::borderBottom() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_borderBottom(m_handle));
}

LayoutUnit RenderBlockScion::borderLeft() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_borderLeft(m_handle));
}

LayoutUnit RenderBlockScion::borderRight() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_borderRight(m_handle));
}

LayoutUnit RenderBlockScion::borderBefore() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_borderBefore(m_handle));
}

void RenderBlockScion::setMarginBeforeForChild(RenderBox& child, LayoutUnit value) const
{
    RenderBlockScion_setMarginBeforeForChild(m_handle, &child, value.rawValue());
}

void RenderBlockScion::setMarginAfterForChild(RenderBox& child, LayoutUnit value) const
{
    RenderBlockScion_setMarginAfterForChild(m_handle, &child, value.rawValue());
}

void RenderBlockScion::getFirstLetter(RenderObject*& firstLetter, RenderElement*& firstLetterContainer, RenderObject* skipObject)
{
    const auto objs = RenderBlockScion_getFirstLetter(m_handle, skipObject);
    firstLetter = static_cast<RenderElement*>(objs.firstLetter);
    firstLetterContainer = static_cast<RenderElement*>(objs.firstLetterContainer);
}

bool RenderBlockScion::canHaveChildren() const
{
    return RenderBlockScion_canHaveChildren(m_handle);
}

bool RenderBlockScion::hasPositionedObjects() const
{
    return RenderBlockScion_hasPositionedObjects(m_handle);
}

LayoutUnit RenderBlockScion::logicalLeftOffsetForContent() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_logicalLeftOffsetForContent(m_handle));
}

std::optional<LayoutUnit> RenderBlockScion::availableLogicalHeightForPercentageComputation() const
{
    const auto height = RenderBlockScion_availableLogicalHeightForPercentageComputation(m_handle);
    if (!height.is_valid) {
        return std::nullopt;
    }
    return LayoutUnit::fromRawValue(height.value);
}

bool RenderBlockScion::shouldResetChildLogicalHeightBeforeLayout() const
{
    return RenderBlockScion_shouldResetChildLogicalHeightBeforeLayout(m_handle);
}

void RenderBlockScion::layout()
{
    RenderBlockScion_layout(m_handle);
}

void RenderBlockScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderBlockScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

extern "C" uint8_t RenderElementScion_effectiveOverflowBlockDirection(const void*);
extern "C" uint8_t RenderElementScion_effectiveOverflowInlineDirection(const void*);

Overflow RenderElementScion::effectiveOverflowBlockDirection() const
{
    return static_cast<Overflow>(RenderElementScion_effectiveOverflowBlockDirection(m_handle));
}

Overflow RenderElementScion::effectiveOverflowInlineDirection() const
{
    return static_cast<Overflow>(RenderElementScion_effectiveOverflowInlineDirection(m_handle));
}

extern "C" int32_t RenderBlockScion_textIndentOffset(const void*);

extern "C" int32_t RenderBlockScion_lineHeight(const void*, bool, uint8_t, uint8_t);

LayoutUnit RenderBlockScion::lineHeight(bool firstLine, LineDirectionMode direction, LinePositionMode linePositionMode) const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_lineHeight(m_handle, firstLine, static_cast<uint8_t>(direction), static_cast<uint8_t>(linePositionMode)));
}

LayoutUnit RenderBlockScion::textIndentOffset() const
{
    return LayoutUnit::fromRawValue(RenderBlockScion_textIndentOffset(m_handle));
}

extern "C" void RenderBlockScion_selectionGapRectsForRepaint(const void*, void*, LayoutRectRaw*, LayoutRectRaw*, LayoutRectRaw*);

GapRects RenderBlockScion::selectionGapRectsForRepaint(const RenderLayerModelObject* repaintContainer) const
{
    LayoutRectRaw left, center, right;
    RenderBlockScion_selectionGapRectsForRepaint(m_handle, const_cast<RenderLayerModelObject*>(repaintContainer), &left, &center, &right);
    GapRects result;
    result.uniteLeft(convertLayoutRectRaw(left));
    result.uniteCenter(convertLayoutRectRaw(center));
    result.uniteRight(convertLayoutRectRaw(right));
    return result;
}

extern "C" bool RenderBoxScion_foregroundIsKnownToBeOpaqueInRect(const void*, LayoutRectRaw, unsigned);

bool RenderBoxScion::foregroundIsKnownToBeOpaqueInRect(const LayoutRect& localRect, unsigned maxDepthToTest) const
{
    return RenderBoxScion_foregroundIsKnownToBeOpaqueInRect(m_handle, convertLayoutRect(localRect), maxDepthToTest);
}

extern "C" WEBCORE_EXPORT bool RenderBox_foregroundIsKnownToBeOpaqueInRect(const void* box, LayoutRectRaw localRect, unsigned maxDepthToTest)
{
    return static_cast<const RenderBox*>(box)->foregroundIsKnownToBeOpaqueInRect(convertLayoutRectRaw(localRect), maxDepthToTest);
}

extern "C" const void* RenderObjectScion_debugDescription(const void*);

String RenderObjectScion::debugDescription() const
{
    const auto original = static_cast<const String*>(RenderObjectScion_debugDescription(m_handle));
    const auto copy = *original;
    delete original;
    return copy;
}

String RenderBlockScion::debugDescription() const
{
    const auto original = static_cast<const String*>(RenderBlockScion_debugDescription(m_handle));
    const auto copy = *original;
    delete original;
    return copy;
}

bool RenderBlockScion::isInlineBlockOrInlineTable() const
{
    return RenderBlockScion_isInlineBlockOrInlineTable(m_handle);
}

bool RenderBlockScion::isSelfCollapsingBlock() const
{
    return RenderBlockScion_isSelfCollapsingBlock(m_handle);
}

const RenderStyle& RenderBlockScion::outlineStyleForRepaint() const
{
    return *static_cast<const RenderStyle*>(RenderBlockScion_outlineStyleForRepaint(m_handle));
}

void RenderBlockFlowScion::willBeDestroyed()
{
    RenderBlockFlowScion_willBeDestroyed(m_handle);
}

LayoutUnit RenderBlockFlowScion::collapsedMarginAfter() const
{
    return LayoutUnit::fromRawValue(RenderBlockFlowScion_collapsedMarginAfter(m_handle));
}

void RenderBlockFlowScion::dirtyLineFromChangedChild()
{
    RenderBlockFlowScion_dirtyLineFromChangedChild(m_handle);
}

void RenderBlockFlowScion::marginBeforeEstimateForChild(RenderBox& child, LayoutUnit& positiveMarginBefore, LayoutUnit& negativeMarginBefore) const
{
    const auto posNegMargin = RenderBlockFlowScion_marginBeforeEstimateForChild(m_handle, &child, positiveMarginBefore.rawValue(), negativeMarginBefore.rawValue());
    positiveMarginBefore = WebCore::LayoutUnit::fromRawValue(posNegMargin.positive);
    negativeMarginBefore = WebCore::LayoutUnit::fromRawValue(posNegMargin.negative);
}

RenderMultiColumnFlow* RenderBlockFlowScion::multiColumnFlow() const
{
    return static_cast<RenderMultiColumnFlow*>(RenderBlockFlowScion_multiColumnFlow(m_handle));
}

bool RenderBlockFlowScion::requiresColumns(int desiredColumnCount) const
{
    return RenderBlockFlowScion_requiresColumns(m_handle, desiredColumnCount);
}

bool RenderBlockFlowScion::willCreateColumns(std::optional<unsigned> desiredColumnCount) const
{
    return RenderBlockFlowScion_willCreateColumns(m_handle, !!desiredColumnCount, desiredColumnCount.value_or(0));
}

bool RenderBlockFlowScion::containsFloats() const
{
    return RenderBlockFlowScion_containsFloats(m_handle);
}

bool RenderBlockFlowScion::containsFloat(RenderBox& renderer) const
{
    return RenderBlockFlowScion_containsFloat(m_handle, &renderer);
}

void RenderBlockFlowScion::deleteLines()
{
    RenderBlockFlowScion_deleteLines(m_handle);
}

void RenderBlockFlowScion::addFloatsToNewParent(RenderBlockFlow& toBlockFlow) const
{
    RenderBlockFlowScion_addFloatsToNewParent(m_handle, &toBlockFlow);
}

void RenderBlockFlowScion::removeFloatingObjects()
{
    RenderBlockFlowScion_removeFloatingObjects(m_handle);
}

LayoutUnit RenderBlockFlowScion::lowestFloatLogicalBottom(uint8_t floatType) const
{
    return LayoutUnit::fromRawValue(RenderBlockFlowScion_lowestFloatLogicalBottom(m_handle, floatType));
}

Position RenderBlockFlowScion::positionForPoint(const LayoutPoint& point, HitTestSource source)
{
    return positionFromRaw(RenderBlockFlowScion_positionForPointWithoutFragment(m_handle, { point.x().rawValue(), point.y().rawValue() }, static_cast<bool>(source)));
}

VisiblePosition RenderBlockFlowScion::positionForPoint(const LayoutPoint& point, HitTestSource source, const RenderFragmentContainer* fragment)
{
    auto raw = RenderBlockFlowScion_positionForPoint(m_handle, { point.x().rawValue(), point.y().rawValue() }, static_cast<bool>(source), fragment ? fragment->scion() : nullptr);
    return { positionFromRaw(raw.deepPosition), static_cast<Affinity>(raw.affinity) };
}

void RenderBlockFlowScion::setChildrenInline(bool value)
{
    RenderBlockFlowScion_setChildrenInline(m_handle, value);
}

const LayoutIntegration::LineLayout* RenderBlockFlowScion::inlineLayout() const
{
    return static_cast<const LayoutIntegration::LineLayout*>(RenderBlockFlowScion_inlineLayout(m_handle));
}

LayoutIntegration::LineLayout* RenderBlockFlowScion::inlineLayout()
{
    return static_cast<LayoutIntegration::LineLayout*>(RenderBlockFlowScion_inlineLayout(m_handle));
}

bool RenderBlockFlowScion::hasInlineLayout() const
{
    return RenderBlockFlowScion_hasInlineLayout(m_handle);
}

void RenderBlockFlowScion::invalidateLineLayoutPath(uint8_t invalidationReason)
{
    RenderBlockFlowScion_invalidateLineLayoutPath(m_handle, invalidationReason);
}

std::optional<uint64_t> RenderBlockFlowScion::lineIndexAfterPageBreak() const
{
    auto lineIndex = RenderBlockFlowScion_lineIndexAfterPageBreak(m_handle);
    if (lineIndex < 0)
        return std::nullopt;
    return static_cast<uint64_t>(lineIndex);
}

bool RenderBlockFlowScion::shouldInvalidateLineLayoutPath(RenderObject& renderer, bool isRemoval)
{
    return RenderBlockFlowScion_shouldInvalidateLineLayoutPath(m_handle, &renderer, isRemoval);
}

void RenderBlockFlowScion::styleWillChange(RenderElement& renderer, const RenderStyle& newStyle, uint8_t diff)
{
    RenderBlockFlowScion_lineLayoutStyleWillChange(m_handle, &renderer, &newStyle, diff);
}

bool RenderBlockFlowScion::inlineLayoutHasDetachedContent() const
{
    return RenderBlockFlowScion_inlineLayoutHasDetachedContent(m_handle);
}

LayoutUnit RenderBlockFlowScion::maxPositiveMarginBefore() const
{
    return LayoutUnit::fromRawValue(RenderBlockFlowScion_maxPositiveMarginBefore(m_handle));
}

LayoutUnit RenderBlockFlowScion::maxNegativeMarginBefore() const
{
    return LayoutUnit::fromRawValue(RenderBlockFlowScion_maxNegativeMarginBefore(m_handle));
}

LayoutUnit RenderBlockFlowScion::maxPositiveMarginAfter() const
{
    return LayoutUnit::fromRawValue(RenderBlockFlowScion_maxPositiveMarginAfter(m_handle));
}

LayoutUnit RenderBlockFlowScion::maxNegativeMarginAfter() const
{
    return LayoutUnit::fromRawValue(RenderBlockFlowScion_maxNegativeMarginAfter(m_handle));
}

void RenderBlockFlowScion::styleWillChange(StyleDifference diff, const RenderStyle& newStyle)
{
    RenderBlockFlowScion_styleWillChange(m_handle, static_cast<uint8_t>(diff), &newStyle);
}

std::optional<LayoutUnit> RenderBlockFlowScion::firstLineBaseline() const
{
    const auto baseline = RenderBlockFlowScion_firstLineBaseline(m_handle);
    if (!baseline.is_valid) {
        return std::nullopt;
    }
    return LayoutUnit::fromRawValue(baseline.value);
}

void RenderBlockFlowScion::setWk(void* wk)
{
    RenderBlockFlowScion_setWk(wk, m_handle);
}

extern "C" void RenderViewScion_destroyImageQualityController(void*);

RenderViewScion::~RenderViewScion()
{
    RenderViewScion_destroyImageQualityController(m_handle);
    // TODO(asuhan): implement this
}

RenderSelection& RenderViewScion::selection()
{
    return *static_cast<RenderSelection*>(RenderViewScion_selection(m_handle));
}

bool RenderViewScion::printing() const
{
    return RenderViewScion_printing(m_handle);
}

void RenderViewScion::updateHitTestResult(HitTestResult& result, const LayoutPoint& point)
{
    HitTestResultRaw resultRaw { convertHitTestLocation(result.hitTestLocation()), result.innerNode(), result.innerNonSharedNode(), convertLayoutPoint(result.localPoint()) };
    RenderViewScion_updateHitTestResult(m_handle, &resultRaw, convertLayoutPoint(point));
    result.setInnerNode(static_cast<Node*>(resultRaw.innerNode));
    result.setInnerNonSharedNode(static_cast<Node*>(resultRaw.innerNonSharedNode));
    result.setLocalPoint(convertLayoutPoint(resultRaw.localPoint));
}

LayoutUnit RenderViewScion::pageOrViewLogicalHeight() const
{
    return LayoutUnit::fromRawValue(RenderViewScion_pageOrViewLogicalHeight(m_handle));
}

bool RenderViewScion::requiresLayer() const
{
    return RenderViewScion_requiresLayer(m_handle);
}

bool RenderViewScion::isChildAllowed(const RenderObject& child, const RenderStyle& style) const
{
    return RenderViewScion_isChildAllowed(m_handle, const_cast<void*>(static_cast<const void*>(&child)), &style);
}

void RenderViewScion::layout()
{
    RenderViewScion_layout(m_handle);
}

void RenderViewScion::updateLogicalWidth()
{
    RenderViewScion_updateLogicalWidth(m_handle);
}

RenderBox::LogicalExtentComputedValues RenderViewScion::computeLogicalHeight(LayoutUnit logicalHeight, LayoutUnit logicalTop) const
{
    const auto e = RenderViewScion_computeLogicalHeight(m_handle, logicalHeight.rawValue(), logicalTop.rawValue());
    return {
        LayoutUnit::fromRawValue(e.extent),
        LayoutUnit::fromRawValue(e.position),
        { LayoutUnit::fromRawValue(e.margins.before), LayoutUnit::fromRawValue(e.margins.after), LayoutUnit::fromRawValue(e.margins.start), LayoutUnit::fromRawValue(e.margins.end) }
    };
}

LayoutUnit RenderViewScion::availableLogicalHeight(AvailableLogicalHeightType heightType) const
{
    return LayoutUnit::fromRawValue(RenderViewScion_availableLogicalHeight(m_handle, heightType == IncludeMarginBorderPadding));
}

int RenderViewScion::viewHeight() const
{
    return RenderViewScion_viewHeight(m_handle);
}

int RenderViewScion::viewWidth() const
{
    return RenderViewScion_viewWidth(m_handle);
}

int RenderViewScion::viewLogicalWidth() const
{
    return RenderViewScion_viewLogicalWidth(m_handle);
}

int RenderViewScion::viewLogicalHeight() const
{
    return RenderViewScion_viewLogicalHeight(m_handle);
}

LayoutUnit RenderViewScion::clientLogicalWidthForFixedPosition() const
{
    return LayoutUnit::fromRawValue(RenderViewScion_clientLogicalWidthForFixedPosition(m_handle));
}

LayoutUnit RenderViewScion::clientLogicalHeightForFixedPosition() const
{
    return LayoutUnit::fromRawValue(RenderViewScion_clientLogicalHeightForFixedPosition(m_handle));
}

LocalFrameView& RenderViewScion::frameView() const
{
    return *static_cast<LocalFrameView*>(RenderViewScion_frameView(m_handle));
}

Ref<LocalFrameView> RenderViewScion::protectedFrameView() const
{
    return frameView();
}

Layout::InitialContainingBlock& RenderViewScion::initialContainingBlock()
{
    return *const_cast<Layout::InitialContainingBlock*>(static_cast<const Layout::InitialContainingBlock*>(RenderViewScion_initialContainingBlock(m_handle)));
}

Layout::LayoutState& RenderViewScion::layoutState()
{
    return *static_cast<Layout::LayoutState*>(RenderViewScion_layoutState(m_handle));
}

bool RenderViewScion::needsRepaintHackAfterCompositingLayerUpdateForDebugOverlaysOnly() const
{
    return RenderViewScion_needsRepaintHackAfterCompositingLayerUpdateForDebugOverlaysOnly(m_handle);
}

void RenderViewScion::updateQuirksMode()
{
    RenderViewScion_updateQuirksMode(m_handle);
}

bool RenderViewScion::needsEventRegionUpdateForNonCompositedFrame() const
{
    return RenderViewScion_needsEventRegionUpdateForNonCompositedFrame(m_handle);
}

void RenderViewScion::setNeedsEventRegionUpdateForNonCompositedFrame(bool value)
{
    RenderViewScion_setNeedsEventRegionUpdateForNonCompositedFrame(m_handle, value);
}

std::optional<WebCore::RenderObject::RepaintRects> RenderViewScion::computeVisibleRectsInContainer(const WebCore::RenderObject::RepaintRects& rects, const RenderLayerModelObject* container, WebCore::RenderObject::VisibleRectContext context) const
{
    if (container && !container->scion()) {
        ASSERT_NOT_REACHED();
    }
    const auto rectsRaw = convertRepaintRects(rects);
    const auto contextRaw = convertVisibleRectContext(context);
    const auto raw = RenderViewScion_computeVisibleRectsInContainer(m_handle, rectsRaw, container ? container->scion() : nullptr, contextRaw);
    if (!raw.is_valid) {
        return {};
    }
    return convertRepaintRectsRaw(raw.rects);
}

void RenderViewScion::repaintRootContents()
{
    RenderViewScion_repaintRootContents(m_handle);
}

void RenderViewScion::repaintViewRectangle(const LayoutRect& repaintRect) const
{
    RenderViewScion_repaintViewRectangle(m_handle, convertLayoutRect(repaintRect));
}

void RenderViewScion::repaintViewAndCompositedLayers()
{
    RenderViewScion_repaintViewAndCompositedLayers(m_handle);
}

void RenderViewScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderViewScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

RenderElement* RenderViewScion::rendererForRootBackground() const
{
    return static_cast<RenderElement*>(RenderViewScion_rendererForRootBackground(m_handle));
}

const IntRect& RenderViewScion::printRect() const
{
    const auto r = RenderViewScion_printRect(m_handle);
    m_printRect = { { r.location.x, r.location.y }, { r.size.width, r.size.height } };
    return m_printRect;
}

IntRect RenderViewScion::unscaledDocumentRect() const
{
    const auto raw = RenderViewScion_unscaledDocumentRect(m_handle);
    return IntRect({ raw.location.x, raw.location.y }, { raw.size.width, raw.size.height });
}

LayoutRect RenderViewScion::unextendedBackgroundRect() const
{
    return convertLayoutRectRaw(RenderViewScion_unextendedBackgroundRect(m_handle));
}

LayoutRect RenderViewScion::backgroundRect() const
{
    return convertLayoutRectRaw(RenderViewScion_backgroundRect(m_handle));
}

IntRect RenderViewScion::documentRect() const
{
    const auto raw = RenderViewScion_documentRect(m_handle);
    return IntRect({ raw.location.x, raw.location.y }, { raw.size.width, raw.size.height });
}

bool RenderViewScion::rootElementShouldPaintBaseBackground() const
{
    return RenderViewScion_rootElementShouldPaintBaseBackground(m_handle);
}

bool RenderViewScion::shouldPaintBaseBackground() const
{
    return RenderViewScion_shouldPaintBaseBackground(m_handle);
}

bool RenderViewScion::hasQuotesNeedingUpdate() const
{
    return RenderViewScion_hasQuotesNeedingUpdate(m_handle);
}

FloatSize RenderViewScion::sizeForCSSDefaultViewportUnits() const
{
    const auto size = RenderViewScion_sizeForCSSDefaultViewportUnits(m_handle);
    return { size.width, size.height };
}

void RenderViewScion::setHasQuotesNeedingUpdate(bool b)
{
    RenderViewScion_setHasQuotesNeedingUpdate(m_handle, b);
}

void RenderViewScion::addCounterNeedingUpdate(RenderCounter& renderer)
{
    RenderViewScion_addCounterNeedingUpdate(m_handle, &renderer);
}

WTF::SingleThreadWeakHashSet<RenderCounter> RenderViewScion::takeCountersNeedingUpdate()
{
    WTF::SingleThreadWeakHashSet<RenderCounter> counters;
    RenderViewScion_takeCountersNeedingUpdate(m_handle, &counters);
    return counters;
}

void RenderViewScion::incrementRendersWithOutline()
{
    RenderViewScion_incrementRendersWithOutline(m_handle);
}

void RenderViewScion::decrementRendersWithOutline()
{
    RenderViewScion_decrementRendersWithOutline(m_handle);
}

extern "C" void RenderViewScion_imageQualityRendererWillBeDestroyed(void*, void*);

void RenderViewScion::imageQualityRendererWillBeDestroyed(RenderBoxModelObject& renderer)
{
    RenderViewScion_imageQualityRendererWillBeDestroyed(m_handle, &renderer);
}

bool RenderViewScion::hasRenderersWithOutline() const
{
    return RenderViewScion_hasRenderersWithOutline(m_handle);
}

uint64_t RenderViewScion::rendererCount() const
{
    return RenderViewScion_rendererCount(m_handle);
}

bool RenderViewScion::hasSoftwareFilters() const
{
    return RenderViewScion_hasSoftwareFilters(m_handle);
}

void RenderViewScion::didCreateRenderer()
{
    RenderViewScion_didCreateRenderer(m_handle);
}

void RenderViewScion::didDestroyRenderer()
{
    RenderViewScion_didDestroyRenderer(m_handle);
}

namespace {

IntRectRaw convertIntRect(const IntRect& r)
{
    return { r.location().x(), r.location().y(), r.size().width(), r.size().height() };
}

} // namespace

void RenderViewScion::updateVisibleViewportRect(const IntRect& visibleRect)
{
    RenderViewScion_updateVisibleViewportRect(m_handle, convertIntRect(visibleRect));
}

void RenderViewScion::resumePausedImageAnimationsIfNeeded(const IntRect& visibleRect)
{
    RenderViewScion_resumePausedImageAnimationsIfNeeded(m_handle, convertIntRect(visibleRect));
}

void RenderViewScion::layerChildrenChangedDuringStyleChange(RenderLayer& layer)
{
    RenderViewScion_layerChildrenChangedDuringStyleChange(m_handle, &layer);
}

RenderLayer* RenderViewScion::takeStyleChangeLayerTreeMutationRoot()
{
    return static_cast<RenderLayer*>(RenderViewScion_takeStyleChangeLayerTreeMutationRoot(m_handle));
}

void RenderViewScion::registerBoxWithScrollSnapPositions(const RenderBox& box)
{
    RenderViewScion_registerBoxWithScrollSnapPositions(m_handle, &box);
}

void RenderViewScion::unregisterBoxWithScrollSnapPositions(const RenderBox& box)
{
    RenderViewScion_unregisterBoxWithScrollSnapPositions(m_handle, &box);
}

void RenderViewScion::registerContainerQueryBox(const RenderBox& box)
{
    RenderViewScion_registerContainerQueryBox(m_handle, &box);
}

void RenderViewScion::unregisterContainerQueryBox(const RenderBox& box)
{
    RenderViewScion_unregisterContainerQueryBox(m_handle, &box);
}

const SingleThreadWeakHashSet<const RenderBox>& RenderViewScion::boxesWithScrollSnapPositions() const
{
    m_boxesWithScrollSnapPositions.clear();
    RenderViewScion_boxesWithScrollSnapPositions(m_handle, &m_boxesWithScrollSnapPositions);
    return m_boxesWithScrollSnapPositions;
}

const SingleThreadWeakHashSet<const RenderBox>& RenderViewScion::containerQueryBoxes() const
{
    m_containerQueryBoxes.clear();
    RenderViewScion_containerQueryBoxes(m_handle, &m_containerQueryBoxes);
    return m_containerQueryBoxes;
}

SingleThreadWeakPtr<RenderElement> RenderViewScion::viewTransitionRoot() const
{
    return static_cast<RenderElement*>(RenderViewScion_viewTransitionRoot(m_handle));
}

void RenderViewScion::styleDidChange(StyleDifference diff, const RenderStyle* oldStyle)
{
    RenderViewScion_styleDidChange(m_handle, static_cast<uint8_t>(diff), oldStyle);
}

void RenderViewScion::mapLocalToContainer(const RenderLayerModelObject* ancestorContainer, TransformState& transformState, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    RenderViewScion_mapLocalToContainer(m_handle, const_cast<RenderLayerModelObject*>(ancestorContainer), &transformState, mode.toRaw(), wasFixed);
}

const RenderObject* RenderViewScion::pushMappingToContainer(const RenderLayerModelObject* ancestorToStopAt, RenderGeometryMap& geometryMap) const
{
    return static_cast<const RenderObject*>(RenderViewScion_pushMappingToContainer(m_handle, ancestorToStopAt ? ancestorToStopAt->scion() : nullptr, &geometryMap));
}

void RenderViewScion::mapAbsoluteToLocalPoint(OptionSet<MapCoordinatesMode> mode, TransformState& transformState) const
{
    RenderViewScion_mapAbsoluteToLocalPoint(m_handle, mode.toRaw(), &transformState);
}

bool RenderViewScion::requiresColumns(int desiredColumnCount) const
{
    return RenderViewScion_requiresColumns(m_handle, desiredColumnCount);
}

void RenderViewScion::computeColumnCountAndWidth()
{
    RenderViewScion_computeColumnCountAndWidth(m_handle);
}

void RenderViewScion::updateInitialContainingBlockSize()
{
    RenderViewScion_updateInitialContainingBlockSize(m_handle);
}

bool RenderViewScion::shouldUsePrintingLayout() const
{
    return RenderViewScion_shouldUsePrintingLayout(m_handle);
}

void RenderViewScion::setWk(void* wk)
{
    RenderViewScion_setWk(wk, m_handle);
}

void* RenderViewScion::createRepaintRegionAccumulator() const
{
    return RepaintRegionAccumulator_create(m_handle);
}

void RenderViewScion::destroyRepaintRegionAccumulator(void* accumulatedRepaintRegion)
{
    RepaintRegionAccumulator_destroy(accumulatedRepaintRegion);
}

bool LegacyRenderSVGRootScion::isEmbeddedThroughSVGImage() const
{
    return LegacyRenderSVGRootScion_isEmbeddedThroughSVGImage(m_handle);
}

std::optional<FloatRect> LegacyRenderSVGRootScion::computeFloatVisibleRectInContainer(const FloatRect& rect, const RenderLayerModelObject* container, RenderObject::VisibleRectContext context) const
{
    auto rectRaw = toFloatRectRaw(rect);
    if (!LegacyRenderSVGRootScion_computeFloatVisibleRectInContainer(m_handle, &rectRaw, container, convertVisibleRectContext(context)))
        return std::nullopt;
    return toFloatRect(rectRaw);
}

void LegacyRenderSVGRootScion::setNeedsBoundariesUpdate()
{
    LegacyRenderSVGRootScion_setNeedsBoundariesUpdate(m_handle);
}

void LegacyRenderSVGRootScion::setNeedsTransformUpdate()
{
    LegacyRenderSVGRootScion_setNeedsTransformUpdate(m_handle);
}

bool RenderImageScion::canHaveChildren() const
{
    return RenderImageScion_canHaveChildren(m_handle);
}

float RenderImageScion::imageDevicePixelRatio() const
{
    return RenderImageScion_imageDevicePixelRatio(m_handle);
}

bool RenderImageScion::isGeneratedContent() const
{
    return RenderImageScion_isGeneratedContent(m_handle);
}

extern "C" bool RenderElementScion_isVisibleInViewport(const void*);
extern "C" uint8_t RenderElementScion_imageFrameAvailable(void*, void*, uint8_t, bool, IntRectRaw);
extern "C" uint8_t RenderElementScion_imageVisibleInViewport(const void*, const void*);
extern "C" void RenderElementScion_notifyFinished(void*, void*);
extern "C" void RenderElementScion_scheduleRenderingUpdateForImage(void*);
extern "C" bool RenderElementScion_allowsAnimation(const void*);
extern "C" OptionalLayoutUnitRaw RenderBlockFlowScion_inlineBlockBaseline(const void*, bool isVertical);
extern "C" uint32_t RenderViewScion_pageCount(const void*);
extern "C" void RenderViewScion_registerForVisibleInViewportCallback(void*, void*);
extern "C" void RenderViewScion_unregisterForVisibleInViewportCallback(void*, void*);
extern "C" const void* RenderListItemScion_markerTextWithoutSuffix(const void*);
extern "C" const void* RenderListItemScion_markerTextWithSuffix(const void*);
extern "C" bool RenderWidgetScion_requiresAcceleratedCompositing(const void*);
extern "C" void RenderImageScion_areaElementFocusChanged(void*, void*);
extern "C" int32_t RenderBoxScion_clientLeft(const void*);
extern "C" int32_t RenderBoxScion_clientTop(const void*);
extern "C" int32_t RenderBoxScion_scrollWidth(const void*);
extern "C" int32_t RenderBoxScion_scrollHeight(const void*);

bool RenderElementScion::isVisibleInViewport() const
{
    return RenderElementScion_isVisibleInViewport(m_handle);
}

VisibleInViewportState RenderElementScion::imageFrameAvailable(CachedImage& image, ImageAnimatingState animatingState, const IntRect* changeRect)
{
    return static_cast<VisibleInViewportState>(RenderElementScion_imageFrameAvailable(m_handle, &image, static_cast<uint8_t>(animatingState), changeRect, changeRect ? IntRectRaw { { changeRect->x(), changeRect->y() }, { changeRect->width(), changeRect->height() } } : IntRectRaw {}));
}

VisibleInViewportState RenderElementScion::imageVisibleInViewport(const Document& document) const
{
    return static_cast<VisibleInViewportState>(RenderElementScion_imageVisibleInViewport(m_handle, &document));
}

void RenderElementScion::notifyFinished(CachedResource& resource)
{
    RenderElementScion_notifyFinished(m_handle, &resource);
}

void RenderElementScion::scheduleRenderingUpdateForImage()
{
    RenderElementScion_scheduleRenderingUpdateForImage(m_handle);
}

bool RenderElementScion::allowsAnimation() const
{
    return RenderElementScion_allowsAnimation(m_handle);
}

std::optional<LayoutUnit> RenderBlockFlowScion::inlineBlockBaseline(LineDirectionMode lineDirection) const
{
    return fromOptionalLayoutUnitRaw(RenderBlockFlowScion_inlineBlockBaseline(m_handle, lineDirection == VerticalLine));
}

unsigned RenderViewScion::pageCount() const
{
    return RenderViewScion_pageCount(m_handle);
}

void RenderViewScion::registerForVisibleInViewportCallback(RenderElement& renderer)
{
    RenderViewScion_registerForVisibleInViewportCallback(m_handle, &renderer);
}

void RenderViewScion::unregisterForVisibleInViewportCallback(RenderElement& renderer)
{
    RenderViewScion_unregisterForVisibleInViewportCallback(m_handle, &renderer);
}

StringView RenderListItemScion::markerTextWithoutSuffix() const
{
    return adoptStringView(RenderListItemScion_markerTextWithoutSuffix(m_handle));
}

StringView RenderListItemScion::markerTextWithSuffix() const
{
    return adoptStringView(RenderListItemScion_markerTextWithSuffix(m_handle));
}

void RenderTableScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderBlockScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

bool RenderWidgetScion::requiresAcceleratedCompositing() const
{
    return RenderWidgetScion_requiresAcceleratedCompositing(m_handle);
}

void RenderImageScion::areaElementFocusChanged(HTMLAreaElement* element)
{
    RenderImageScion_areaElementFocusChanged(m_handle, element);
}

LayoutUnit RenderBoxScion::clientLeft() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_clientLeft(m_handle));
}

LayoutUnit RenderBoxScion::clientTop() const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_clientTop(m_handle));
}

int RenderBoxScion::scrollWidth() const
{
    return RenderBoxScion_scrollWidth(m_handle);
}

int RenderBoxScion::scrollHeight() const
{
    return RenderBoxScion_scrollHeight(m_handle);
}

extern "C" LayoutRectRaw RenderBoxScion_clipRect(const void*, LayoutPointRaw, void* fragment);
extern "C" LayoutRectRaw RenderBoxScion_maskClipRect(const void*, LayoutPointRaw);
extern "C" int32_t RenderBoxScion_availableLogicalHeight(const void*, bool includeMarginBorderPadding);
extern "C" void RenderBlockFlowScion_markSiblingsWithFloatsForLayout(void*, void*);
extern "C" void RenderImageScion_setImageDevicePixelRatio(void*, float);
extern "C" void* RenderTableRowScion_section(const void*);
extern "C" uint32_t RenderGridScion_autoRepeatCountForDirection(const void*, bool isForColumns);
extern "C" bool RenderElementScion_hasPausedImageAnimations(const void*);

void RenderTableCellScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderBlockScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

void RenderListItemScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderBlockScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

LayoutRect RenderBoxScion::clipRect(const LayoutPoint& location, RenderFragmentContainer* fragment) const
{
    return convertLayoutRectRaw(RenderBoxScion_clipRect(m_handle, convertLayoutPoint(location), fragment));
}

LayoutRect RenderBoxScion::maskClipRect(const LayoutPoint& paintOffset) const
{
    return convertLayoutRectRaw(RenderBoxScion_maskClipRect(m_handle, convertLayoutPoint(paintOffset)));
}

LayoutUnit RenderBoxScion::availableLogicalHeight(AvailableLogicalHeightType heightType) const
{
    return LayoutUnit::fromRawValue(RenderBoxScion_availableLogicalHeight(m_handle, heightType == IncludeMarginBorderPadding));
}

void RenderBlockFlowScion::markSiblingsWithFloatsForLayout(RenderBox* floatToRemove)
{
    RenderBlockFlowScion_markSiblingsWithFloatsForLayout(m_handle, floatToRemove);
}

void RenderImageScion::setImageDevicePixelRatio(float factor)
{
    RenderImageScion_setImageDevicePixelRatio(m_handle, factor);
}

RenderTableSection* RenderTableRowScion::section() const
{
    return static_cast<RenderTableSection*>(RenderTableRowScion_section(m_handle));
}

unsigned RenderGridScion::autoRepeatCountForDirection(GridTrackSizingDirection direction) const
{
    return RenderGridScion_autoRepeatCountForDirection(m_handle, direction == GridTrackSizingDirection::ForColumns);
}

bool RenderElementScion::hasPausedImageAnimations() const
{
    return RenderElementScion_hasPausedImageAnimations(m_handle);
}

extern "C" void* RenderBoxScion_createAnonymousBoxWithSameTypeAs(const void*, const void*);
extern "C" void RenderObjectScion_updateHitTestResult(void*, HitTestResultRaw*, LayoutPointRaw);

static RenderPtr<RenderBox> createAnonymousBoxWithSameTypeAsScion(const void* handle, const RenderBox& renderer)
{
    return RenderPtr<RenderBox>(static_cast<RenderBox*>(RenderBoxScion_createAnonymousBoxWithSameTypeAs(handle, &renderer)));
}

static void updateHitTestResultScion(void* handle, HitTestResult& result, const LayoutPoint& point)
{
    HitTestResultRaw resultRaw { convertHitTestLocation(result.hitTestLocation()), result.innerNode(), result.innerNonSharedNode(), convertLayoutPoint(result.localPoint()) };
    RenderObjectScion_updateHitTestResult(handle, &resultRaw, convertLayoutPoint(point));
    result.setInnerNode(static_cast<Node*>(resultRaw.innerNode));
    result.setInnerNonSharedNode(static_cast<Node*>(resultRaw.innerNonSharedNode));
    result.setLocalPoint(convertLayoutPoint(resultRaw.localPoint));
}

RenderPtr<RenderBox> RenderTableScion::createAnonymousBoxWithSameTypeAs(const RenderBox& renderer) const
{
    return createAnonymousBoxWithSameTypeAsScion(m_handle, renderer);
}

RenderPtr<RenderBox> RenderTableSectionScion::createAnonymousBoxWithSameTypeAs(const RenderBox& renderer) const
{
    return createAnonymousBoxWithSameTypeAsScion(m_handle, renderer);
}

RenderPtr<RenderBox> RenderTableRowScion::createAnonymousBoxWithSameTypeAs(const RenderBox& renderer) const
{
    return createAnonymousBoxWithSameTypeAsScion(m_handle, renderer);
}

RenderPtr<RenderBox> RenderTableCellScion::createAnonymousBoxWithSameTypeAs(const RenderBox& renderer) const
{
    return createAnonymousBoxWithSameTypeAsScion(m_handle, renderer);
}

void RenderInlineScion::updateHitTestResult(HitTestResult& result, const LayoutPoint& point)
{
    updateHitTestResultScion(m_handle, result, point);
}

void RenderMultiColumnSetScion::updateHitTestResult(HitTestResult& result, const LayoutPoint& point)
{
    updateHitTestResultScion(m_handle, result, point);
}

int RenderTextControlSingleLineScion::scrollWidth() const
{
    return RenderBoxScion_scrollWidth(m_handle);
}

int RenderTextControlSingleLineScion::scrollHeight() const
{
    return RenderBoxScion_scrollHeight(m_handle);
}

int RenderTextControlSingleLineScion::scrollLeft() const
{
    return RenderBoxScion_scrollLeft(m_handle);
}

int RenderTextControlSingleLineScion::scrollTop() const
{
    return RenderBoxScion_scrollTop(m_handle);
}

void RenderTextControlSingleLineScion::setScrollLeft(int position, const void* options)
{
    RenderBoxScion_setScrollLeft(m_handle, position, options);
}

void RenderTextControlSingleLineScion::setScrollTop(int position, const void* options)
{
    RenderBoxScion_setScrollTop(m_handle, position, options);
}

extern "C" uint32_t RenderGridScion_explicitGridStartForDirection(const void*, bool isForColumns);

extern "C" OptionalRepaintRectsRaw RenderInlineScion_computeVisibleRectsInContainer(const void*, RepaintRectsRaw, const void*, VisibleRectContextRaw);

std::optional<RenderObject::RepaintRects> RenderInlineScion::computeVisibleRectsInContainer(const RenderObject::RepaintRects& rects, const RenderLayerModelObject* container, RenderObject::VisibleRectContext context) const
{
    if (container && !container->scion()) {
        ASSERT_NOT_REACHED();
    }
    const auto raw = RenderInlineScion_computeVisibleRectsInContainer(m_handle, convertRepaintRects(rects), container ? container->scion() : nullptr, convertVisibleRectContext(context));
    if (!raw.is_valid) {
        return {};
    }
    return convertRepaintRectsRaw(raw.rects);
}

void RenderInlineScion::mapLocalToContainer(const RenderLayerModelObject* ancestorContainer, TransformState& transformState, OptionSet<MapCoordinatesMode> mode, bool* wasFixed) const
{
    RenderObjectScion_mapLocalToContainer(m_handle, const_cast<RenderLayerModelObject*>(ancestorContainer), &transformState, mode.toRaw(), wasFixed);
}

unsigned RenderGridScion::explicitGridStartForDirection(GridTrackSizingDirection direction) const
{
    return RenderGridScion_explicitGridStartForDirection(m_handle, direction == GridTrackSizingDirection::ForColumns);
}

extern "C" bool RenderElementScion_isFlexItemIncludingDeprecated(const void*);
extern "C" VisiblePositionRaw RenderBlockScion_positionForPoint(void*, LayoutPointRaw, bool, void*);
extern "C" void RenderDeprecatedFlexibleBoxScion_layoutBlock(void*, bool);
extern "C" bool LegacyRenderSVGRootScion_isEmbeddedThroughFrameContainingSVGDocument(const void*);

bool RenderElementScion::isFlexItemIncludingDeprecated() const
{
    return RenderElementScion_isFlexItemIncludingDeprecated(m_handle);
}

VisiblePosition RenderBlockScion::positionForPoint(const LayoutPoint& point, HitTestSource source, const RenderFragmentContainer* fragment)
{
    auto raw = RenderBlockScion_positionForPoint(m_handle, { point.x().rawValue(), point.y().rawValue() }, static_cast<bool>(source), fragment ? fragment->scion() : nullptr);
    return { positionFromRaw(raw.deepPosition), static_cast<Affinity>(raw.affinity) };
}

void RenderDeprecatedFlexibleBoxScion::layoutBlock(bool relayoutChildren)
{
    RenderDeprecatedFlexibleBoxScion_layoutBlock(m_handle, relayoutChildren);
}

bool LegacyRenderSVGRootScion::isEmbeddedThroughFrameContainingSVGDocument() const
{
    return LegacyRenderSVGRootScion_isEmbeddedThroughFrameContainingSVGDocument(m_handle);
}

extern "C" void RenderWidgetScion_paint(void*, void*, LayoutPointRaw);
extern "C" void RenderBoxScion_removeFloatingAndInvalidateForLayout(void*);
extern "C" void RenderElementScion_resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(void*, void*);

void RenderWidgetScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderWidgetScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

void RenderBoxScion::removeFloatingAndInvalidateForLayout()
{
    RenderBoxScion_removeFloatingAndInvalidateForLayout(m_handle);
}

void RenderElementScion::resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(RenderFragmentedFlow* fragmentedFlow)
{
    RenderElementScion_resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(m_handle, fragmentedFlow ? fragmentedFlow->scion() : nullptr);
}

void RenderBlockScion::resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(RenderFragmentedFlow* fragmentedFlow)
{
    RenderElementScion_resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(m_handle, fragmentedFlow ? fragmentedFlow->scion() : nullptr);
}

extern "C" bool RenderLayerModelObjectScion_startAnimation(void*, double, const void*, const void*);
extern "C" void RenderLayerModelObjectScion_animationPaused(void*, double, const void*);
extern "C" void RenderLayerModelObjectScion_animationFinished(void*, const void*);
extern "C" void RenderLayerModelObjectScion_transformRelatedPropertyDidChange(void*);

bool RenderLayerModelObjectScion::startAnimation(double timeOffset, const Animation& animation, const BlendingKeyframes& keyframes)
{
    return RenderLayerModelObjectScion_startAnimation(m_handle, timeOffset, &animation, &keyframes);
}

void RenderLayerModelObjectScion::animationPaused(double timeOffset, const String& name)
{
    RenderLayerModelObjectScion_animationPaused(m_handle, timeOffset, &name);
}

void RenderLayerModelObjectScion::animationFinished(const String& name)
{
    RenderLayerModelObjectScion_animationFinished(m_handle, &name);
}

void RenderLayerModelObjectScion::transformRelatedPropertyDidChange()
{
    RenderLayerModelObjectScion_transformRelatedPropertyDidChange(m_handle);
}

Element& RenderListItemScion::element() const
{
    return *RenderElementScion(m_handle).element();
}

HTMLFrameOwnerElement& RenderWidgetScion::frameOwnerElement() const
{
    return downcast<HTMLFrameOwnerElement>(*RenderElementScion(m_handle).element());
}

extern "C" uint64_t RenderGridScion_positionCount(const void*, bool isForColumns);
extern "C" void RenderGridScion_positions(const void*, bool isForColumns, int32_t*);
extern "C" uint64_t RenderGridScion_trackSizesForComputedStyle(const void*, bool isForColumns, int32_t*);
extern "C" uint8_t RenderViewScion_chooseInterpolationQuality(void*, void*, void*, void*, const void*, int32_t, int32_t);

static Vector<LayoutUnit> layoutUnitsFromRaw(std::span<const int32_t> raw)
{
    return WTF::map(raw, [](int32_t value) { return LayoutUnit::fromRawValue(value); });
}

const Vector<LayoutUnit>& RenderGridScion::positions(GridTrackSizingDirection direction) const
{
    const bool isForColumns = direction == GridTrackSizingDirection::ForColumns;
    Vector<int32_t> raw(RenderGridScion_positionCount(m_handle, isForColumns));
    RenderGridScion_positions(m_handle, isForColumns, raw.data());
    auto& positions = isForColumns ? m_columnPositions : m_rowPositions;
    positions = layoutUnitsFromRaw(raw.span());
    return positions;
}

Vector<LayoutUnit> RenderGridScion::trackSizesForComputedStyle(GridTrackSizingDirection direction) const
{
    const bool isForColumns = direction == GridTrackSizingDirection::ForColumns;
    // There are always fewer tracks than positions.
    Vector<int32_t> raw(RenderGridScion_positionCount(m_handle, isForColumns));
    raw.shrink(RenderGridScion_trackSizesForComputedStyle(m_handle, isForColumns, raw.data()));
    return layoutUnitsFromRaw(raw.span());
}

InterpolationQuality RenderViewScion::chooseInterpolationQuality(GraphicsContext& context, RenderBoxModelObject& object, Image& image, const void* layer, const LayoutSize& size)
{
    // Swift adopts the image.
    return static_cast<InterpolationQuality>(RenderViewScion_chooseInterpolationQuality(m_handle, &context, &object, &Ref { image }.leakRef(), layer, size.width().rawValue(), size.height().rawValue()));
}

extern "C" void* RenderImageScion_cachedImage(const void*);
extern "C" bool RenderObjectScion_isRenderProgress(const void*);
extern "C" void RenderTableScion_forceSectionsRecalc(void*);
extern "C" void RenderTableSectionScion_setNeedsCellRecalc(void*);
extern "C" void RenderTableSectionScion_paint(void*, void*, LayoutPointRaw);
extern "C" void RenderBlockFlowScion_markAllDescendantsWithFloatsForLayout(void*, void*, bool);
extern "C" FloatRectRaw RenderBoxModelObjectScion_constrainingRectForStickyPosition(const void*);
extern "C" int32_t RenderBoxModelObjectScion_verticalBorderAndPaddingExtent(const void*);

CachedImage* RenderImageScion::cachedImage() const
{
    return static_cast<CachedImage*>(RenderImageScion_cachedImage(m_handle));
}

bool RenderObjectScion::isRenderProgress() const
{
    return RenderObjectScion_isRenderProgress(m_handle);
}

extern "C" LayoutRectRaw RenderTableScion_overflowClipRect(const void*, LayoutPointRaw, void*, bool, uint16_t);

LayoutRect RenderTableScion::overflowClipRect(const LayoutPoint& location, RenderFragmentContainer* fragment, OverlayScrollbarSizeRelevancy relevancy, PaintPhase phase) const
{
    return convertLayoutRectRaw(RenderTableScion_overflowClipRect(m_handle, convertLayoutPoint(location), fragment, relevancy == WebCore::OverlayScrollbarSizeRelevancy::IncludeOverlayScrollbarSize, static_cast<uint16_t>(phase)));
}

extern "C" LayoutRectRaw RenderTableScion_overflowClipRectForChildLayers(const void*, LayoutPointRaw, void*, bool);

LayoutRect RenderTableScion::overflowClipRectForChildLayers(const LayoutPoint& location, RenderFragmentContainer* fragment, OverlayScrollbarSizeRelevancy relevancy) const
{
    return convertLayoutRectRaw(RenderTableScion_overflowClipRectForChildLayers(m_handle, convertLayoutPoint(location), fragment, relevancy == WebCore::OverlayScrollbarSizeRelevancy::IncludeOverlayScrollbarSize));
}

void RenderTableScion::forceSectionsRecalc()
{
    RenderTableScion_forceSectionsRecalc(m_handle);
}

extern "C" RepaintRectsRaw RenderTableRowScion_rectsForRepaintingAfterLayout(const void*, void*, bool);

RenderObject::RepaintRects RenderTableRowScion::rectsForRepaintingAfterLayout(const RenderLayerModelObject* repaintContainer, RepaintOutlineBounds repaintOutlineBounds) const
{
    return convertRepaintRectsRaw(
        RenderTableRowScion_rectsForRepaintingAfterLayout(
            m_handle, const_cast<RenderLayerModelObject*>(repaintContainer), repaintOutlineBounds == RepaintOutlineBounds::Yes));
}

extern "C" RepaintRectsRaw LegacyRenderSVGRootScion_rectsForRepaintingAfterLayout(const void*, void*, bool);

RenderObject::RepaintRects LegacyRenderSVGRootScion::rectsForRepaintingAfterLayout(const RenderLayerModelObject* repaintContainer, RepaintOutlineBounds repaintOutlineBounds) const
{
    return convertRepaintRectsRaw(
        LegacyRenderSVGRootScion_rectsForRepaintingAfterLayout(
            m_handle, const_cast<RenderLayerModelObject*>(repaintContainer), repaintOutlineBounds == RepaintOutlineBounds::Yes));
}

extern "C" OptionalRepaintRectsRaw RenderTableCellScion_computeVisibleRectsInContainer(const void*, RepaintRectsRaw, const void*, VisibleRectContextRaw);

std::optional<RenderObject::RepaintRects> RenderTableCellScion::computeVisibleRectsInContainer(const RenderObject::RepaintRects& rects, const RenderLayerModelObject* container, RenderObject::VisibleRectContext context) const
{
    if (container && !container->scion()) {
        ASSERT_NOT_REACHED();
    }
    const auto raw = RenderTableCellScion_computeVisibleRectsInContainer(m_handle, convertRepaintRects(rects), container ? container->scion() : nullptr, convertVisibleRectContext(context));
    if (!raw.is_valid) {
        return {};
    }
    return convertRepaintRectsRaw(raw.rects);
}

void RenderTableSectionScion::setNeedsCellRecalc()
{
    RenderTableSectionScion_setNeedsCellRecalc(m_handle);
}

void RenderTableSectionScion::paint(PaintInfo& paintInfo, const LayoutPoint& paintOffset)
{
    RenderTableSectionScion_paint(m_handle, &paintInfo, convertLayoutPoint(paintOffset));
}

void RenderBlockFlowScion::markAllDescendantsWithFloatsForLayout(RenderBox* floatToRemove, bool inLayout)
{
    RenderBlockFlowScion_markAllDescendantsWithFloatsForLayout(m_handle, floatToRemove, inLayout);
}

void RenderBlockFlowScion::repaintOverhangingFloats(bool paintAllDescendants)
{
    RenderBoxScion(m_handle).repaintOverhangingFloats(paintAllDescendants);
}

FloatRect RenderBoxModelObjectScion::constrainingRectForStickyPosition() const
{
    return toFloatRect(RenderBoxModelObjectScion_constrainingRectForStickyPosition(m_handle));
}

LayoutUnit RenderBoxModelObjectScion::verticalBorderAndPaddingExtent() const
{
    return LayoutUnit::fromRawValue(RenderBoxModelObjectScion_verticalBorderAndPaddingExtent(m_handle));
}

extern "C" bool RenderButtonScion_canHaveGeneratedChildren(const void*);

bool RenderButtonScion::canHaveGeneratedChildren() const
{
    return RenderButtonScion_canHaveGeneratedChildren(m_handle);
}

extern "C" VisiblePositionRaw RenderObjectScion_positionForPointInFragment(void*, LayoutPointRaw, bool, void*);
extern "C" void RenderGridScion_layoutBlock(void*, bool);
extern "C" void* RenderTextFragmentScion_blockForAccompanyingFirstLetter(void*);
extern "C" bool RenderListItemScion_isInReversedOrderedList(const void*);
extern "C" void RenderTableCellScion_scrollbarsChanged(void*, bool, bool);
extern "C" void RenderTableColScion_updateFromElement(void*);
extern "C" void RenderFragmentedFlowScion_addFragmentsOverflowFromChild(void*, void*, void*, int32_t, int32_t);

static VisiblePosition positionForPointInFragment(void* handle, const LayoutPoint& point, HitTestSource source, const RenderFragmentContainer* fragment)
{
    auto raw = RenderObjectScion_positionForPointInFragment(handle, convertLayoutPoint(point), static_cast<bool>(source), fragment ? fragment->scion() : nullptr);
    return { positionFromRaw(raw.deepPosition), static_cast<Affinity>(raw.affinity) };
}

VisiblePosition RenderReplacedScion::positionForPoint(const LayoutPoint& point, HitTestSource source, const RenderFragmentContainer* fragment)
{
    return positionForPointInFragment(m_handle, point, source, fragment);
}

VisiblePosition RenderInlineScion::positionForPoint(const LayoutPoint& point, HitTestSource source, const RenderFragmentContainer* fragment)
{
    return positionForPointInFragment(m_handle, point, source, fragment);
}

void RenderGridScion::layoutBlock(bool relayoutChildren)
{
    RenderGridScion_layoutBlock(m_handle, relayoutChildren);
}

RenderBlock* RenderTextFragmentScion::blockForAccompanyingFirstLetter()
{
    return static_cast<RenderBlock*>(RenderTextFragmentScion_blockForAccompanyingFirstLetter(m_handle));
}

bool RenderListItemScion::isInReversedOrderedList() const
{
    return RenderListItemScion_isInReversedOrderedList(m_handle);
}

void RenderTableCellScion::scrollbarsChanged(bool horizontalScrollbarChanged, bool verticalScrollbarChanged)
{
    RenderTableCellScion_scrollbarsChanged(m_handle, horizontalScrollbarChanged, verticalScrollbarChanged);
}

void RenderTableColScion::updateFromElement()
{
    RenderTableColScion_updateFromElement(m_handle);
}

void RenderFragmentedFlowScion::addFragmentsOverflowFromChild(const RenderBox& box, const RenderBox& child, const LayoutSize& delta)
{
    RenderFragmentedFlowScion_addFragmentsOverflowFromChild(m_handle, &const_cast<RenderBox&>(box), &const_cast<RenderBox&>(child), delta.width().rawValue(), delta.height().rawValue());
}

extern "C" int32_t RenderTableColScion_offsetLeft(const void*);
extern "C" int32_t RenderTableColScion_offsetTop(const void*);
extern "C" int32_t RenderTableColScion_offsetWidth(const void*);
extern "C" int32_t RenderTableColScion_offsetHeight(const void*);

LayoutUnit RenderTableColScion::offsetLeft() const
{
    return LayoutUnit::fromRawValue(RenderTableColScion_offsetLeft(m_handle));
}

LayoutUnit RenderTableColScion::offsetTop() const
{
    return LayoutUnit::fromRawValue(RenderTableColScion_offsetTop(m_handle));
}

LayoutUnit RenderTableColScion::offsetWidth() const
{
    return LayoutUnit::fromRawValue(RenderTableColScion_offsetWidth(m_handle));
}

LayoutUnit RenderTableColScion::offsetHeight() const
{
    return LayoutUnit::fromRawValue(RenderTableColScion_offsetHeight(m_handle));
}

extern "C" void* RenderWidgetScion_remoteFrame(const void*);
extern "C" void RenderListItemScion_updateValue(void*);
extern "C" void* RenderMultiColumnFlowScion_physicalTranslationFromFlowToFragment(const void*, LayoutPointRaw*);

RemoteFrame* RenderWidgetScion::remoteFrame() const
{
    return static_cast<RemoteFrame*>(RenderWidgetScion_remoteFrame(m_handle));
}

void RenderListItemScion::updateValue()
{
    RenderListItemScion_updateValue(m_handle);
}

RenderFragmentContainer* RenderMultiColumnFlowScion::physicalTranslationFromFlowToFragment(LayoutPoint& physicalPoint) const
{
    auto physicalPointRaw = convertLayoutPoint(physicalPoint);
    auto* fragment = static_cast<RenderFragmentContainer*>(RenderMultiColumnFlowScion_physicalTranslationFromFlowToFragment(m_handle, &physicalPointRaw));
    physicalPoint = convertLayoutPoint(physicalPointRaw);
    return fragment;
}

}
