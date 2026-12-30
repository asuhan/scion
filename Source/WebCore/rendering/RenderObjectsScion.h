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

#pragma once

#include "LayoutUnit.h"
#include "RenderBlock.h"
#include "RenderBox.h"
#include "RenderElement.h"
#include "RenderObject.h"
#include "RenderStyle.h"
#include "RenderText.h"
#include "ScrollTypes.h"

extern "C" void* RenderViewScion_create(void*, const void*);

extern "C" void* RenderBlockFlowScion_create(uint8_t, void*, const void*, uint8_t);

extern "C" void* RenderBlockFlowScion_createFromDocument(uint8_t, void*, const void*, uint8_t);

extern "C" void* RenderTextScion_create(uint8_t, void*, const void*);
extern "C" void* RenderTextScion_createAnonymous(void*, const void*);

extern "C" void* RenderInlineScion_create(uint8_t, void*, const void*);

extern "C" void* RenderInlineScion_createFromDocument(uint8_t, void*, const void*);

extern "C" void* RenderLineBreakScion_create(bool, void*, const void*);

extern "C" void* RenderIFrameScion_create(void*, const void*);

extern "C" void* RenderHTMLCanvasScion_create(void*, const void*);

extern "C" void* RenderFlexibleBoxScion_create(void*, const void*);
extern "C" void* RenderGridScion_create(void*, const void*);
extern "C" void* RenderDeprecatedFlexibleBoxScion_create(void*, const void*);

extern "C" void* RenderButtonScion_create(void*, const void*);
extern "C" void* RenderMenuListScion_create(void*, const void*);

extern "C" void* LegacyRenderSVGRootScion_create(void*, const void*);

extern "C" void* RenderTextControlSingleLineScion_create(void*, const void*);

extern "C" void* RenderTextControlMultiLineScion_create(void*, const void*);

extern "C" void* RenderTextControlInnerBlockScion_create(void*, const void*);

extern "C" void* RenderTextControlInnerContainerScion_create(void*, const void*);

extern "C" void* RenderFileUploadControlScion_create(void*, const void*);

extern "C" void* RenderListItemScion_create(void*, const void*);

extern "C" void* RenderTableScion_create(void*, const void*);

extern "C" void* RenderTableScion_createFromDocument(void*, const void*);

extern "C" void* RenderTableSectionScion_create(void*, const void*);

extern "C" void* RenderTableSectionScion_createFromDocument(void*, const void*);

extern "C" void* RenderTableRowScion_create(void*, const void*);

extern "C" void* RenderTableRowScion_createFromDocument(void*, const void*);

extern "C" void* RenderTableCellScion_create(void*, const void*);

extern "C" void* RenderTableCellScion_createFromDocument(void*, const void*);

extern "C" void* RenderTableColScion_create(void*, const void*);

extern "C" void* RenderTableColScion_createFromDocument(void*, const void*);

extern "C" void* RenderTableCaptionScion_create(void*, const void*);

extern "C" void* RenderMultiColumnFlowScion_create(void*, const void*);

extern "C" void* RenderMultiColumnSetScion_create(void*, const void*);
extern "C" void* RenderMultiColumnSpannerPlaceholderScion_create(void*, void*, const void*);

extern "C" void* RenderListMarkerScion_create(void*, const void*);

extern "C" void* RenderCombineTextScion_create(void*, const void*);

extern "C" void* RenderTextFragmentScion_create(void*, const void*, int32_t, int32_t);

extern "C" void* RenderTextFragmentScion_createFromDocument(void*, const void*, int32_t, int32_t);

extern "C" void* RenderTextFragmentScion_createFromContentString(void*, const void*);
extern "C" void* RenderQuoteScion_create(void*, const void*, uint8_t);
extern "C" void* RenderCounterScion_create(void*);
extern "C" void* RenderDetailsMarkerScion_create(void*, const void*);
extern "C" void* RenderImageScion_create(void*, const void*, float);

namespace WebCore {

class RemoteFrame;
class HTMLAreaElement;
class HitTestLocation;
class HitTestRequest;
class HitTestResult;
class RenderCounter;
class RenderFragmentContainer;
class AffineTransform;
class CachedResource;
class RenderImageResource;
struct ImageOrientation;
class RenderLayer;
class RenderLayerCompositor;
class RenderLayerModelObject;
class RenderTableSection;
class RenderTableCol;
class RenderTableRow;
class RenderTableCell;
class RenderListItem;
class RenderListMarker;
class RenderMultiColumnFlow;
class RenderMultiColumnSet;
class RenderMultiColumnSpannerPlaceholder;
class RenderObject;
class RenderSelection;
class RenderTextFragment;
class Widget;

namespace Layout {
class InitialContainingBlock;
class InlineTextBox;
class LayoutState;
}

namespace LayoutIntegration {
class LineLayout;
}

namespace Style {
class PseudoElementRequest;
}

// HitTestResult::innerTextIfTruncated, ported to Swift for Scion renderers.
String innerTextIfTruncatedScion(const HitTestResult&, TextDirection&);

class RenderObjectScion final {
public:
    bool isBlockLevelBox() const;
    RenderObjectScion(void* handle)
        : m_handle(handle)
    {
    }

    // Destroyed with the C++ renderer, where upstream revokes weak pointers to it; tells the Swift
    // renderer, whose references to other renderers are strong.
    ~RenderObjectScion();

    bool isRenderMultiColumnSet() const;

    bool isRenderFragmentContainer() const;

    Layout::Box* layoutBox();

    void setLayoutBox(Layout::Box&);

    void clearLayoutBox();

    RenderElement* parent() const;

    RenderObject* previousSibling() const;

    RenderObject* nextSibling() const;

    RenderObject* firstChildSlow() const;

    RenderObject* lastChildSlow() const;

    int caretMaxOffset() const;
    int previousOffset(int) const;

    int previousOffsetForBackwardDeletion(int) const;

    int nextOffset(int) const;

    bool usesBoundaryCaching() const;
    void imageChanged(CachedImage*, const IntRect*);

    RenderObject* previousInPreOrder() const;

    RenderObject* previousInPreOrder(const RenderObject* stayWithin) const;

    RenderObject* nextInPreOrder() const;

    RenderObject* nextInPreOrder(const RenderObject*) const;

    RenderObject* nextInPreOrderAfterChildren() const;

    RenderElement* firstNonAnonymousAncestor() const;

    RenderLayer* enclosingLayer() const;

    bool useDarkAppearance() const;

    RenderFragmentedFlow* enclosingFragmentedFlow() const;

    bool canHaveGeneratedChildren() const;

    bool isPseudoElement() const;

    bool isRenderElement() const;

    bool isRenderReplaced() const;

    bool isRenderBoxModelObject() const;

    bool isRenderBlock() const;

    bool isRenderBlockFlow() const;

    bool isRenderInline() const;

    bool isRenderLayerModelObject() const;

    bool isRenderQuote() const;

    bool isRenderDetailsMarker() const;

    bool isRenderEmbeddedObject() const;

    bool isFieldset() const;

    bool isRenderFileUploadControl() const;

    bool isRenderFrameSet() const;

    bool isRenderListBox() const;

    bool isRenderListItem() const;

    bool isRenderListMarker() const;

    bool isRenderMedia() const;

    bool isRenderMenuList() const;

    bool isRenderMeter() const;

    bool isRenderButton() const;

    bool isRenderIFrame() const;

    bool isRenderImage() const;

    bool isRenderTextFragment() const;

    bool isRenderReplica() const;

    bool isRenderTable() const;

    bool isRenderTableCell() const;

    bool isRenderTableCol() const;

    bool isRenderTableCaption() const;

    bool isRenderTableSection() const;

    bool isRenderTextControl() const;

    bool isRenderSVGShape() const;

    bool isLegacyRenderSVGResourceFilterPrimitive() const;

    bool isRenderTextControlMultiLine() const;

    bool isRenderTextControlSingleLine() const;

    bool isRenderSearchField() const;

    bool isRenderTextControlInnerBlock() const;

    bool isRenderVideo() const;

    bool isRenderViewTransitionCapture() const;

    bool isRenderWidget() const;

    bool isRenderHTMLCanvas() const;

    bool isRenderGrid() const;

    bool isRenderMultiColumnFlow() const;

    bool isRenderMultiColumnSpannerPlaceholder() const;

    bool isRenderScrollbarPart() const;

    bool isDocumentElementRenderer() const;

    bool isBody() const;

    bool isHR() const;

    bool beingDestroyed() const;
    bool hasRareData() const;

    bool isAnonymousForPercentageResolution() const;

    bool isRenderTextOrLineBreak() const;

    void setIsExcludedFromNormalLayout(bool);

    bool isLegend() const;

    bool isHTMLMarquee() const;

    bool isTablePart() const;

    bool isAfterContent() const;

    bool everHadLayout() const;

    bool childrenInline() const;

    void setChildrenInline(bool b);

    RenderObject::FragmentedFlowState fragmentedFlowState() const;

    void setFragmentedFlowState(RenderObject::FragmentedFlowState);
    void setFragmentedFlowStateIncludingDescendants(RenderObject::FragmentedFlowState, RenderObject::SkipDescendentFragmentedFlow);

    void setHasOutlineAutoAncestor(bool);

    bool isRenderMathMLFenced() const;

    bool isRenderSVGModelObject() const;

    bool isLegacyRenderSVGRoot() const;
    bool isRenderSVGBlock() const;

    bool isRenderSVGRoot() const;

    bool isRenderSVGContainer() const;

    bool isLegacyRenderSVGContainer() const;

    bool isRenderSVGViewportContainer() const;

    bool isRenderSVGGradientStop() const;

    bool isLegacyRenderSVGHiddenContainer() const;

    bool isRenderSVGHiddenContainer() const;

    bool isLegacyRenderSVGShape() const;

    bool isRenderSVGText() const;

    bool isRenderSVGInline() const;

    bool isRenderSVGInlineText() const;

    bool isLegacyRenderSVGImage() const;

    bool isLegacyRenderSVGForeignObject() const;

    bool isLegacyRenderSVGResourceContainer() const;

    bool isRenderOrLegacyRenderSVGRoot() const;

    bool isRenderOrLegacyRenderSVGModelObject() const;

    bool isSVGLayerAwareRenderer() const;

    bool isSVGRenderer() const;

    void invalidateCachedBoundaries();

    bool hasIntrinsicAspectRatio() const;

    bool isAnonymous() const;

    bool isAnonymousBlock() const;

    bool isFloating() const;

    bool isPositioned() const;

    bool isInFlowPositioned() const;

    bool isOutOfFlowPositioned() const;

    bool isFixedPositioned() const;
    bool isAbsolutelyPositioned() const;

    bool isRelativelyPositioned() const;

    bool isStickilyPositioned() const;

    bool shouldUsePositionedClipping() const;

    bool isRenderText() const;

    bool isRenderLineBreak() const;
    bool isLineBreakOpportunity() const;

    bool isBR() const;

    bool isRenderBox() const;

    bool isRenderTableRow() const;

    bool isRenderView() const;

    bool isInline() const;

    bool isReplacedOrInlineBlock() const;
    bool isAtomicInlineLevelBox() const;

    bool isHorizontalWritingMode() const;

    bool hasReflection() const;

    bool isRenderFragmentedFlow() const;

    bool hasOutlineAutoAncestor() const;

    bool isExcludedFromNormalLayout() const;

    bool isExcludedAndPlacedInBorder() const;

    bool hasLayer() const;

    bool hasVisibleBoxDecorations() const;

    bool needsLayout() const;

    bool selfNeedsLayout() const;

    bool needsPositionedMovementLayout() const;

    bool posChildNeedsLayout() const;

    bool needsSimplifiedNormalFlowLayout() const;

    bool needsSimplifiedNormalFlowLayoutOnly() const;

    bool normalChildNeedsLayout() const;

    bool preferredLogicalWidthsDirty() const;

    bool isSelectionBorder() const;

    bool hasNonVisibleOverflow() const;

    bool hasPotentiallyScrollableOverflow() const;

    bool hasTransformRelatedProperty() const;

    bool isTransformed() const;

    bool hasTransformOrPerspective() const;

    bool capturedInViewTransition() const;

    bool effectiveCapturedInViewTransition() const;

    RenderView& view() const;

    bool isRooted() const;

    Node* node() const;

    Node* generatingNode() const;

    OptionSet<StyleColorOptions> styleColorOptions() const;

    Node* nonPseudoNode() const;

    Document& document() const;

    Ref<Document> protectedDocument() const;

    LocalFrame& frame();

    Page& page() const;

    Settings& settings() const;

    RenderElement* container() const;

    RenderBoxModelObject* offsetParent() const;

    RenderElement* markContainingBlocksForLayout(RenderElement* layoutRoot = nullptr);

    void setNeedsLayout(MarkingBehavior = MarkContainingBlockChain);

    void clearNeedsLayout(RenderObject::HadSkippedLayout = RenderObject::HadSkippedLayout::No);

    void setPreferredLogicalWidthsDirty(bool, MarkingBehavior = MarkContainingBlockChain);

    void setNeedsLayoutAndPrefWidthsRecalc();

    void invalidateBackgroundObscurationStatus();

    bool isComposited() const;

    bool hitTest(const HitTestRequest&, HitTestResult&, const HitTestLocation& locationInContainer, const LayoutPoint& accumulatedOffset, HitTestFilter = HitTestAll);

    RenderBlock* containingBlock() const;

    FloatPoint localToAbsolute(const FloatPoint&, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    FloatQuad localToAbsoluteQuad(const FloatQuad&, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    FloatPoint absoluteToLocal(const FloatPoint&, OptionSet<MapCoordinatesMode>) const;

    FloatQuad absoluteToLocalQuad(const FloatQuad&, OptionSet<MapCoordinatesMode>) const;

    const RenderStyle& style() const;

    const RenderStyle& firstLineStyle() const;

    const RenderStyle& outlineStyleForRepaint() const;

    RenderObject::RepaintContainerStatus containerForRepaint() const;

    void repaintUsingContainer(SingleThreadWeakPtr<const RenderLayerModelObject>&& repaintContainer, const LayoutRect&, bool shouldClipToLayer = true) const;

    void repaint(RenderObject::ForceRepaint = RenderObject::ForceRepaint::No) const;

    void repaintRectangle(const LayoutRect&, bool) const;

    LayoutRect clippedOverflowRectForRepaint(const RenderLayerModelObject*) const;

    LayoutRect absoluteClippedOverflowRectForRepaint() const;

    LayoutRect clippedOverflowRect(const RenderLayerModelObject* repaintContainer, RenderObject::VisibleRectContext) const;

    IntRect absoluteBoundingBoxRect(bool useTransforms, bool* wasFixed) const;

    RenderObject* previousInFlowSibling() const;

    RenderObject* nextInFlowSibling() const;

    std::optional<RenderObject::RepaintRects> computeVisibleRectsInContainer(const RenderObject::RepaintRects&, const RenderLayerModelObject* container, RenderObject::VisibleRectContext) const;

    RenderObject::RepaintRects computeRects(const RenderObject::RepaintRects&, const RenderLayerModelObject* repaintContainer, RenderObject::VisibleRectContext) const;

    LayoutRect computeRectForRepaint(const LayoutRect&, const RenderLayerModelObject* repaintContainer) const;

    void mapLocalToContainer(const RenderLayerModelObject* repaintContainer, TransformState&, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    bool canUpdateSelectionOnRootLineBoxes() const;

    FloatQuad localToContainerQuad(const FloatQuad&, const RenderLayerModelObject* container, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    FloatPoint localToContainerPoint(const FloatPoint&, const RenderLayerModelObject* container, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    RenderObject* childAt(unsigned index) const;

    RenderObject* firstLeafChild() const;

    RenderObject* lastLeafChild() const;

    void setSelectionStateIfNeeded(RenderObject::HighlightState);
    bool isDescendantOf(const RenderObject*) const;

    RenderObject::RepaintRects rectsForRepaintingAfterLayout(const RenderLayerModelObject*, RepaintOutlineBounds) const;

    bool isFloatingOrOutOfFlowPositioned() const;

    bool isInFlow() const;

    RenderObject::HighlightState selectionState() const;

    void setSelectionState(RenderObject::HighlightState);

    bool renderTreeBeingDestroyed() const;

    void destroy();

    bool isRenderDeprecatedFlexibleBox() const;

    bool isRenderFlexibleBox() const;

    bool isFlexibleBoxIncludingDeprecated() const;

    bool isRenderCombineText() const;

    void insertedIntoTree();

    void willBeRemovedFromTree();

    void resetFragmentedFlowStateOnRemoval();

    void initializeFragmentedFlowStateOnInsertion();

    String debugDescription() const;

    bool isSkippedContent() const;

    bool isSkippedContentRoot() const;
    LayoutSize offsetFromAncestorContainer(const RenderElement&) const;

    bool isSkippedContentForLayout() const;

    PointerEvents usedPointerEvents() const;

    void setPreviousSibling(RenderObject*);

    void setNextSibling(RenderObject*);

    void setParent(RenderElement*);

    void setNormalChildNeedsLayoutBit(bool b);

    void setPosChildNeedsLayoutBit(bool b);

    void setNeedsSimplifiedNormalFlowLayoutBit(bool b);

    bool isSetNeedsLayoutForbidden() const;

#if ASSERT_ENABLED
    void setNeedsLayoutIsForbidden(bool flag) const;
#endif

    void* handle() const { return m_handle; }

    RenderBox& enclosingBox() const;

    RenderBox* enclosingScrollableContainer() const;

    std::optional<bool> wasSkippedDuringLastLayoutDueToContentVisibility() const;

    bool shouldUseTransformFromContainer(const RenderObject* containerObject) const;

    bool isBeforeContent() const;

    bool isBeforeOrAfterContent() const;

    void getTransformFromContainer(const LayoutSize& offsetInContainer, TransformationMatrix&) const;

    bool isRenderProgress() const;

private:
    void* m_handle;
};

class RenderElementScion final {
public:
    Overflow effectiveOverflowBlockDirection() const;
    Overflow effectiveOverflowInlineDirection() const;
    RenderElementScion(void* handle)
        : m_handle(handle)
    {
    }

    bool isFirstLetter() const;

    void setIsContinuation();

    void setIsFirstLetter();

    Element* generatingElement() const;

    ImageOrientation imageOrientation() const;

    void didRemoveCachedImageClient(CachedImage&);

    bool hasCounterNodeMap() const;
    void setHasCounterNodeMap(bool);

    const RenderStyle& style() const;

    const RenderStyle& firstLineStyle() const;

    RenderStyle& mutableStyle();

    void initializeStyle();

    void paintAsInlineBlock(PaintInfo&, const LayoutPoint& childPoint);
    void setStyle(RenderStyle&&, StyleDifference minimalStyleDifference);

    RenderStyle* getUncachedPseudoStyle(const Style::PseudoElementRequest&, const RenderStyle*, const RenderStyle*) const;

    Element* element() const;

    RefPtr<Element> protectedElement() const;

    RenderObject* firstChild() const;

    RenderObject* lastChild() const;

    Layout::ElementBox* layoutBox();

    const Layout::Box* layoutBox() const;

    bool canContainFixedPositionObjects() const;

    bool canContainAbsolutelyPositionedObjects() const;

    bool shouldApplyLayoutContainment() const;

    bool shouldApplySizeContainment() const;

    bool shouldApplyStyleContainment() const;

    bool shouldApplyPaintContainment() const;

    const RenderStyle* spellingErrorPseudoStyle() const;

    const RenderStyle* grammarErrorPseudoStyle() const;

    void didAttachChild(RenderObject&);

    void removeLayers();

    void setChildNeedsLayout(MarkingBehavior = MarkContainingBlockChain);

    void setOutOfFlowChildNeedsStaticPositionLayout();

    bool shouldApplyLayoutOrPaintContainment() const;

    void setNeedsSimplifiedNormalFlowLayout();

    void layoutIfNeeded();

    bool repaintAfterLayoutIfNeeded(SingleThreadWeakPtr<const RenderLayerModelObject>&&, RequiresFullRepaint, const RenderObject::RepaintRects&, const RenderObject::RepaintRects&);

    bool createsGroup() const;

    bool isTransparent() const;

    float opacity() const;

    bool visibleToHitTesting(const std::optional<HitTestRequest>& = std::nullopt) const;

    bool hasBackground() const;

    bool hasMask() const;

    bool hasClip() const;

    bool hasClipOrNonVisibleOverflow() const;

    bool hasClipPath() const;

    bool isViewTransitionRoot() const;

    bool requiresRenderingConsolidationForViewTransition() const;

    bool hasOutline() const;

    bool hasSelfPaintingLayer() const;

    bool checkForRepaintDuringLayout() const;

    WebCore::MarginRect absoluteAnchorRectWithScrollMargin(bool* insideFixed) const;

    bool hasFilter() const;

    bool hasBackdropFilter() const;

    bool hasBlendMode() const;

    bool hasContinuationChainNode() const;

    bool isContinuation() const;

    void attachRendererInternal(RenderObject* child, RenderObject* beforeChild);

    RenderPtr<RenderObject> detachRendererInternal(RenderObject&);

    FloatRect transformReferenceBoxRect(const RenderStyle&) const;

    SingleThreadWeakPtr<RenderBlockFlow> backdropRenderer() const;

    Overflow effectiveOverflowX() const;

    Overflow effectiveOverflowY() const;

    bool isWritingModeRoot() const;

    bool createsNewFormattingContext() const;

    bool hasCachedSVGResource() const;

    void insertedIntoTree();

    void willBeRemovedFromTree();

    bool renderBlockHasRareData() const;

    bool didVisitSinceLayout(RenderElement::LayoutIdentifier) const;

    RenderObject* firstChildSlow() const;

    void setFirstChild(RenderObject*);

    void setLastChild(RenderObject*);

    void* handle() const { return m_handle; }

    bool hasEligibleContainmentForSizeQuery() const;

    RenderLayer* layerParent() const;

    RenderLayer* layerNextSibling(RenderLayer& parentLayer) const;

    void moveLayers(RenderLayer& newParent);

    bool isVisibleInViewport() const;
    VisibleInViewportState imageFrameAvailable(CachedImage&, ImageAnimatingState, const IntRect*);
    VisibleInViewportState imageVisibleInViewport(const Document&) const;
    void notifyFinished(CachedResource&);
    void scheduleRenderingUpdateForImage();
    bool allowsAnimation() const;

    bool hasPausedImageAnimations() const;

    bool isFlexItemIncludingDeprecated() const;

    void resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(RenderFragmentedFlow*);

private:
    void* m_handle;
};

class RenderTextScion final {
public:
    RenderTextScion(void* handle)
        : m_handle(handle)
    {
    }

    void setSelectionState(RenderObject::HighlightState);

    unsigned countRenderedCharacterOffsetsUntil(unsigned offset) const;

    unsigned length() const;

    UChar characterAt(unsigned) const;

    Layout::InlineTextBox* layoutBox() const;

    void absoluteQuads(Vector<FloatQuad>&, bool* wasFixed) const;

    Position positionForPoint(const LayoutPoint&, HitTestSource);
    VisiblePosition positionForPoint(const LayoutPoint&, HitTestSource, const RenderFragmentContainer*);

    Vector<FloatQuad> absoluteQuadsForRange(unsigned startOffset, unsigned endOffset, OptionSet<RenderObject::BoundingRectBehavior>, bool* wasFixed) const;

    LayoutRect collectSelectionGeometriesForLineBoxes(const RenderLayerModelObject* repaintContainer, bool clipToVisibleContent, Vector<FloatQuad>*) const;

    Text* textNode() const;

    const RenderStyle& style() const;

    const RenderStyle& firstLineStyle() const;

    const RenderStyle* spellingErrorPseudoStyle() const;

    const RenderStyle* grammarErrorPseudoStyle() const;

    const String& text() const;

    String originalText() const;

    String textWithoutConvertingBackslashToYenSymbol() const;

    IntRect linesBoundingBox() const;

    void setTextWithOffset(const String&, unsigned offset, bool force = false);
    void setText(const String&, bool force);

    bool hasRenderedText() const;

    bool needsVisualReordering() const;

    void setNeedsVisualReordering();

    bool canUseSimpleFontCodePath() const;

    bool containsOnlyCollapsibleWhitespace() const;

    RenderText::Widths trimmedPreferredWidths(float leadWidth, bool& stripFrontSpaces);

    void styleDidChange(StyleDifference, const RenderStyle*);

    RenderInline* inlineWrapperForDisplayContents();

    void setInlineWrapperForDisplayContents(RenderInline*);

    void resetMinMaxWidth();

    void removeAndDestroyLegacyTextBoxes();

    int previousOffset(int) const;

    int previousOffsetForBackwardDeletion(int) const;

    int nextOffset(int) const;

    void setCanUseSimplifiedTextMeasuring(bool);

    std::optional<bool> canUseSimplifiedTextMeasuring() const;

    void setHasPositionDependentContentWidth(bool);

    std::optional<bool> hasPositionDependentContentWidth() const;

    void setHasStrongDirectionalityContent(bool);

    std::optional<bool> hasStrongDirectionalityContent() const;

    void setWk(void*);

    void* handle() const { return m_handle; }

private:
    void* m_handle;
};

class RenderLayerModelObjectScion final {
public:
    RenderLayerModelObjectScion(void* handle)
        : m_handle(handle)
    {
    }

    void destroyLayer();

    bool hasSelfPaintingLayer() const;

    RenderLayer* layer() const;

    CheckedPtr<RenderLayer> checkedLayer() const;

    bool shouldPlaceVerticalScrollbarOnLeft() const;

    void* handle() const { return m_handle; }

    bool startAnimation(double timeOffset, const Animation&, const BlendingKeyframes&);
    void animationPaused(double timeOffset, const String& name);
    void animationFinished(const String& name);
    void transformRelatedPropertyDidChange();

private:
    void* m_handle;
};

class RenderBoxModelObjectScion final {
public:
    LayoutUnit marginLogicalHeight() const;
    LayoutUnit marginLogicalWidth() const;
    LayoutUnit borderAndPaddingLogicalLeft() const;
    LayoutUnit borderAndPaddingLogicalRight() const;
    RenderBoxModelObjectScion(void* handle)
        : m_handle(handle)
    {
    }

    RenderTextFragment* firstLetterRemainingText() const;

    RenderBoxModelObject* continuation() const;

    LayoutUnit borderEnd() const;

    LayoutUnit borderStart() const;

    LayoutUnit borderAfter() const;

    LayoutUnit borderBefore() const;

    LayoutUnit paddingEnd() const;

    LayoutUnit paddingStart() const;

    LayoutUnit paddingAfter() const;

    LayoutUnit paddingBefore() const;

    LayoutUnit paddingRight() const;

    LayoutUnit paddingLeft() const;

    LayoutUnit paddingBottom() const;

    LayoutUnit paddingTop() const;

    LayoutSize offsetForInFlowPosition() const;

    bool hasAcceleratedCompositing() const;

    LayoutUnit borderTop() const;

    LayoutUnit borderBottom() const;

    LayoutUnit borderLeft() const;

    LayoutUnit borderRight() const;

    LayoutUnit borderAndPaddingBefore() const;

    LayoutUnit borderAndPaddingAfter() const;

    LayoutUnit borderAndPaddingLogicalHeight() const;

    LayoutUnit borderAndPaddingLogicalWidth() const;

    LayoutUnit horizontalBorderAndPaddingExtent() const;

    // Dispatches virtually on the Swift wrapper, so one bridge serves every override.
    void setSelectionState(RenderObject::HighlightState);

    void setFirstLetterRemainingText(RenderTextFragment&);

    LayoutUnit verticalMarginExtent() const;

    LayoutUnit horizontalMarginExtent() const;

    LayoutUnit borderLogicalLeft() const;

    FloatRect constrainingRectForStickyPosition() const;
    LayoutUnit verticalBorderAndPaddingExtent() const;

private:
    void* m_handle;
};

class RenderBoxScion final {
public:
    RenderBoxScion(void* handle)
        : m_handle(handle)
    {
    }

    void removeFloatingOrPositionedChildFromBlockLists();

    bool shrinkToAvoidFloats() const;
    bool canBeProgramaticallyScrolled() const;

    bool hasTrimmedMargin(std::optional<MarginTrimType>) const;

    RenderBox* previousInFlowSiblingBox() const;

    RenderBox* previousSiblingBox() const;

    void absoluteQuads(Vector<FloatQuad>&, bool* wasFixed) const;

    bool requiresLayerWithScrollableArea() const;

    bool backgroundIsKnownToBeOpaqueInRect(const LayoutRect& localRect) const;

    LayoutUnit x() const;

    LayoutUnit y() const;

    LayoutUnit width() const;
    LayoutUnit logicalWidth() const;

    LayoutUnit height() const;

    void setXLayoutUnit(LayoutUnit x);

    void setYLayoutUnit(LayoutUnit y);

    LayoutUnit logicalTop() const;

    LayoutUnit logicalHeight() const;

    LayoutPoint location() const;

    LayoutPoint contentBoxLocation() const;

    FloatQuad absoluteContentQuad() const;

    LayoutSize locationOffset() const;

    LayoutSize size() const;

    LayoutRect frameRect() const;

    LayoutRect borderBoxRect() const;

    LayoutRect computedCSSContentBoxRect() const;

    RenderBox* firstChildBox() const;

    RenderBox* nextSiblingBox() const;

    RenderBox* nextInFlowSiblingBox() const;

    LayoutRect layoutOverflowRect() const;

    LayoutRect visualOverflowRect() const;

    void applyTransform(TransformationMatrix&, const RenderStyle&, const FloatRect&, OptionSet<RenderStyle::TransformOperationOption>) const;

    LayoutRect paddingBoxRect() const;

    LayoutRect paddingBoxRectIncludingScrollbar() const;
    LayoutRect contentBoxRect() const;

    LayoutUnit offsetWidth() const;

    LayoutUnit offsetHeight() const;

    LayoutUnit clientWidth() const;

    LayoutUnit clientHeight() const;

    LayoutUnit clientLogicalWidth() const;

    LayoutUnit clientLogicalHeight() const;

    void setMarginLeft(LayoutUnit);

    void setMarginRight(LayoutUnit);

    LayoutUnit marginBefore(const RenderStyle* overrideStyle = nullptr) const;

    LayoutUnit marginStart(const RenderStyle* overrideStyle = nullptr) const;
    LayoutUnit marginEnd(const RenderStyle* overrideStyle = nullptr) const;
    LayoutUnit marginLogicalLeft(const RenderStyle* overrideStyle = nullptr) const;
    bool isGridItem() const;
    bool isFlexItem() const;
    void setMarginStart(LayoutUnit, const RenderStyle* overrideStyle = nullptr);
    void setMarginEnd(LayoutUnit, const RenderStyle* overrideStyle = nullptr);

    void setMarginBefore(LayoutUnit value, const RenderStyle* overrideStyle = nullptr);

    void setMarginAfter(LayoutUnit value, const RenderStyle* overrideStyle = nullptr);

    bool hitTestClipPath(const HitTestLocation&, const LayoutPoint&) const;

    LayoutUnit minPreferredLogicalWidth() const;

    LayoutUnit maxPreferredLogicalWidth() const;

    void computeAndSetBlockDirectionMargins(const RenderBlock& containingBlock);

    LayoutRect borderBoxRectInFragment(const RenderFragmentContainer*, WebCore::RenderBox::RenderBoxFragmentInfoFlags = WebCore::RenderBox::RenderBoxFragmentInfoFlags::CacheRenderBoxFragmentInfo) const;

    RenderObject::RepaintRects localRectsForRepaint(RepaintOutlineBounds) const;

    std::optional<RenderObject::RepaintRects> computeVisibleRectsInContainer(const RenderObject::RepaintRects&, const RenderLayerModelObject* container, RenderObject::VisibleRectContext) const;

    bool foregroundIsKnownToBeOpaqueInRect(const LayoutRect& localRect, unsigned maxDepthToTest) const;
    bool applyCachedClipAndScrollPosition(RenderObject::RepaintRects&, const RenderLayerModelObject* container, RenderObject::VisibleRectContext) const;
    bool sizesLogicalWidthToFitContent(uint8_t widthType) const;
    void setScrollLeft(int, const void* options);
    void setScrollTop(int, const void* options);
    LayoutUnit constrainLogicalHeightByMinMax(LayoutUnit logicalHeight, std::optional<LayoutUnit> intrinsicContentHeight) const;
    bool hasRelativeLogicalWidth() const;
    bool hasHorizontalOverflow() const;
    bool hasVerticalOverflow() const;
    std::optional<std::optional<LayoutUnit>> overridingContainingBlockContentLogicalWidth() const;
    std::optional<std::optional<LayoutUnit>> overridingContainingBlockContentLogicalHeight() const;
    void setOverridingContainingBlockContentLogicalWidth(std::optional<LayoutUnit>);
    void setOverridingContainingBlockContentLogicalHeight(std::optional<LayoutUnit>);
    void clearOverridingContainingBlockContentSize();
    void clearOverridingContainingBlockContentLogicalHeight();
    bool stretchesToViewport() const;

    LayoutUnit availableLogicalWidth() const;

    bool canBeScrolledAndHasScrollableArea() const;

    bool canAutoscroll() const;

    bool hasAutoScrollbar(ScrollbarOrientation) const;

    int verticalScrollbarWidth() const;
    int horizontalScrollbarHeight() const;

    bool hasAlwaysPresentScrollbar(ScrollbarOrientation) const;

    bool scrollsOverflow() const;

    bool scrollsOverflowX() const;

    bool scrollsOverflowY() const;

    LayoutBoxExtent scrollPaddingForViewportRect(const LayoutRect&);

    bool isUnsplittableForPagination() const;

    LayoutRect overflowClipRect(const LayoutPoint& location, RenderFragmentContainer* = nullptr, WebCore::OverlayScrollbarSizeRelevancy = WebCore::OverlayScrollbarSizeRelevancy::IgnoreOverlayScrollbarSize, WebCore::PaintPhase = WebCore::PaintPhase::BlockBackground) const;

    LayoutRect overflowClipRectForChildLayers(const LayoutPoint& location, RenderFragmentContainer* fragment, OverlayScrollbarSizeRelevancy relevancy) const;

    bool avoidsFloats() const;

    LayoutSize contentSize() const;

    void clearOverridingContentSize();

    void setOverridingLogicalHeight(LayoutUnit);
    void setOverridingLogicalWidth(LayoutUnit);
    void clearOverridingLogicalHeight();

    void clearOverridingLogicalWidth();

    std::optional<LayoutUnit> overridingLogicalWidth() const;

    std::optional<LayoutUnit> overridingLogicalHeight() const;

    void setLocation(const LayoutPoint&);

    LayoutUnit marginTop() const;

    LayoutUnit marginBottom() const;

    LayoutUnit marginLeft() const;

    LayoutUnit marginRight() const;

    void updateLogicalHeight();

    void setOverridingLogicalWidthLength(const Length&);

    void clearOverridingLogicalWidthLength();

    void setLogicalLeft(LayoutUnit);
    void setLogicalTop(LayoutUnit);
    void setLogicalHeight(LayoutUnit);
    void setLogicalLocation(LayoutPoint);
    LayoutUnit logicalLeft() const;

    LayoutUnit marginAfter(const RenderStyle* overrideStyle = nullptr) const;
    LayoutUnit computeLogicalWidthInFragmentUsing(WebCore::RenderBox::SizeType, const Length&, LayoutUnit availableLogicalWidth, const RenderBlock& containingBlock, RenderFragmentContainer*) const;

    LayoutSize cachedSizeForOverflowClip() const;

    LayoutUnit offsetLeft() const;

    LayoutUnit offsetTop() const;

    LayoutPoint flipForWritingModeForChild(const RenderBox& child, const LayoutPoint&) const;

    void flipForWritingMode(LayoutRect& rect) const;
    LayoutPoint flipForWritingMode(const LayoutPoint&) const;

    LayoutPoint topLeftLocation() const;

    LayoutSize topLeftLocationOffset() const;

    LayoutRect visualOverflowRectForPropagation(const RenderStyle*) const;

    LayoutRect layoutOverflowRectForPropagation(const RenderStyle*) const;

    bool hasRenderOverflow() const;

    bool hasVisualOverflow() const;

    bool needsPreferredWidthsRecalculation() const;

    ScrollPosition scrollPosition() const;

    bool hasRelativeLogicalHeight() const;

    void styleWillChange(StyleDifference, const RenderStyle&);

    void willBeDestroyed();

    bool shouldTrimChildMargin(MarginTrimType, const RenderBox&) const;

    void mapLocalToContainer(const RenderLayerModelObject* repaintContainer, TransformState&, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    void mapAbsoluteToLocalPoint(OptionSet<MapCoordinatesMode>, TransformState&) const;

    const RenderObject* pushMappingToContainer(const RenderLayerModelObject* ancestorToStopAt, RenderGeometryMap&) const;

    bool isScrollContainerX() const;
    bool isScrollContainerY() const;
    LayoutUnit contentLogicalHeight() const;
    LayoutUnit paddingBoxWidth() const;
    LayoutUnit paddingBoxHeight() const;
    int scrollbarLogicalHeight() const;
    void setMarginTop(LayoutUnit);
    void setMarginBottom(LayoutUnit);
    std::optional<LayoutUnit> firstLineBaseline() const;
    std::optional<LayoutUnit> lastLineBaseline() const;
    void markForPaginationRelayoutIfNeeded();
    LayoutSize intrinsicSize() const;
    void setOverridingLogicalHeightLength(const Length&);
    void clearOverridingLogicalHeightLength();
    FloatRect referenceBoxRect(CSSBoxType) const;
    void clearTrimmedMarginsMarkings();
    LayoutUnit containingBlockLogicalWidthForContentInFragment(RenderFragmentContainer*) const;
    std::optional<LayoutUnit> computePercentageLogicalHeight(const Length&, bool updateDescendants) const;
    std::optional<LayoutUnit> computeContentLogicalHeight(WebCore::RenderBox::SizeType, const Length&, std::optional<LayoutUnit> intrinsicContentHeight) const;
    LayoutUnit constrainLogicalWidthInFragmentByMinMax(LayoutUnit logicalWidth, LayoutUnit availableWidth, const RenderBlock&, RenderFragmentContainer*, bool allowIntrinsic) const;
    void computeInlineDirectionMargins(const RenderBlock&, LayoutUnit containerWidth, std::optional<LayoutUnit> availableSpaceAdjustedWithFloats, LayoutUnit childWidth, LayoutUnit& marginStart, LayoutUnit& marginEnd) const;
    void computeBlockDirectionMargins(const RenderBlock&, LayoutUnit& marginBefore, LayoutUnit& marginAfter) const;
    void repaintDuringLayoutIfMoved(const LayoutRect&);
    void repaintOverhangingFloats(bool paintAllDescendants);

    void* handle() const { return m_handle; }

    LayoutSize logicalSize() const;

    LayoutSize contentLogicalSize() const;

    LayoutUnit contentLogicalWidth() const;

    LayoutRect borderBoundingBox() const;

    int scrollLeft() const;

    int scrollTop() const;

    void setScrollPosition(const ScrollPosition&, const void* options);

    bool isScrollableOrRubberbandableBox() const;

    LayoutUnit clientLeft() const;
    LayoutUnit clientTop() const;
    int scrollWidth() const;
    int scrollHeight() const;

    LayoutRect clipRect(const LayoutPoint&, RenderFragmentContainer*) const;
    LayoutRect maskClipRect(const LayoutPoint&) const;
    LayoutUnit availableLogicalHeight(AvailableLogicalHeightType) const;

    void removeFloatingAndInvalidateForLayout();

private:
    void* m_handle;
};

class RenderInlineScion final {
public:
    RenderInlineScion(void* handle)
        : m_handle(handle)
    {
    }

    const RenderObject* pushMappingToContainer(const RenderLayerModelObject* ancestorToStopAt, RenderGeometryMap&) const;

    void absoluteQuads(Vector<FloatQuad>&, bool* wasFixed) const;

    IntRect linesBoundingBox() const;

    LayoutRect linesVisualOverflowBoundingBox() const;

    LayoutSize offsetForInFlowPositionedInline(const RenderBox* child) const;

    LayoutUnit offsetLeft() const;

    LayoutUnit offsetTop() const;

    LayoutUnit offsetWidth() const;

    LayoutUnit offsetHeight() const;

    LayoutUnit marginLeft() const;
    LayoutUnit marginBottom() const;
    LayoutUnit marginStart(const RenderStyle* otherStyle) const;
    LayoutUnit marginEnd(const RenderStyle* otherStyle) const;
    LayoutUnit marginBefore(const RenderStyle* otherStyle) const;
    LayoutUnit marginAfter(const RenderStyle* otherStyle) const;

    void paint(PaintInfo&, const LayoutPoint&);

    RenderObject::RepaintRects rectsForRepaintingAfterLayout(const RenderLayerModelObject*, RepaintOutlineBounds) const;

    void setWk(void*);

    void updateHitTestResult(HitTestResult&, const LayoutPoint&);

    std::optional<RenderObject::RepaintRects> computeVisibleRectsInContainer(const RenderObject::RepaintRects&, const RenderLayerModelObject* container, RenderObject::VisibleRectContext) const;
    void mapLocalToContainer(const RenderLayerModelObject*, TransformState&, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    VisiblePosition positionForPoint(const LayoutPoint&, HitTestSource, const RenderFragmentContainer*);

private:
    void* m_handle;
};

class RenderLineBreakScion final {
public:
    RenderLineBreakScion(void* handle)
        : m_handle(handle)
    {
    }

    void absoluteQuads(Vector<FloatQuad>&, bool* wasFixed) const;

    IntRect linesBoundingBox() const;

    bool isBR() const;

    bool isWBR() const;

    void setWk(void*);

private:
    void* m_handle;
};

class RenderBlockScion final {
public:
    RenderBlockScion(void* handle)
        : m_handle(handle)
    {
    }

    LayoutUnit offsetFromLogicalTopOfFirstPage() const;

    void scrollbarsChanged(bool horizontalScrollbarChanged, bool verticalScrollbarChanged);

    void absoluteQuads(Vector<FloatQuad>&, bool* wasFixed) const;

    LayoutUnit lineHeight(bool firstLine, LineDirectionMode, LinePositionMode) const;

    void insertPositionedObject(RenderBox&);

    void markPositionedObjectsForLayout();

    void removePositionedObjects(const RenderBlock*, WebCore::ContainingBlockState = WebCore::SameContainingBlock);

    void addPercentHeightDescendant(RenderBox&);

    void setHasMarginBeforeQuirk(bool);

    void setHasMarginAfterQuirk(bool);

    bool hasMarginBeforeQuirk() const;

    bool hasMarginAfterQuirk() const;

    void markForPaginationRelayoutIfNeeded();

    bool hasPercentHeightDescendants() const;

    LayoutUnit textIndentOffset() const;

    GapRects selectionGapRectsForRepaint(const RenderLayerModelObject* repaintContainer) const;

    LayoutUnit borderTop() const;

    LayoutUnit borderBottom() const;

    LayoutUnit borderLeft() const;

    LayoutUnit borderRight() const;

    LayoutUnit borderBefore() const;

    void setMarginBeforeForChild(RenderBox& child, LayoutUnit value) const;

    void setMarginAfterForChild(RenderBox& child, LayoutUnit value) const;

    void getFirstLetter(RenderObject*&, RenderElement*&, RenderObject*);

    bool canHaveChildren() const;

    bool hasPositionedObjects() const;

    std::optional<LayoutUnit> availableLogicalHeightForPercentageComputation() const;

    LayoutUnit logicalLeftOffsetForContent() const;

    bool shouldResetChildLogicalHeightBeforeLayout() const;

    void layout();

    void paint(PaintInfo&, const LayoutPoint&);

    String debugDescription() const;

    bool isInlineBlockOrInlineTable() const;

    bool isSelfCollapsingBlock() const;

    const RenderStyle& outlineStyleForRepaint() const;

    LayoutUnit intrinsicBorderForFieldset() const;

    VisiblePosition positionForPoint(const LayoutPoint&, HitTestSource, const RenderFragmentContainer*);

    void resetEnclosingFragmentedFlowAndChildInfoIncludingDescendants(RenderFragmentedFlow*);

private:
    void* m_handle;
};

class RenderBlockFlowScion final {
public:
    RenderBlockFlowScion(void* handle)
        : m_handle(handle)
    {
    }

    void clearMultiColumnFlow();

    void setMultiColumnFlow(RenderMultiColumnFlow&);

    void layoutBlock(bool relayoutChildren, LayoutUnit pageLogicalHeight);

    void willBeDestroyed();

    LayoutUnit collapsedMarginAfter() const;

    void dirtyLineFromChangedChild();

    void marginBeforeEstimateForChild(RenderBox& child, LayoutUnit& positiveMarginBefore, LayoutUnit& negativeMarginBefore) const;

    RenderMultiColumnFlow* multiColumnFlow() const;

    bool requiresColumns(int) const;
    bool willCreateColumns(std::optional<unsigned> desiredColumnCount) const;

    bool containsFloats() const;

    bool containsFloat(RenderBox&) const;

    void deleteLines();

    void addFloatsToNewParent(RenderBlockFlow&) const;

    void removeFloatingObjects();

    LayoutUnit lowestFloatLogicalBottom(uint8_t) const;

    Position positionForPoint(const LayoutPoint&, HitTestSource);
    VisiblePosition positionForPoint(const LayoutPoint&, HitTestSource, const RenderFragmentContainer*);

    void setChildrenInline(bool);

    const LayoutIntegration::LineLayout* inlineLayout() const;

    LayoutIntegration::LineLayout* inlineLayout();

    bool hasInlineLayout() const;

    // RenderBlockFlow::InvalidationReason; RenderBlockFlow.h cannot be included here.
    void invalidateLineLayoutPath(uint8_t invalidationReason);

    // RenderTreeBuilder's invalidateLineLayout asks this instead of dereferencing a
    // LayoutIntegration::LineLayout*. Like the C++ lambda it mirrors, it records partial
    // invalidation damage as a side effect, so it is not a pure query.
    bool shouldInvalidateLineLayoutPath(RenderObject&, bool isRemoval);

    // StyleDifference crosses as its underlying uint8_t.
    void styleWillChange(RenderElement&, const RenderStyle& newStyle, uint8_t diff);

    // The index of the first line after a page break; crosses as -1 when there is none.
    std::optional<uint64_t> lineIndexAfterPageBreak() const;

    bool inlineLayoutHasDetachedContent() const;

    LayoutUnit maxPositiveMarginBefore() const;

    LayoutUnit maxNegativeMarginBefore() const;

    LayoutUnit maxPositiveMarginAfter() const;

    LayoutUnit maxNegativeMarginAfter() const;

    void styleWillChange(StyleDifference, const RenderStyle&);

    std::optional<LayoutUnit> firstLineBaseline() const;

    void setWk(void*);

    void* handle() const { return m_handle; }

    std::optional<LayoutUnit> inlineBlockBaseline(LineDirectionMode) const;

    void markSiblingsWithFloatsForLayout(RenderBox*);

    void markAllDescendantsWithFloatsForLayout(RenderBox* floatToRemove, bool inLayout);
    void repaintOverhangingFloats(bool paintAllDescendants);

private:
    void* m_handle;
};

class RenderViewScion final {
public:
    RenderViewScion(void* handle)
        : m_handle(handle)
        , m_accumulatedRepaintRegion(nullptr)
    {
    }

    void absoluteQuads(Vector<FloatQuad>&, bool* wasFixed) const;

    ~RenderViewScion();

    RenderSelection& selection();

    bool printing() const;

    void updateHitTestResult(HitTestResult&, const LayoutPoint&);

    LayoutUnit pageOrViewLogicalHeight() const;

    bool requiresLayer() const;

    bool isChildAllowed(const RenderObject&, const RenderStyle&) const;

    void layout();

    void updateLogicalWidth();

    RenderBox::LogicalExtentComputedValues computeLogicalHeight(LayoutUnit logicalHeight, LayoutUnit logicalTop) const;

    LayoutUnit availableLogicalHeight(AvailableLogicalHeightType) const;

    int viewHeight() const;

    int viewWidth() const;

    int viewLogicalWidth() const;

    int viewLogicalHeight() const;

    LayoutUnit clientLogicalWidthForFixedPosition() const;

    LayoutUnit clientLogicalHeightForFixedPosition() const;

    LocalFrameView& frameView() const;

    Ref<LocalFrameView> protectedFrameView() const;

    Layout::InitialContainingBlock& initialContainingBlock();

    Layout::LayoutState& layoutState();

    bool needsRepaintHackAfterCompositingLayerUpdateForDebugOverlaysOnly() const;

    void updateQuirksMode();

    bool needsEventRegionUpdateForNonCompositedFrame() const;

    void setNeedsEventRegionUpdateForNonCompositedFrame(bool);

    std::optional<RenderObject::RepaintRects> computeVisibleRectsInContainer(const RenderObject::RepaintRects&, const RenderLayerModelObject* container, RenderObject::VisibleRectContext) const;

    void repaintRootContents();

    void repaintViewRectangle(const LayoutRect&) const;

    void repaintViewAndCompositedLayers();

    void paint(PaintInfo&, const LayoutPoint&);

    RenderElement* rendererForRootBackground() const;

    const IntRect& printRect() const;

    IntRect unscaledDocumentRect() const;

    LayoutRect unextendedBackgroundRect() const;

    LayoutRect backgroundRect() const;

    IntRect documentRect() const;

    bool rootElementShouldPaintBaseBackground() const;

    bool shouldPaintBaseBackground() const;

    bool hasQuotesNeedingUpdate() const;

    FloatSize sizeForCSSDefaultViewportUnits() const;

    void setHasQuotesNeedingUpdate(bool);

    void addCounterNeedingUpdate(RenderCounter&);

    WTF::SingleThreadWeakHashSet<RenderCounter> takeCountersNeedingUpdate();

    void incrementRendersWithOutline();

    void decrementRendersWithOutline();

    bool hasRenderersWithOutline() const;

    uint64_t rendererCount() const;

    bool hasSoftwareFilters() const;

    void didCreateRenderer();

    void didDestroyRenderer();

    void updateVisibleViewportRect(const IntRect&);

    void resumePausedImageAnimationsIfNeeded(const IntRect&);

    void layerChildrenChangedDuringStyleChange(RenderLayer&);

    RenderLayer* takeStyleChangeLayerTreeMutationRoot();

    void registerBoxWithScrollSnapPositions(const RenderBox&);

    void unregisterBoxWithScrollSnapPositions(const RenderBox&);

    void registerContainerQueryBox(const RenderBox&);

    void unregisterContainerQueryBox(const RenderBox&);

    const SingleThreadWeakHashSet<const RenderBox>& boxesWithScrollSnapPositions() const;

    const SingleThreadWeakHashSet<const RenderBox>& containerQueryBoxes() const;

    SingleThreadWeakPtr<RenderElement> viewTransitionRoot() const;

    void styleDidChange(StyleDifference, const RenderStyle*);

    void mapLocalToContainer(const RenderLayerModelObject* repaintContainer, TransformState&, OptionSet<MapCoordinatesMode>, bool* wasFixed) const;

    const RenderObject* pushMappingToContainer(const RenderLayerModelObject* ancestorToStopAt, RenderGeometryMap&) const;

    void mapAbsoluteToLocalPoint(OptionSet<MapCoordinatesMode>, TransformState&) const;

    bool requiresColumns(int desiredColumnCount) const;

    void computeColumnCountAndWidth();

    void updateInitialContainingBlockSize();

    bool shouldUsePrintingLayout() const;

    void setWk(void*);

    void* createRepaintRegionAccumulator() const;

    static void destroyRepaintRegionAccumulator(void*);

    void* handle() const { return m_handle; }

    void imageQualityRendererWillBeDestroyed(RenderBoxModelObject&);

    unsigned pageCount() const;
    void registerForVisibleInViewportCallback(RenderElement&);
    void unregisterForVisibleInViewportCallback(RenderElement&);

    InterpolationQuality chooseInterpolationQuality(GraphicsContext&, RenderBoxModelObject&, Image&, const void* layer, const LayoutSize&);

private:
    void* m_handle;
    void* m_accumulatedRepaintRegion;
    mutable IntRect m_printRect;
    // Copies of the Swift view's sets, refilled on every read.
    mutable SingleThreadWeakHashSet<const RenderBox> m_boxesWithScrollSnapPositions;
    mutable SingleThreadWeakHashSet<const RenderBox> m_containerQueryBoxes;
};

class RenderTableScion final {
public:
    RenderTableScion(void* handle)
        : m_handle(handle)
    {
    }

    LayoutUnit borderTop() const;

    LayoutUnit borderRight() const;

    LayoutUnit borderLeft() const;

    LayoutUnit borderBottom() const;

    void willInsertTableColumn(RenderTableCol&, RenderObject*);

    void willInsertTableSection(RenderTableSection&, RenderObject*);

    void setWk(void*);

    void paint(PaintInfo&, const LayoutPoint&);

    RenderPtr<RenderBox> createAnonymousBoxWithSameTypeAs(const RenderBox&) const;

    LayoutRect overflowClipRect(const LayoutPoint&, RenderFragmentContainer*, OverlayScrollbarSizeRelevancy, PaintPhase) const;
    LayoutRect overflowClipRectForChildLayers(const LayoutPoint&, RenderFragmentContainer*, OverlayScrollbarSizeRelevancy) const;
    void forceSectionsRecalc();

private:
    void* m_handle;
};

class RenderTableSectionScion final {
public:
    RenderTableSectionScion(void* handle)
        : m_handle(handle)
    {
    }

    void willBeRemovedFromTree();

    void willInsertTableRow(RenderTableRow&, RenderObject*);

    void setWk(void*);

    RenderTableRow* firstRow() const;

    RenderTableRow* lastRow() const;

    RenderPtr<RenderBox> createAnonymousBoxWithSameTypeAs(const RenderBox&) const;

    void setNeedsCellRecalc();

    void paint(PaintInfo&, const LayoutPoint&);

private:
    void* m_handle;
};

class RenderTableRowScion final {
public:
    RenderTableRowScion(void* handle)
        : m_handle(handle)
    {
    }

    void willBeRemovedFromTree();

    void didInsertTableCell(RenderTableCell&, RenderObject*);

    void setWk(void*);

    RenderTableCell* firstCell() const;

    RenderTableCell* lastCell() const;

    RenderTableRow* nextRow() const;

    RenderTableRow* previousRow() const;

    RenderTableSection* section() const;

    RenderPtr<RenderBox> createAnonymousBoxWithSameTypeAs(const RenderBox&) const;

    RenderObject::RepaintRects rectsForRepaintingAfterLayout(const RenderLayerModelObject*, RepaintOutlineBounds) const;

private:
    void* m_handle;
};

class RenderTableColScion final {
public:
    RenderTableColScion(void* handle)
        : m_handle(handle)
    {
    }

    bool isTableColumnGroupWithColumnChildren() const;

    bool isTableColumn() const;

    bool isTableColumnGroup() const;

    bool isChildAllowed(const RenderObject&, const RenderStyle&) const;

    bool canHaveChildren() const;

    void willBeRemovedFromTree();

    void insertedIntoTree();

    void setWk(void*);

    void updateFromElement();

    LayoutUnit offsetLeft() const;
    LayoutUnit offsetTop() const;
    LayoutUnit offsetWidth() const;
    LayoutUnit offsetHeight() const;

private:
    void* m_handle;
};

class RenderTableCellScion final {
public:
    RenderTableCellScion(void* handle)
        : m_handle(handle)
    {
    }

    void willBeRemovedFromTree();

    LayoutUnit borderAfter() const;

    LayoutUnit borderBefore() const;

    LayoutUnit borderEnd() const;

    LayoutUnit borderStart() const;

    LayoutUnit borderBottom() const;

    LayoutUnit borderTop() const;

    LayoutUnit borderRight() const;

    LayoutUnit borderLeft() const;

    LayoutUnit paddingAfter() const;

    LayoutUnit paddingBefore() const;

    LayoutUnit paddingRight() const;

    LayoutUnit paddingLeft() const;

    LayoutUnit paddingBottom() const;

    LayoutUnit paddingTop() const;

    unsigned rowIndex() const;

    unsigned col() const;

    unsigned rowSpan() const;

    unsigned colSpan() const;

    LayoutUnit intrinsicPaddingAfter() const;

    LayoutUnit intrinsicPaddingBefore() const;

    RenderTableRow* row() const;

    RenderTableCell* nextCell() const;

    RenderTableCell* previousCell() const;

    void paint(PaintInfo&, const LayoutPoint&);

    RenderPtr<RenderBox> createAnonymousBoxWithSameTypeAs(const RenderBox&) const;

    std::optional<RenderObject::RepaintRects> computeVisibleRectsInContainer(const RenderObject::RepaintRects&, const RenderLayerModelObject* container, RenderObject::VisibleRectContext) const;

    void scrollbarsChanged(bool horizontalScrollbarChanged, bool verticalScrollbarChanged);

private:
    void* m_handle;
};

class RenderFragmentedFlowScion final {
public:
    RenderFragmentedFlowScion(void* handle)
        : m_handle(handle)
    {
    }

    LayoutRect fragmentsBoundingBox(const LayoutRect&);

    void collectLayerFragments(void* layerFragments, const LayoutRect& layerBoundingBox, const LayoutRect& dirtyRect) const;

    void addFragmentsVisualOverflowFromTheme(const RenderBlock&);

    void addFragmentsVisualEffectOverflow(const RenderBox&);

    void clearFragmentsOverflow(const RenderBox&);

    LayoutUnit contentLogicalHeightOfFirstFragment() const;

    LayoutUnit contentLogicalWidthOfFirstFragment() const;

    LayoutUnit pageRemainingLogicalHeightForOffset(LayoutUnit, bool includePageBoundary) const;

    LayoutUnit pageLogicalHeightForOffset(LayoutUnit) const;

    LayoutUnit offsetFromLogicalTopOfFirstFragment(const RenderBlock*) const;

    void logicalWidthChangedInFragmentsForBlock(const RenderBlock&, bool&) const;

    void repaintRectangleInFragments(const LayoutRect&) const;

    void removeFlowChildInfo(RenderElement&);

    bool pageLogicalSizeChanged() const;

    bool fragmentsHaveUniformLogicalHeight() const;

    bool hasValidFragmentInfo() const;

    bool hasFragments() const;

    void invalidateFragments(MarkingBehavior);

    void addFragmentsOverflowFromChild(const RenderBox&, const RenderBox& child, const LayoutSize& delta);

private:
    void* m_handle;
};

class RenderMultiColumnFlowScion final {
public:
    RenderMultiColumnFlowScion(void* handle)
        : m_handle(handle)
    {
    }

    void setFragmentRangeForBox(const RenderBox&, RenderFragmentContainer*, RenderFragmentContainer*);

    bool shouldCheckColumnBreaks() const;

    bool isPageLogicalHeightKnown() const;

    RenderFragmentContainer* fragmentAtBlockOffset(const RenderBox*, LayoutUnit, bool) const;

    void fragmentedFlowDescendantBoxLaidOut(RenderBox*);

    void updateSpaceShortageForSizeContainment(const RenderBlock*, LayoutUnit, LayoutUnit);

    void updateMinimumPageHeight(const RenderBlock*, LayoutUnit, LayoutUnit);

    void setPageBreak(const RenderBlock*, LayoutUnit, LayoutUnit);

    bool progressionIsReversed() const;

    bool progressionIsInline() const;

    bool shouldRelayoutForPagination() const;

    bool inBalancingPass() const;

    LayoutUnit columnHeightAvailable() const;

    LayoutUnit columnWidth() const;

    unsigned columnCount() const;

    RenderMultiColumnSet* lastMultiColumnSet() const;

    RenderMultiColumnSet* firstMultiColumnSet() const;

    RenderBlockFlow* multiColumnBlockFlow() const;

    RenderFragmentContainer* physicalTranslationFromFlowToFragment(LayoutPoint& physicalPoint) const;

private:
    void* m_handle;
};

class RenderFragmentContainerScion final {
public:
    RenderFragmentContainerScion(void* handle)
        : m_handle(handle)
    {
    }

    LayoutUnit logicalHeightOfAllFragmentedFlowContent() const;

    LayoutUnit pageLogicalHeight() const;

    LayoutUnit pageLogicalWidth() const;

    LayoutUnit logicalBottomOfFragmentedFlowContentRect(const LayoutRect&) const;

    LayoutUnit logicalTopOfFragmentedFlowContentRect(const LayoutRect&) const;

    bool isValid() const;

    RenderFragmentedFlow* fragmentedFlow() const;

    LayoutRect fragmentedFlowPortionRect() const;

    bool isLastFragment() const;

    bool isFirstFragment() const;

private:
    void* m_handle;
};

class RenderFragmentContainerSetScion final {
public:
    RenderFragmentContainerSetScion(void* handle)
        : m_handle(handle)
    {
    }

private:
    void* m_handle;
};

class RenderMultiColumnSetScion final {
public:
    RenderMultiColumnSetScion(void* handle)
        : m_handle(handle)
    {
    }

    LayoutUnit pageLogicalTopForOffset(LayoutUnit) const;

    LayoutUnit logicalHeightOfAllFragmentedFlowContent() const;

    LayoutUnit pageLogicalHeight() const;

    LayoutUnit pageLogicalWidth() const;

    bool containsRendererInFragmentedFlow(const RenderObject&) const;

    RenderMultiColumnSet* previousSiblingMultiColumnSet() const;

    RenderMultiColumnSet* nextSiblingMultiColumnSet() const;

    void updateHitTestResult(HitTestResult&, const LayoutPoint&);

private:
    void* m_handle;
};

class RenderTableCaptionScion final {
public:
    RenderTableCaptionScion(void* handle)
        : m_handle(handle)
    {
    }

    void willBeRemovedFromTree();

    void insertedIntoTree();

private:
    void* m_handle;
};

class RenderTextControlScion final {
public:
    RenderTextControlScion(void* handle)
        : m_handle(handle)
    {
    }

private:
    void* m_handle;
};

class RenderTextControlSingleLineScion final {
public:
    RenderTextControlSingleLineScion(void* handle)
        : m_handle(handle)
    {
    }

    int scrollWidth() const;
    int scrollHeight() const;
    int scrollLeft() const;
    int scrollTop() const;
    void setScrollLeft(int, const void* options);
    void setScrollTop(int, const void* options);

private:
    void* m_handle;
};

class RenderTextControlMultiLineScion final {
public:
    RenderTextControlMultiLineScion(void* handle)
        : m_handle(handle)
    {
    }

private:
    void* m_handle;
};

class RenderTextControlInnerBlockScion final {
public:
    RenderTextControlInnerBlockScion(void* handle)
        : m_handle(handle)
    {
    }

private:
    void* m_handle;
};

class RenderTextControlInnerContainerScion final {
public:
    RenderTextControlInnerContainerScion(void* handle)
        : m_handle(handle)
    {
    }

private:
    void* m_handle;
};

class LegacyRenderSVGRootScion final {
public:
    LegacyRenderSVGRootScion(void* handle)
        : m_handle(handle)
    {
    }

    void layout();

    void setNeedsTransformUpdate();

    void setNeedsBoundariesUpdate();

    bool isEmbeddedThroughSVGImage() const;

    void setWk(void*);

    AffineTransform localToParentTransform() const;

    AffineTransform localToBorderBoxTransform() const;

    bool isLayoutSizeChanged() const;
    bool isInLayout() const;

    std::optional<FloatRect> computeFloatVisibleRectInContainer(const FloatRect&, const RenderLayerModelObject* container, RenderObject::VisibleRectContext) const;

    bool isEmbeddedThroughFrameContainingSVGDocument() const;

    RenderObject::RepaintRects rectsForRepaintingAfterLayout(const RenderLayerModelObject*, RepaintOutlineBounds) const;

private:
    void* m_handle;
};

class RenderImageScion final {
public:
    RenderImageScion(void* handle)
        : m_handle(handle)
    {
    }

    bool isGeneratedContent() const;

    float imageDevicePixelRatio() const;

    bool canHaveChildren() const;

    void setWk(void*);

    void setImageResource(RenderImageResource&);
    RenderImageResource& imageResource() const;

    void intrinsicSizeChanged();
    void imageChanged(WrappedImagePtr, const IntRect*);
    void notifyFinished(CachedResource&);
    uint8_t setImageSizeForAltText(CachedImage*);
    void paint(PaintInfo&, const LayoutPoint&);

    void areaElementFocusChanged(HTMLAreaElement*);

    void setImageDevicePixelRatio(float);

    CachedImage* cachedImage() const;

private:
    void* m_handle;
};

class RenderListItemScion final {
public:
    RenderListItemScion(void* handle)
        : m_handle(handle)
    {
    }

    void setNotInList(bool);
    bool notInList() const;

    void updateListMarkerNumbers();

    RenderStyle computeMarkerStyle() const;

    RenderListMarker* markerRenderer() const;
    void setMarkerRenderer(RenderListMarker&);

    StringView markerTextWithoutSuffix() const;
    StringView markerTextWithSuffix() const;

    void paint(PaintInfo&, const LayoutPoint&);

    Element& element() const;

    bool isInReversedOrderedList() const;

    void updateValue();

private:
    void* m_handle;
};

class RenderListMarkerScion final {
public:
    RenderListMarkerScion(void* handle)
        : m_handle(handle)
    {
    }

    void setWk(void*);

    StringView textWithSuffix() const;
    StringView textWithoutSuffix() const;

    bool isImage() const;

    bool isInside() const;

    const RenderListItem* listItem() const;

private:
    void* m_handle;
};

class RenderFileUploadControlScion final {
public:
    RenderFileUploadControlScion(void* handle)
        : m_handle(handle)
    {
    }

    void updateFromElement();

    String fileTextValue() const;

private:
    void* m_handle;
};

class RenderTextFragmentScion final {
public:
    RenderTextFragmentScion(void* handle)
        : m_handle(handle)
    {
    }

    RenderBoxModelObject* firstLetter() const;
    void setFirstLetter(RenderBoxModelObject&);

    bool canBeSelectionLeaf() const;

    void setAltText(const String&);

    RenderBlock* blockForAccompanyingFirstLetter();

private:
    void* m_handle;
};

class RenderMenuListScion final {
public:
    RenderMenuListScion(void* handle)
        : m_handle(handle)
    {
    }

    RenderBlock* innerRenderer() const;
    void setInnerRenderer(RenderBlock&);
    void setOptionsChanged(bool);
    void updateFromElement();
    void didAttachChild(RenderObject&);

private:
    void* m_handle;
};

class RenderButtonScion final {
public:
    RenderButtonScion(void* handle)
        : m_handle(handle)
    {
    }

    void updateFromElement();

    RenderBlock* innerRenderer() const;
    void setInnerRenderer(RenderBlock&);

    bool canHaveGeneratedChildren() const;

private:
    void* m_handle;
};

class RenderGridScion final {
public:
    RenderGridScion(void* handle)
        : m_handle(handle)
    {
    }

    void setWk(void*);
    void dirtyGrid(bool subgridChanged);

    unsigned autoRepeatCountForDirection(GridTrackSizingDirection) const;

    unsigned explicitGridStartForDirection(GridTrackSizingDirection) const;

    Vector<LayoutUnit> trackSizesForComputedStyle(GridTrackSizingDirection) const;
    const Vector<LayoutUnit>& positions(GridTrackSizingDirection) const;

    void layoutBlock(bool relayoutChildren);

private:
    void* m_handle;
    // Callers get references, so the positions are copied here.
    mutable Vector<LayoutUnit> m_columnPositions;
    mutable Vector<LayoutUnit> m_rowPositions;
};

class RenderDeprecatedFlexibleBoxScion final {
public:
    RenderDeprecatedFlexibleBoxScion(void* handle)
        : m_handle(handle)
    {
    }

    void setWk(void*);
    bool isStretchingChildren() const;

    void layoutBlock(bool relayoutChildren);

private:
    void* m_handle;
};

class RenderFlexibleBoxScion final {
public:
    RenderFlexibleBoxScion(void* handle)
        : m_handle(handle)
    {
    }

    void clearCachedFlexItemIntrinsicContentLogicalHeight(const RenderBox&);

    void clearCachedMainSizeForFlexItem(const RenderBox&);

    void setWk(void*);

private:
    void* m_handle;
};

class RenderHTMLCanvasScion final {
public:
    RenderHTMLCanvasScion(void* handle)
        : m_handle(handle)
    {
    }

    void setWk(void*);

    HTMLCanvasElement& canvasElement() const;

private:
    void* m_handle;
};

class RenderCombineTextScion final {
public:
    RenderCombineTextScion(void* handle)
        : m_handle(handle)
    {
    }

    bool isCombined() const;

private:
    void* m_handle;
};

class RenderIFrameScion final {
public:
    RenderIFrameScion(void* handle)
        : m_handle(handle)
    {
    }

    void setWk(void*);

private:
    void* m_handle;
};

class RenderFrameBaseScion final {
public:
    RenderFrameBaseScion(void* handle)
        : m_handle(handle)
    {
    }

private:
    void* m_handle;
};

class RenderWidgetScion final {
public:
    RenderWidgetScion(void* handle)
        : m_handle(handle)
    {
    }

    Widget* widget() const;

    void setWidget(Widget*);

    uint8_t updateWidgetPosition();

    bool requiresAcceleratedCompositing() const;

    void paint(PaintInfo&, const LayoutPoint&);

    HTMLFrameOwnerElement& frameOwnerElement() const;

    RemoteFrame* remoteFrame() const;

private:
    void* m_handle;
};

class RenderMultiColumnSpannerPlaceholderScion final {
public:
    RenderMultiColumnSpannerPlaceholderScion(void* handle)
        : m_handle(handle)
    {
    }

    void setWk(void*);

private:
    void* m_handle;
};

class RenderReplacedScion final {
public:
    RenderReplacedScion(void* handle)
        : m_handle(handle)
    {
    }

    LayoutSize intrinsicSize() const;

    LayoutRect replacedContentRect() const;

    void paint(PaintInfo&, const LayoutPoint&);

    LayoutRect selectionRectForRepaint(const RenderLayerModelObject* repaintContainer, bool clipToVisibleContent);

    VisiblePosition positionForPoint(const LayoutPoint&, HitTestSource, const RenderFragmentContainer*);

private:
    void* m_handle;
};

}
