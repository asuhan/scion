#include <stdbool.h>
#include <stdint.h>

struct GlyphOverflowRaw {
    int32_t left;
    int32_t right;
    int32_t top;
    int32_t bottom;
};

struct InlineItemPositionRaw {
    uint64_t index;
    uint64_t offset;
};

struct LayoutPositionRaw {
    uint64_t line_index;
    struct InlineItemPositionRaw inline_item_position;
    int32_t partial_content_top;
    bool is_valid;
};

struct BoxGeometryHorizontalEdgesRaw {
    int32_t start;
    int32_t end;
};

struct BoxGeometryVerticalEdgesRaw {
    int32_t before;
    int32_t after;
};

struct BoxGeometryEdgesRaw {
    struct BoxGeometryHorizontalEdgesRaw horizontal;
    struct BoxGeometryVerticalEdgesRaw vertical;
};

struct BoxGeometryRaw {
    void* orig_ptr;
    struct BoxGeometryEdgesRaw padding;
    int32_t vertical_space_for_scrollbar;
    int32_t horizontal_space_for_scrollbar;
};

struct PlacedFloatsItemRaw {
    const void* layout_box;
    uint8_t position;
    struct BoxGeometryRaw absolute_box_geometry;
    uint64_t placed_by_line;
    bool placed_by_line_is_valid;
};

struct PlacedFloatsRaw {
    const void* block_formatting_context_root;
    const struct PlacedFloatsItemRaw* inline_items;
    const uint64_t inline_items_count;
};

struct LineClampRaw {
    uint64_t maximumLines;
    bool shouldDiscardOverflow;
    bool isLegacy;
    bool isValid;
};

struct WordBreakLeftRaw {
    uint64_t length;
    float logicalWidth;
};

struct OptionalFloatRaw {
    float value;
    bool is_valid;
};

struct OptionalIntRaw {
    int32_t value;
    bool is_valid;
};

struct OptionalUIntRaw {
    uint32_t value;
    bool is_valid;
};

struct TextBoxSelectableRangeRaw {
    uint32_t start;
    uint32_t length;
    uint32_t additionalLengthAtEnd;
    bool isLineBreak;
    struct OptionalUIntRaw truncation;
};

struct OptionalLayoutUnitRaw {
    int32_t value;
    bool is_valid;
};

struct EnclosingAscentDescentRaw {
    float ascent;
    float descent;
};

struct UBiDiLogicalRunRaw {
    int32_t logical_limit;
    uint8_t level;
};

struct ExpansionOpportunityCountRaw {
    uint32_t count;
    bool isAfterExpansion;
};

struct NextU16Raw {
    uint32_t character;
    uint64_t position;
};

struct GlyphDataRaw {
    uint16_t glyph;
    const void* font;
    uint8_t color_glyph_type;
};

struct LineSegmentRaw {
    float logicalLeft;
    float logicalRight;
    bool isValid;
};

struct PathOperationRaw {
    uint8_t type;
    uint8_t referenceBox;
    bool is_valid;
};

struct BlockEllipsisRaw {
    uint8_t type;
    const void* string;
};

struct FloatRectRaw {
    float x;
    float y;
    float width;
    float height;
};

struct OptionalFloatRectRaw {
    struct FloatRectRaw rect;
    bool is_valid;
};

struct LayoutPointRaw {
    int32_t x;
    int32_t y;
};

// See editing/EditingScion.h.
struct PositionRaw {
    void* anchorNode;
    uint32_t offset;
    uint8_t anchorType;
    bool isLegacyEditingPosition;
};

struct VisiblePositionRaw {
    struct PositionRaw deepPosition;
    uint8_t affinity;
};

struct BoundaryPointRaw {
    void* container;
    uint32_t offset;
};

struct SimpleRangeRaw {
    struct BoundaryPointRaw start;
    struct BoundaryPointRaw end;
};

struct LayoutSizeRaw {
    int32_t width;
    int32_t height;
};

struct GridLengthRaw {
    bool isFlex;
    double flex;
    const void* length;
};

struct GridTrackSizeRaw {
    uint8_t type;
    struct GridLengthRaw minTrackBreadth;
    struct GridLengthRaw maxTrackBreadth;
    struct GridLengthRaw fitContentTrackBreadth;
};

struct GridPositionRaw {
    uint8_t type;
    int32_t integerPosition;
    const void* namedGridLine;
};

struct GridAreaRaw {
    bool found;
    uint32_t rowsStart;
    uint32_t rowsEnd;
    uint32_t columnsStart;
    uint32_t columnsEnd;
};

struct LayoutRectRaw {
    int32_t x;
    int32_t y;
    int32_t width;
    int32_t height;
};

// See editing/EditingScion.h.
struct LocalCaretRectRaw {
    struct LayoutRectRaw rect;
    void* renderer;
};

struct OptionalLayoutRectRaw {
    struct LayoutRectRaw rect;
    bool is_valid;
};

struct OptionalLineClampRaw {
    uint64_t maximumLines;
    bool shouldDiscardOverflow;
    bool isValid;
};

struct OptionalLegacyLineClampRaw {
    uint64_t maximumLineCount;
    uint64_t currentLineCount;
    int32_t clampedContentLogicalHeight;
    bool hasClampedContentLogicalHeight;
    const void* clampedRenderer;
    bool isValid;
};

struct TextEdgeRaw {
    uint8_t over;
    uint8_t under;
};

struct TextDecorationThicknessRaw {
    uint8_t type;
    const void* length;
};

struct OptionalTextBoxTrimRaw {
    bool trimFirstFormattedLine;
    struct TextEdgeRaw propagatedTextBoxEdge;
    bool isValid;
};

struct OptionalBool {
    bool value;
    bool is_valid;
};

struct PaintInfoRaw {
    struct LayoutRectRaw rect;
    uint16_t phase;
    uint32_t paint_behavior;
    void* subtree_paint_root;
    void* outline_objects;
    void* overlap_test_requests;
    const void* paint_container;
    bool require_security_origin_access_for_widgets;
    const void* enclosing_self_painting_layer;
    void* region_context;
};

struct LengthRaw {
    int32_t int_value;
    float float_value;
    const void* calculation_value;
    uint8_t type;
    bool has_quirk;
    bool is_float;
    bool is_empty_value;
};

struct LengthBoxRaw {
    struct LengthRaw top;
    struct LengthRaw right;
    struct LengthRaw bottom;
    struct LengthRaw left;
};

struct ScrollSnapAlignRaw {
    uint8_t blockAlign;
    uint8_t inlineAlign;
};

struct ScrollbarGutterRaw {
    bool isAuto;
    bool bothEdges;
};

struct ScopedNameRaw {
    const void* name;
    int8_t scopeOrdinal;
    bool isIdentifier;
    bool is_valid;
};

struct IntPointRaw {
    int32_t x;
    int32_t y;
};

struct IntSizeRaw {
    int32_t width;
    int32_t height;
};

struct IntRectRaw {
    struct IntPointRaw location;
    struct IntSizeRaw size;
};

struct PaginationRaw {
    uint8_t mode;
    bool behavesLikeColumns;
    uint32_t pageLength;
    uint32_t gap;
};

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

struct StyleSelfAlignmentDataRaw {
    uint8_t position;
    uint8_t overflow;
    bool isLegacy;
};

struct ListStyleTypeRaw {
    uint8_t type;
    const void* identifier;
};

struct CounterStyleSymbolRaw {
    bool isCustomIdent;
    const void* text;
};

struct CounterDirectivesRaw {
    int32_t resetValue;
    int32_t incrementValue;
    int32_t setValue;
    bool hasResetValue;
    bool hasIncrementValue;
    bool hasSetValue;
};

struct StyleContentAlignmentDataRaw {
    uint8_t position;
    uint8_t distribution;
    uint8_t overflow;
};

struct EnclosingCompositingLayerStatusRaw {
    bool fullRepaintAlreadyScheduled;
    void* layer;
};

struct RepaintRectsRaw {
    struct LayoutRectRaw clippedOverflowRect;
    struct OptionalLayoutRectRaw outlineBoundsRect;
};

struct OptionalRepaintRectsRaw {
    struct RepaintRectsRaw rects;
    bool is_valid;
};

struct VisibleRectContextRaw {
    bool hasPositionFixedDescendant;
    bool dirtyRectIsFlipped;
    bool descendantNeedsEnclosingIntRect;
    uint8_t options;
};

struct ColorRaw {
    // An inline color.
    uint8_t red;
    uint8_t green;
    uint8_t blue;
    uint8_t alpha;
    // An out of line color: its unresolved components in |color_space|.
    float c1;
    float c2;
    float c3;
    float c4;
    uint8_t color_space;
    bool is_out_of_line;
    bool is_valid;
    bool is_semantic;
    bool uses_color_function_serialization;
};

struct StyleColorRaw {
    // An absolute color.
    struct ColorRaw color;
    // Any other color but currentcolor: the C++ StyleColor itself.
    const void* indirect;
    bool is_current_color;
};

struct BorderValueRaw {
    float width;
    uint8_t style;
    struct StyleColorRaw color;
};

struct FloatPointRaw {
    float x;
    float y;
};

struct FloatSizeRaw {
    float width;
    float height;
};

struct RepaintContainerStatusRaw {
    bool fullRepaintIsScheduled;
    void* renderer;
};

struct FloatQuadRaw {
    struct FloatPointRaw p1;
    struct FloatPointRaw p2;
    struct FloatPointRaw p3;
    struct FloatPointRaw p4;
};

struct FloatPairRaw {
    struct FloatPointRaw p1;
    struct FloatPointRaw p2;
};

struct HitTestLocationRaw {
    struct LayoutPointRaw point;
    struct LayoutRectRaw boundingBox;
    struct FloatPointRaw transformedPoint;
    struct FloatQuadRaw transformedRect;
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
    struct HitTestLocationRaw hitTestLocation;
    void* innerNode;
    void* innerNonSharedNode;
    struct LayoutPointRaw localPoint;
    void* scrollbar;
    bool isOverWidget;
};

bool RenderObject_hitTest(void*, struct HitTestRequestRaw, struct HitTestResultRaw*, struct HitTestLocationRaw, struct LayoutPointRaw, uint8_t);

struct LayoutBoxExtentRaw {
    int32_t top;
    int32_t right;
    int32_t bottom;
    int32_t left;
};

struct IntOutsetsRaw {
    int32_t top;
    int32_t right;
    int32_t bottom;
    int32_t left;
};

struct ChangedContextSensitiveProperties {
    uint8_t diff;
    bool requires_layout;
};

struct FillRepeatXYRaw {
    uint8_t x;
    uint8_t y;
};

struct FirstLetterRenderObjectsRaw {
    void* firstLetter;
    void* firstLetterContainer;
};

struct AffineTransformRaw {
    double a;
    double b;
    double c;
    double d;
    double e;
    double f;
};

struct TransformOperationDataRaw {
    struct FloatRectRaw boundingBox;
    bool isSVGRenderer;
};

struct LengthSizeRaw {
    struct LengthRaw width;
    struct LengthRaw height;
};

struct LengthPointRaw {
    struct LengthRaw x;
    struct LengthRaw y;
};

struct RoundedRectRadiiRaw {
    struct LayoutSizeRaw topLeft;
    struct LayoutSizeRaw topRight;
    struct LayoutSizeRaw bottomLeft;
    struct LayoutSizeRaw bottomRight;
};

struct RoundedRectRaw {
    struct LayoutRectRaw rect;
    struct RoundedRectRadiiRaw radii;
};

struct FloatRadiiRaw {
    struct FloatSizeRaw topLeft;
    struct FloatSizeRaw topRight;
    struct FloatSizeRaw bottomLeft;
    struct FloatSizeRaw bottomRight;
};

struct FloatRoundedRectRaw {
    struct FloatRectRaw rect;
    struct FloatRadiiRaw radii;
};

struct BorderDataRadiiRaw {
    struct LengthSizeRaw topLeft;
    struct LengthSizeRaw topRight;
    struct LengthSizeRaw bottomLeft;
    struct LengthSizeRaw bottomRight;
};

struct OptionalBorderDataRadiiRaw {
    struct BorderDataRadiiRaw value;
    bool is_valid;
};

struct GapLengthRaw {
    bool isNormal;
    struct LengthRaw length;
};

struct OffsetRotationRaw {
    float angle;
    bool hasAuto;
};

struct LineClampValueRaw {
    bool isPercentage;
    int32_t value;
};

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

struct MarginRectRaw {
    struct LayoutRectRaw marginRect;
    struct LayoutRectRaw anchorRect;
};

struct PositiveAndNegativeMarginRaw {
    int32_t positive;
    int32_t negative;
};

float RenderStyle_tabSizeValue(const void*);
bool RenderStyle_tabSizeIsSpaces(const void*);
const void* RenderStyle_fontCascade(const void*);
bool Font_hasVerticalGlyphs(const void*);
const void* Font_fontMetrics(const void*);
float Font_maxCharWidth(const void*);
struct FloatRectRaw Font_boundsForGlyph(const void* font, uint16_t glyph);
float Font_widthForGlyph(const void* font, uint16_t glyph, uint8_t synthetic_bold_inclusion);
float Font_syntheticBoldOffset(const void*);
const void* FontCascade_fontDescription(const void*);
bool FontCascade_eq(const void*, const void*);
float FontCascade_size(const void*);
float FontCascade_letterSpacing(const void*);
bool FontCascade_canTakeFixedPitchFastContentMeasuring(const void*);
bool FontCascade_enableKerning(const void*);
bool FontCascade_requiresShaping(const void*);
float FontCascade_primaryFontSpaceWidth(const void*);
float FontCascade_widthOfSpaceString(const void*);
float FontCascade_wordSpacing(const void*);
float FontCascade_widthForTextUsingSimplifiedMeasuring(const void*, const void*, bool);
float FontCascade_widthForSimpleTextWithFixedPitch(const void*, const void*, bool);
float FontCascade_width(const void*, const void*);
struct ExpansionOpportunityCountRaw FontCascade_expansionOpportunityCount(
    const void* string_view,
    uint8_t direction,
    uint8_t expansion_behavior_left,
    uint8_t expansion_behavior_right);
bool FontCascade_canUseSimplifiedTextMeasuring(const void*, uint32_t, uint8_t, bool, const void*);
void* FontCascade_displayListForTextRun(
    const void* p,
    void* contextRaw,
    const void* runRaw,
    uint32_t from,
    struct OptionalUIntRaw toRaw,
    bool useFallbackIfFontNotReady);
void DisplayList_destroy(const void*);
void* FontCascade_dashesForIntersectionsWithRect(const void*, const void*, struct FloatPointRaw, struct FloatRectRaw);
void FloatQuadVector_append(void*, struct FloatQuadRaw);

struct LayoutRectRaw FontCascade_adjustSelectionRectForText(const void*, bool, const void*, struct LayoutRectRaw, uint32_t, struct OptionalUIntRaw);
void* FontCascade_characterSelectionRectsForText(const void*, const void*, struct LayoutRectRaw, uint32_t, struct OptionalUIntRaw);
uint64_t LayoutRectVector_size(const void*);
struct LayoutRectRaw LayoutRectVector_at(const void*, uint64_t);
void LayoutRectVector_destroy(const void*);
uint64_t DashArray_size(const void*);
double DashArray_at(const void*, uint64_t);
void DashArray_destroy(const void*);
const void* DisplayList_items(const void*);
const void* DisplayList_resourceHeap(const void*);
uint32_t FontCascade_generation(const void*);
uint8_t FontCascade_codePath(const void*);
uint8_t FontCascade_characterRangeCodePath(const void*);
bool FontCascade_useBackslashAsYenSymbol(const void*);
void* FontCascade_fonts(const void*);
const void* FontCascade_firstFamily(const void*);
bool FontCascade_hasValidAverageCharWidth(const void*);
bool FontCascade_fastAverageCharWidthIfAvailable(const void*, float*);
bool FontCascade_isLoadingCustomFonts(const void*);
float FontCascade_widthWithGlyphOverflow(const void*, const void*, struct GlyphOverflowRaw*, bool);
int32_t FontCascade_offsetForPosition(const void*, const void*, float, bool);
float FontCascade_widthWithFallbackFonts(const void*, const void*, const void**, uint32_t, uint32_t*, struct GlyphOverflowRaw*, bool);
void* FontCascade_createWithDescription(const void*, const void*);
void FontCascade_destroy(const void*);
void* FontCascade_fontSelector(const void*);
void FontCascade_update(const void*, void*);
void* FontCascadeDescription_create();
void FontCascadeDescription_setVariantNumericSpacing(void*, uint8_t);
void* FontCascadeDescription_copy(const void*);
void FontCascadeDescription_destroy(const void*);
float FontCascadeDescription_specifiedSize(const void*);
bool FontCascadeDescription_isAbsoluteSize(const void*);
bool FontCascadeDescription_isSpecifiedFont(const void*);
void FontCascadeDescription_setSpecifiedSize(const void*, float);
float FontDescription_computedSize(const void*);
uint8_t FontDescription_textRenderingMode(const void*);
uint8_t FontDescription_orientation(const void*);
bool FontDescription_shouldAllowUserInstalledFonts(const void*);
void FontDescription_setComputedSize(const void*, float);
void FontDescription_setOrientation(const void*, bool);
void FontDescription_setWidthVariant(const void*, uint8_t);
int32_t FontMetrics_intHeight(const void*, uint8_t);
float FontMetrics_ascent(const void*, uint8_t);
int32_t FontMetrics_intAscent(const void*, uint8_t);
float FontMetrics_descent(const void*, uint8_t);
int32_t FontMetrics_intDescent(const void*, uint8_t);
float FontMetrics_lineSpacing(const void*);
int32_t FontMetrics_intLineSpacing(const void*);
struct OptionalFloatRaw FontMetrics_xHeight(const void*);
struct OptionalFloatRaw FontMetrics_capHeight(const void*);
int32_t FontMetrics_intCapHeight(const void*);
struct OptionalFloatRaw FontMetrics_underlineThickness(const void*);
bool FontMetrics_hasIdenticalAscentDescentAndLineGap(const void*, const void*);
const void* FontCascade_metricsOfPrimaryFont(const void*);
int32_t FontCascade_emphasisMarkAscent(const void* font_cascade_ptr, const void* mark_ptr);
int32_t FontCascade_emphasisMarkDescent(const void* font_cascade_ptr, const void* mark_ptr);
float FontCascade_floatEmphasisMarkHeight(const void* font_cascade_ptr, const void* mark_ptr);
bool FontCascade_isSmallCaps(const void*);
const void* FontCascade_primaryFont(const void*);
struct GlyphDataRaw FontCascade_glyphDataForCharacter(const void* font_cascade_ptr, uint32_t c, bool mirror, uint8_t variant);
const void* InlineTextBox_content(const void*);
bool InlineTextBox_isCombined(const void*);
bool InlineTextBox_canUseSimplifiedContentMeasuring(const void*);
bool InlineTextBox_canUseSimpleFontCodePath(const void*);
bool InlineTextBox_hasPositionDependentContentWidth(const void*);
bool InlineTextBox_hasStrongDirectionalityContent(const void*);
const void* InlineTextBox_style(const void*);
bool String_isNull(const void*);
bool String_isEmpty(const void*);
unsigned String_length(const void*);
unsigned StringView_length(const void*);
bool StringView_isEmpty(const void*);
uint16_t String_subscript(const void*, unsigned);
const void* String_substring(const void* p, uint32_t position, uint32_t length);
uint64_t String_find(const void*, const char* literal);
bool String_is8Bit(const void*);
const void* String_convertToLowercaseWithLocale(const void*, const void*);
const void* String_convertToUppercaseWithLocale(const void*, const void*);
const void* String_makeStringByReplacingAll(const void*, uint16_t target, uint16_t replacement);
void String_convertTo16Bit(const void*);
uint32_t String_hash(const void*);
bool String_containsOnlyASCII(const void*);
bool String_eq(const void*, const void*);
bool StringView_is8Bit(const void*);
const void* TextRun_span8(const void*);
const void* TextRun_span16(const void*);
bool TextRun_is8Bit(const void*);
void TextRun_setXPos(void*, float);
bool TextRun_rtl(const void*);
void TextRun_setCharacterScanForCodePath(void*, bool);
uint32_t TextRun_length(const void*);
void TextRun_setTabSize(void*, bool, float, bool);
void TextRun_setTextSpacingState(void*, const void*);
const void* TextRun_text(const void*);
uint64_t span8_size(const void*);
uint64_t span16_size(const void*);
const void* span8_subspan(const void*, uint32_t, uint32_t);
const void* span16_subspan(const void*, uint32_t, uint32_t);
uint16_t span8_subscript(const void*, uint64_t);
uint16_t span16_subscript(const void*, uint64_t);
const void* span8_data(const void*);
const void* span16_data(const void*);
bool StringBuilder_isEmpty(const void*);
uint32_t StringBuilder_length(const void*);
void* StringBuilder_view(const void*);
const void* String_span8(const void*);
const void* String_span16(const void*);
const void* StringView_span8(const void*);
const void* StringView_span16(const void*);
void* StringView_toStringWithoutCopying(const void*);
const void* StringView_fromString(const void*);
const void* StringView_new(void);
const void* StringView_new_copy(const void*);
const void* StringView_new_span16(const void*);
const void* StringView_substring(const void*, unsigned, unsigned);
void StringView_destroy(const void*);
const void* StringView_upconvertedCharacters(const void*);
void UpconvertedCharactersWithSize_destroy(const void*);
void* TextRun_fromString(const void*, float, float, bool, bool);
void* TextRun_fromStringView(const void*, float, float, bool, bool);
void* TextRun_isolatedCopy(const void*);
void* TextRun_subRun(const void*, uint32_t, uint32_t);
void TextRun_destroy(const void*);
uint16_t TextRun_subscript(const void*, uint32_t);
const void* String_new();
const void* String_emptyString();
const void* String_new_latin1(const char*);
const void* String_makeString(const void*, const void*);
const void* String_new_copy(const void*);
const void* String_new_span(const void*);
const void* String_new_utf16(const uint16_t*, uint32_t);
void StringWrapper_destroy(const void*);
const void* WTF_span_from_uchar(uint16_t);
void CharSpanWrapper8_destroy(const void*);
void CharSpanWrapper16_destroy(const void*);
void* StringBuilder_new();
void StringBuilder_destroy(const void*);
void StringBuilder_append_UChar(void*, uint16_t);
void StringBuilder_append_UChar32(void*, int32_t);
void StringBuilder_reserveCapacity(void*, uint32_t);
void StringBuilder_append_String(void*, const void*);
void StringBuilder_append_StringView(void*, const void*);
void StringBuilder_appendSubstring(void*, const void*, uint32_t, uint32_t);
void StringBuilder_append_literal(void*, const char*);
const void* StringBuilder_toString(void*);
void Length_destroy(const void*);
struct LengthRaw Length_raw(const void*);
const void* Length_new_from_raw(struct LengthRaw);

void CalculationValue_ref(const void*);
void CalculationValue_deref(const void*);
double CalculationValue_evaluate(const void*, double percent_resolution_length);
bool CalculationValue_eq(const void*, const void*);
const void* FloatRect_new(float x, float y, float width, float height);
void FloatRect_destroy(const void*);
const void* Expansion_new(uint8_t left, uint8_t right, float horizontal_expansion);
void Expansion_destroy(const void*);
const void* Text_new(
    uint64_t start,
    uint64_t length,
    uint32_t partially_visible_content_length,
    bool has_partially_visible_content_length,
    const void* original_content,
    const void* adjusted_content_to_render,
    bool has_hyphen);
void* CachedLineBreakIteratorFactory_new(
    const void* string_view,
    const void* locale,
    uint8_t mode,
    uint8_t content_analysis);
void CachedLineBreakIteratorFactory_destroy(const void*);
void* CachedLineBreakIteratorFactory_stringView(const void*);
uint8_t CachedLineBreakIteratorFactory_mode(const void*);
const void* CachedLineBreakIteratorFactory_get(const void*);
void* CachedLineBreakIteratorFactory_priorContext(void*);
int64_t CachedTextBreakIterator_following(const void*, uint32_t);
uint32_t PriorContext_length(const void*);
uint16_t PriorContext_lastCharacter(const void*);
uint16_t PriorContext_secondToLastCharacter(const void*);
void PriorContext_set(void*, uint16_t, uint16_t);
const void* EnclosingTopAndBottom_new(float top, float bottom);
void EnclosingTopAndBottom_destroy(const void*);
const void* InlineDisplayBox_new(
    const void* layout_box,
    const void* unflipped_visual_rect,
    const void* ink_overflow,
    uint64_t line_index,
    const void* expansion,
    uint8_t bidi_level,
    uint8_t type,
    bool has_content,
    uint8_t position_within_inline_level_box,
    bool is_fully_truncated,
    const void* text);
void InlineDisplayBox_destroy(const void*);
const void* InlineDisplayLine_new(
    uint64_t first_box_index,
    uint64_t box_count,
    const void* line_box_rect,
    const void* line_box_logical_rect,
    const void* scrollable_overflow,
    const void* content_overflow,
    const void* ink_overflow,
    const void* enclosing_logical_top_and_bottom,
    float alignment_baseline,
    float content_logical_left,
    float content_logical_left_ignoring_inline_direction,
    float content_logical_width,
    uint8_t baseline_type,
    bool is_left_to_right_direction,
    bool is_horizontal,
    bool is_first_after_page_break,
    bool is_fully_truncated_in_block_direction,
    bool has_content_after_ellipsis_box,
    const void* ellipsis);
void InlineLayoutResult_displayContent_addLine(void* inline_layout_result, const void* line);
void InlineLayoutResult_displayContent_addBox(void* inline_layout_result, const void* box);
void InlineLayoutResult_setRange(void* inline_layout_result, uint8_t range);
const void* TextUtil_ellipsisTextInInlineDirection(bool is_horizontal);
const void* Ellipsis_new(uint8_t type, float x, float y, float width, float height, const void* text);
void Ellipsis_destroy(const void*);
struct WordBreakLeftRaw TextUtil_breakWord(
    const void* inline_text_box,
    uint64_t start_position,
    uint64_t length,
    float text_width,
    float available_width,
    float content_logical_left,
    const void* font_cascade);
uint64_t TextUtil_firstUserPerceivedCharacterLength(
    const void* inline_text_box, uint64_t start_position, uint64_t length);
struct EnclosingAscentDescentRaw TextUtil_enclosingGlyphBoundsForText(
    const void* text_content_raw, const void* style_raw);
float TextUtil_hyphenWidth(const void*);
bool AtomString_isNull(const void*);
bool AtomString_isEmpty(const void*);
bool AtomString_eq(const void*, const void*);
uint32_t AtomString_length(const void*);
uint32_t AtomString_hash(const void*);
int32_t String_previousOffsetForCaret(const void*, int32_t);
int32_t String_previousOffsetForBackwardDeletion(const void*, int32_t);
int32_t String_nextOffsetForCaret(const void*, int32_t);
void AtomString_destroy(const void*);
const void* AtomString_nullAtom();
const void* AtomString_string(const void*);
const void* InlineItemsBuilder_inlineContentCache(const void*);
const void* InlineItemsBuilder_root(const void*);
const void* InlineItemsBuilder_securityOrigin(const void*);
const void* ElementBox_firstChild(const void*);
const void* ElementBox_lastChild(const void*);
const void* ElementBox_firstInFlowChild(const void*);
bool ElementBox_isListMarkerImage(const void*);
bool ElementBox_isListMarkerOutside(const void*);
bool ElementBox_isListMarkerInsideList(const void*);
void* ElementBox_rendererForIntegration(const void*);
bool ElementBox_hasOutOfFlowChild(const void*);
void ElementBox_setBaselineForIntegration(const void*, int32_t);
bool ElementBox_hasBaselineForIntegration(const void*);
int32_t ElementBox_baselineForIntegration(const void*);
void* RenderObject_previousSibling(const void*);
void* RenderObject_nextSibling(const void*);
void* RenderObject_nextInPreOrder(const void*, const void* stayWithin);
void* RenderObject_nextInPreOrderAfterChildren(const void*);
void* RenderObject_previousInFlowSibling(const void*);
void* RenderObject_nextInFlowSibling(const void*);
void* RenderObject_enclosingLayer(const void*);
bool RenderObject_useDarkAppearance(const void*);
bool RenderObject_isRenderElement(const void*);
bool RenderObject_isRenderTable(const void*);
bool RenderObject_isRenderTableSection(const void*);
bool RenderObject_isRenderTableRow(const void*);
bool RenderObject_isRenderTableCol(const void*);
bool RenderObject_isRenderTableCell(const void*);
bool RenderObject_isRenderGrid(const void*);
bool RenderObject_isRenderMultiColumnSet(const void*);
bool RenderObject_isDocumentElementRenderer(const void*);
bool RenderObject_isBody(const void*);
bool RenderObject_isHTMLMarquee(const void*);
bool RenderObject_everHadLayout(const void*);
bool RenderObject_childrenInline(const void*);
bool RenderObject_isPositioned(const void*);
bool RenderObject_isInFlowPositioned(const void*);
bool RenderObject_isAbsolutelyPositioned(const void*);
bool RenderObject_isRelativelyPositioned(const void*);
bool RenderObject_isStickilyPositioned(const void*);
bool RenderObject_shouldUsePositionedClipping(const void*);
bool RenderObject_hasReflection(const void*);
bool RenderObject_hasOutlineAutoAncestor(const void*);
bool RenderObject_paintContainmentApplies(const void*);
bool RenderObject_hasSVGTransform(const void*);
bool RenderObject_needsPositionedMovementLayout(const void*);
bool RenderObject_needsSimplifiedNormalFlowLayoutOnly(const void*);
bool RenderObject_outOfFlowChildNeedsStaticPositionLayout(const void*);
bool RenderObject_hasPotentiallyScrollableOverflow(const void*);
bool RenderObject_isAnonymousBlock(const void*);
bool RenderObject_isBlockBox(const void*);
bool RenderObject_isBlockLevelBox(const void*);
bool RenderObject_isBlockContainer(const void*);
bool RenderObject_isAtomicInlineLevelBox(const void*);
bool RenderObject_beingDestroyed(const void*);
bool RenderObject_isSkippedContent(const void*);
bool RenderObject_renderTreeBeingDestroyed(const void*);
bool RenderObject_isRooted(const void*);
bool RenderObject_preservesNewline(const void*);
bool RenderObject_capturedInViewTransition(const void*);
bool RenderObject_effectiveCapturedInViewTransition(const void*);
bool RenderObject_participatesInPreserve3D(const void*);
bool RenderObject_isAnonymousForPercentageResolution(const void*);
bool RenderObject_hasTransformRelatedProperty(const void*);
bool RenderObject_isTransformed(const void*);
bool RenderObject_hasTransformOrPerspective(const void*);
void* RenderObject_enclosingBox(const void*);
void* RenderObject_enclosingBoxModelObject(const void*);
bool RenderObject_fragmentedFlowState(const void*);
void* RenderMultiColumnFlow_findColumnSpannerPlaceholder(const void*, const void*);
unsigned LayerFragments_size(const void*);
void LayerFragments_append(void*, int32_t, int32_t, int32_t, int32_t, int32_t, int32_t);
void RenderObject_setFragmentedFlowStateIncludingDescendants(void*, bool, bool);
bool RenderObject_isLegacyRenderSVGHiddenContainer(const void*);
bool RenderObject_isRenderOrLegacyRenderSVGRoot(const void*);
bool RenderObject_isSVGRenderer(const void*);
void RenderObject_invalidateCachedBoundaries(void*);
bool RenderObject_hasIntrinsicAspectRatio(const void*);
bool RenderObject_isAnonymous(const void*);
bool RenderObject_isFloating(const void*);
bool RenderObject_isOutOfFlowPositioned(const void*);
bool RenderObject_isFixedPositioned(const void*);
bool RenderObject_isRenderText(const void*);
bool RenderObject_isRenderLineBreak(const void*);
bool RenderObject_isRenderIFrame(const void*);
bool RenderObject_isLegacyRenderSVGRoot(const void*);
bool RenderObject_isRenderSVGText(const void*);
bool RenderObject_isRenderHTMLCanvas(const void*);
bool RenderObject_isRenderListBox(const void*);
bool RenderObject_isRenderListItem(const void*);
bool RenderObject_isRenderListMarker(const void*);
bool RenderObject_isRenderBlockFlow(const void*);
bool RenderObject_isRenderFlexibleBox(const void*);
bool RenderObject_isRenderBlock(const void*);
bool RenderObject_isRenderInline(const void*);
bool RenderObject_isRenderBox(const void*);
bool RenderObject_isImage(const void*);
bool RenderObject_isFieldset(const void*);
bool RenderObject_isLegend(const void*);
bool RenderObject_shouldPaintSelectionGaps(const void*);
void* RenderObject_previousInPreOrder(const void*);
void* RenderBox_parentBox(const void*);
void* RenderBox_enclosingFloatPaintingLayer(const void*);
bool RenderBox_hasStretchedLogicalHeight(const void*);
bool RenderObject_isBR(const void*);
bool RenderObject_isLineBreakOpportunity(const void*);
bool RenderObject_isRenderTextOrLineBreak(const void*);
bool RenderObject_isRenderView(const void*);
void* RenderObject_scion(const void*);
bool RenderObject_isInline(const void*);
bool RenderObject_isReplacedOrInlineBlock(const void*);
bool RenderObject_isHorizontalWritingMode(const void*);
bool RenderObject_isRenderFragmentedFlow(const void*);
void* RenderObject_enclosingFragmentedFlow(const void*);
bool RenderObject_isExcludedFromNormalLayout(const void*);
bool RenderObject_isExcludedAndPlacedInBorder(const void*);
bool RenderObject_hasLayer(const void*);
bool RenderObject_hasVisibleBoxDecorations(const void*);
bool RenderObject_needsLayout(const void*);
bool RenderObject_selfNeedsLayout(const void*);
bool RenderObject_needsPositionedMovementLayoutOnly(const void*);
bool RenderObject_posChildNeedsLayout(const void*);
bool RenderObject_needsSimplifiedNormalFlowLayout(const void*);
bool RenderObject_normalChildNeedsLayout(const void*);
bool RenderObject_preferredLogicalWidthsDirty(const void*);
bool RenderObject_hasNonVisibleOverflow(const void*);
void* RenderObject_view(const void*);
void* RenderObject_document(const void*);
void* RenderObject_frame(const void*);
void* RenderObject_page(const void*);
void* RenderObject_settings(const void*);
void* RenderObject_container(const void*);
void RenderObject_setPreferredLogicalWidthsDirty(void*, bool, bool);
bool RenderObject_isComposited(const void*);
int32_t RenderObject_minPreferredLogicalWidth(const void*);
int32_t RenderObject_maxPreferredLogicalWidth(const void*);
bool RenderObject_isInFlow(const void*);
bool RenderObject_isRenderDeprecatedFlexibleBox(const void*);
bool RenderObject_isFlexibleBoxIncludingDeprecated(const void*);
bool RenderObject_isSkippedContentForLayout(const void*);
bool RenderObject_isSkippedContentRoot(const void*);
bool RenderObject_isDescendantOf(const void*, const void* ancestor);
void RenderObject_mapLocalToContainer(const void*, const void* ancestorContainer, void* transformState, uint8_t mode, bool* wasFixed);
bool RenderObject_isRenderWidget(const void*);
bool RenderObject_isRenderSVGTextPath(const void*);
bool RenderObject_isRenderReplaced(const void*);
bool RenderObject_isRenderBoxModelObject(const void*);
bool RenderObject_isRenderLayerModelObject(const void*);
bool RenderObject_isRenderQuote(const void*);
bool RenderObject_isRenderCounter(const void*);
bool RenderObject_isHR(const void*);
void RenderQuote_setNeedsTextUpdate(void*);
bool RenderObject_isRenderDetailsMarker(const void*);
bool RenderObject_isRenderEmbeddedObject(const void*);
bool RenderObject_isRenderFileUploadControl(const void*);
bool RenderObject_isRenderMultiColumnSpannerPlaceholder(const void*);
void* RenderMultiColumnSpannerPlaceholder_spanner(const void*);
bool RenderObject_isRenderFrame(const void*);
bool RenderObject_isRenderFrameSet(const void*);
bool RenderObject_isRenderMedia(const void*);
bool RenderObject_isRenderMenuList(const void*);
bool RenderObject_isRenderMeter(const void*);
bool RenderObject_isRenderButton(const void*);
bool RenderObject_isRenderImage(const void*);
bool RenderObject_isRenderTextFragment(const void*);
bool RenderObject_isRenderFragmentContainer(const void*);
bool RenderObject_isRenderViewTransitionContainer(const void*);
bool RenderObject_isRenderReplica(const void*);
bool RenderObject_isRenderTableCaption(const void*);
bool RenderObject_isRenderTextControl(const void*);
bool RenderObject_isRenderTextControlMultiLine(const void*);
bool RenderObject_isRenderTextControlSingleLine(const void*);
bool RenderObject_isRenderSearchField(const void*);
bool RenderObject_isRenderVideo(const void*);
bool RenderObject_isRenderTextControlInnerBlock(const void*);
bool RenderObject_isRenderViewTransitionCapture(const void*);
bool RenderObject_isRenderMultiColumnFlow(const void*);
bool RenderObject_isRenderScrollbarPart(const void*);
bool RenderObject_isRenderMathMLFenced(const void*);
bool RenderObject_isRenderSVGModelObject(const void*);
bool RenderObject_isRenderSVGBlock(const void*);
bool RenderObject_isRenderSVGRoot(const void*);
bool RenderObject_isRenderSVGContainer(const void*);
bool RenderObject_isRenderSVGViewportContainer(const void*);
bool RenderObject_isRenderSVGShape(const void*);
bool RenderObject_isRenderSVGInline(const void*);
bool RenderObject_isRenderSVGInlineText(const void*);
bool RenderObject_isRenderSVGForeignObject(const void*);
bool RenderObject_isRenderSVGGradientStop(const void*);
bool RenderObject_isRenderSVGHiddenContainer(const void*);
bool RenderObject_isRenderSVGResourceMarker(const void*);
bool RenderObject_isRenderOrLegacyRenderSVGShape(const void*);
bool RenderObject_isRenderOrLegacyRenderSVGForeignObject(const void*);
bool RenderObject_isRenderOrLegacyRenderSVGModelObject(const void*);
bool RenderObject_isRenderCombineText(const void*);
uint8_t RenderObject_selectionState(const void*);
void RenderObject_setSelectionState(void*, uint8_t);
void RenderObject_setPreviousSibling(void* p, void* previous);
void RenderObject_setNextSibling(void* p, void* next);
void RenderObject_setParent(void* p, void* parent);
void RenderObject_setNormalChildNeedsLayoutBit(void*, bool);
void RenderObject_setNeedsSimplifiedNormalFlowLayoutBit(void*, bool);
bool RenderObject_isSetNeedsLayoutForbidden(const void*);
void RenderObject_setNeedsLayout(void*, uint8_t);
void RenderObject_clearNeedsLayout(void*, bool);
void* RenderObject_containingBlock(const void*);
const void* RenderObject_style(const void*);
void* RenderObject_layoutBox(void*);
void* RenderObject_parent(void*);
void* RenderView_frameView(const void*);
void* RenderView_layoutState(void*);
void* RenderView_compositor(void*);
bool RenderView_usesCompositing(const void*);
bool RenderLayerCompositor_usesCompositing(const void* p);
bool RenderLayerCompositor_hasContentCompositingLayers(const void*);
void RenderLayerCompositor_rootOrBodyStyleChanged(void*, void*, const void*);
void RenderLayerCompositor_rootBackgroundColorOrTransparencyChanged(void*);
void RenderLayerCompositor_repaintCompositedLayers(void*);
void RenderLayerCompositor_setIsInWindow(void*, bool);
bool RenderLayoutState_isPaginated(const void*);
int32_t RenderLayoutState_pageLogicalOffset(const void*, void*, int32_t);
int32_t RenderLayoutState_pageLogicalHeight(const void*);
bool RenderLayoutState_pageLogicalHeightChanged(const void*);
void* RenderLayoutState_lineGrid(const void*);
struct LayoutSizeRaw RenderLayoutState_lineGridOffset(const void*);
struct LayoutSizeRaw RenderLayoutState_lineGridPaginationOrigin(const void*);
struct LayoutSizeRaw RenderLayoutState_paintOffset(const void*);
struct LayoutSizeRaw RenderLayoutState_layoutOffset(const void*);
struct LayoutSizeRaw RenderLayoutState_pageOffset(const void*);
bool RenderLayoutState_needsBlockDirectionLocationSetBeforeLayout(const void*);
struct LayoutRectRaw RenderLayoutState_clipRect(const void*);
bool RenderLayoutState_isClipped(const void*);
void RenderLayoutState_setLineClamp(void* p, struct OptionalLineClampRaw lineClamp);
void RenderLayoutState_setLegacyLineClamp(void* p, struct OptionalLegacyLineClampRaw legacyLineClamp);
struct OptionalRepaintRectsRaw RenderObject_computeVisibleRectsInContainer(const void*, struct RepaintRectsRaw, const void*, struct VisibleRectContextRaw);
struct LayoutRectRaw RenderObject_absoluteClippedOverflowRectForRepaint(const void*);
struct LayoutRectRaw RenderObject_clippedOverflowRect(const void*, const void* repaintContainer, struct VisibleRectContextRaw);
void GlyphDisplayListCacheInlineDisplay_remove(const void*);
void RenderBox_scrollLayerToYPosition(void*, int32_t, const void*);
struct LayoutBoxExtentRaw RenderStyle_imageOutsets(const void*, const void* image);
uint8_t StyleReflection_direction(const void*);
const void* StyleReflection_offset(const void*);
const void* StyleReflection_mask(const void*);
bool FillLayer_imagesAreLoaded(const void*, const void* renderer);
void* HTMLImageElement_associatedMapElement(const void*);
bool HTMLMapElement_mapMouseEvent(void*, int32_t x, int32_t y, int32_t width, int32_t height, void** innerNode);
void* HTMLAreaElement_computePathForFocusRing(const void*, int32_t width, int32_t height);
void* HTMLAreaElement_imageElement(const void*);
void Element_setScrollLeft(void*, int32_t);
void Element_setScrollTop(void*, int32_t);
void* RenderTable_createAnonymousWithParentRenderer(const void* parent);
void* RenderTableSection_createAnonymousWithParentRenderer(const void* parent);
void* RenderTableRow_createAnonymousWithParentRenderer(const void* parent);
void* RenderTableCell_createAnonymousWithParentRenderer(const void* parent);
void RenderBox_scrollLayerToXPosition(void*, int32_t, const void*);
void RenderBox_setLayerScrollPosition(void*, int32_t x, int32_t y, const void*);
bool RenderBox_hasRelativeLogicalWidth(const void*);
void BoxTree_destroy(void*);
bool TextBreakingPositionCache_get(const void* text, const void* style, const void* securityOrigin, const uint64_t** positions, uint64_t* count);
void TextBreakingPositionCache_set(const void* text, const void* style, const void* securityOrigin, const uint64_t* positions, uint64_t count);
struct OptionalLineClampRaw RenderLayoutState_lineClamp(const void*);
struct OptionalLegacyLineClampRaw RenderLayoutState_legacyLineClamp(const void*);
struct OptionalTextBoxTrimRaw RenderLayoutState_textBoxTrim(const void*);
void RenderLayoutState_setTextBoxTrim(void* p, struct OptionalTextBoxTrimRaw);
void RenderLayoutState_pushBlockStartTrimming(void*, bool);
struct OptionalBool RenderLayoutState_blockStartTrimming(const void*);
void RenderLayoutState_popBlockStartTrimming(void*);
bool RenderLayoutState_hasTextBoxTrimStart(const void*);
bool RenderLayoutState_hasTextBoxTrimEnd(const void* p, const void* candidate_raw);
void* LocalFrame_document(const void*);
const void* LocalFrame_editor(const void*);
bool LocalFrame_shouldUsePrintingLayout(const void*);
float LocalFrame_frameScaleFactor(const void*);
void* LocalFrame_view(const void* p);
void* LocalFrame_eventHandler(void*);
void* LocalFrame_selection(void*);
void* LocalFrame_rootFrame(const void*);
void LocalFrameViewLayoutContext_scheduleLayout(void*);
void LocalFrameViewLayoutContext_scheduleSubtreeLayout(void*, void*);
void LocalFrameViewLayoutContext_layout(void*);
void RenderLayerCompositor_widgetDidChangeSize(void*, void*);
bool RenderLayerCompositor_hasAcceleratedCompositing(const void*);
struct LayoutRectRaw RenderLayer_childrenClipRect(const void*);
struct OptionalLayoutRectRaw RenderLayer_cachedClippedOverflowRect(const void*);
void* RenderLayer_enclosingOverflowClipLayer(const void*, bool includeSelf);
void RenderLayer_perspectiveOrigin(const void*, float* x, float* y);
void* RenderLayer_transform(const void*);
uint8_t RenderLayer_repaintStatus(const void*);
void RenderLayer_setRepaintStatus(void*, uint8_t);
bool RenderLayer_hasVisibleContent(const void*);
bool LocalFrameViewLayoutContext_isInLayout(const void*);
bool LocalFrameViewLayoutContext_isInRenderTreeLayout(const void*);
bool LocalFrameViewLayoutContext_needsSkippedContentLayout(const void*);
void* LocalFrameViewLayoutContext_subtreeLayoutRoot(const void*);
bool LocalFrameViewLayoutContext_needsFullRepaint(const void*);
void* LocalFrameViewLayoutContext_layoutState(const void*);
bool LocalFrameViewLayoutContext_isPaintOffsetCacheEnabled(const void*);
void LocalFrameViewLayoutContext_checkLayoutState(void*);
struct LayoutSizeRaw LocalFrameViewLayoutContext_layoutDelta(const void*);
void LocalFrameViewLayoutContext_addLayoutDelta(void*, struct LayoutSizeRaw);
bool LocalFrameViewLayoutContext_layoutDeltaMatches(void*, struct LayoutSizeRaw);
void* LocalFrameViewLayoutContext_updateScrollInfoAfterLayoutTransactionIfExists(void*);
int UpdateScrollInfoAfterLayoutTransaction_nestedCount(const void*);
void* LocalFrameViewLayoutContext_updateScrollInfoAfterLayoutTransaction(void*);
void UpdateScrollInfoAfterLayoutTransaction_setNestedCount(void*, int);
void UpdateScrollInfoAfterLayoutTransaction_addBlock(void*, void*);
uint64_t UpdateScrollInfoAfterLayoutTransaction_blockCount(const void*);
void UpdateScrollInfoAfterLayoutTransaction_takeBlocks(void*, void**);
bool UpdateScrollInfoAfterLayoutTransaction_blocksIsEmpty(const void*);
bool LocalFrameViewLayoutContext_hasBoxesNeedingTransformUpdateAfterContainerLayout(const void*);
uint32_t LocalFrameViewLayoutContext_layoutIdentifier(const void*);
bool LocalFrameViewLayoutContext_pushLayoutState(void*, void*, struct LayoutSizeRaw, int32_t, bool);
void LocalFrameViewLayoutContext_popLayoutState(void*);
void LocalFrameViewLayoutContext_disablePaintOffsetCache(void*);
void LocalFrameViewLayoutContext_enablePaintOffsetCache(void*);
void* LocalFrameView_frame(const void*);
void* LocalFrameView_renderView(const void*);
void* LocalFrameView_layoutContext(const void*);
bool LocalFrameView_needsLayout(const void*);
void LocalFrameView_setNeedsOneShotDrawingSynchronization(void*);
void LocalFrameView_recalculateScrollbarOverlayStyle(void*);
bool LocalFrameView_isTransparent(const void*);
struct ColorRaw LocalFrameView_baseBackgroundColor(const void*);
void LocalFrameView_updateExtendBackgroundIfNecessary(void*);
bool LocalFrameView_hasExtendedBackgroundRectForPainting(const void*);
struct IntRectRaw LocalFrameView_extendedBackgroundRectForPainting(const void*);
struct FloatSizeRaw LocalFrameView_sizeForCSSDefaultViewportUnits(const void*);
struct IntRectRaw LocalFrameView_windowClipRect(const void*);
struct OptionalLayoutRectRaw LocalFrameView_visualViewportOverrideRect(const void*);
struct LayoutRectRaw LocalFrameView_fixedScrollableAreaBoundsInflatedForScrolling(const void*, struct LayoutRectRaw);
struct LayoutRectRaw LocalFrameView_layoutViewportRect(const void*);
struct LayoutRectRaw LocalFrameView_rectForFixedPositionLayout(const void*);
void LocalFrameView_setCannotBlitToWindow(void*);
void LocalFrameView_setContentIsOpaque(void*, bool);
float LocalFrameView_frameScaleFactor(const void*);
struct LayoutPointRaw LocalFrameView_scrollPositionForFixedPosition(const void*);
struct FloatPointRaw LocalFrameView_positionForRootContentLayer(const void*);
void LocalFrameView_addSlowRepaintObject(void*, void*);
void LocalFrameView_removeSlowRepaintObject(void*, void*);
bool LocalFrameView_hasSlowRepaintObject(const void*, const void*);
void LocalFrameView_addViewportConstrainedObject(void*, void*);
void LocalFrameView_removeViewportConstrainedObject(void*, void*);
bool LocalFrameView_fixedElementsLayoutRelativeToFrame(const void*);
bool LocalFrameView_speculativeTilingEnabled(const void*);
void LocalFrameView_setPaintBehavior(void*, uint32_t);
uint32_t LocalFrameView_paintBehavior(const void*);
struct LayoutPointRaw LocalFrameView_scrollPositionRespectingCustomFixedPosition(const void*);
void LocalFrameView_topContentDirectionDidChange(void*);
struct PaginationRaw LocalFrameView_pagination(const void*);
bool LocalFrameView_hasFlippedBlockRenderers(const void*);
void LocalFrameView_setHasFlippedBlockRenderers(void*, bool);
void LocalFrameView_addTrackedRepaintRect(void*, struct FloatRectRaw);
struct OptionalFloatRectRaw LocalFrameView_viewExposedRect(const void*);
void LocalFrameView_updateScrollbarSteps(void*);
void LocalFrameView_scrollbarWidthChanged(void*, uint8_t);
bool LocalFrameView_layerAccessPrevented(const void*);
bool LocalFrameView_useSlowRepaintsIfNotOverlapped(const void*);
void LocalFrameView_repaintContentRectangle(void*, struct IntRectRaw);
void RenderObject_localTransform(const void*, double*);
void RenderObject_localToParentTransform(const void*, double*);
void RenderObject_objectBoundingBox(const void*, float*);
void RenderObject_strokeBoundingBox(const void*, float*);
void RenderObject_repaintRectInLocalCoordinates(const void*, bool, float*);
void RenderObject_setNeedsTransformUpdate(void*);
void RenderObject_repaint(const void*, bool);
void RenderSVGText_setNeedsPositioningValuesUpdate(void*);
void RenderSVGText_setNeedsTextMetricsUpdate(void*);
void* RenderObject_node(const void*);
void* RenderObject_nonPseudoNode(const void*);
bool RenderObject_isPseudoElement(const void*);
void RenderElement_layout(void*);
void* RenderElement_element(const void*);
void* RenderElement_firstChild(const void*);
void* RenderElement_lastChild(const void*);
void* RenderElement_selectionPseudoStyle(const void*);
bool RenderElement_canContainFixedPositionObjects(const void*);
bool RenderElement_canContainAbsolutelyPositionedObjects(const void*);
bool RenderElement_shouldApplyLayoutContainment(const void*);
bool RenderElement_shouldApplySizeContainment(const void*);
const void* RenderElement_spellingErrorPseudoStyle(const void*);
const void* RenderElement_grammarErrorPseudoStyle(const void*);
void RenderElement_removeLayers(void*);
void RenderElement_moveLayers(void*, void*);
void RenderElement_setChildNeedsLayout(void* p, uint8_t mark_parents);
void RenderElement_paint(void*, void*, struct LayoutPointRaw);
void RenderElement_paintAsInlineBlock(void*, void*, struct LayoutPointRaw);
bool RenderElement_hasBackground(const void*);
bool RenderElement_hasClipPath(const void*);
bool RenderElement_hasOutline(const void*);
bool RenderElement_hasSelfPaintingLayer(const void*);
bool RenderElement_checkForRepaintDuringLayout(const void*);
bool RenderElement_hasContinuationChainNode(const void*);
void RenderElement_setHasContinuationChainNode(void*, bool);
void RenderElement_setVisibleInViewportState(void*, uint8_t state);
bool RenderElement_isContinuation(const void*);
bool RenderElement_isFirstLetter(const void*);
bool RenderElement_shouldApplyStyleContainment(const void*);
bool RenderElement_createsNewFormattingContext(const void*);
void RenderElement_setStyle(void*, const void* style, uint8_t minimalStyleDifference);
void* RenderElement_firstChildSlow(const void*);
void* RenderElement_lastChildSlow(const void*);
void RenderElement_layoutIfNeeded(void*);
bool RenderElement_isWritingModeRoot(const void*);
bool RenderElement_areCursorsEqual(const void*, const void*);
const void* RenderElement_firstLineStyle(const void*);
int32_t RenderBox_x(const void*);
int32_t RenderBox_y(const void*);
void RenderBox_repaintOverhangingFloats(void*, bool);
int32_t RenderBox_width(const void*);
int32_t RenderBox_height(const void*);
bool RenderBox_hasTrimmedMargin(const void*, bool, uint8_t);
void RenderBox_setX(void*, int32_t);
void RenderBox_setY(void*, int32_t);
void* RenderBox_firstChildBox(const void*);
void* RenderBox_previousSiblingBox(const void*);
void* RenderBox_nextSiblingBox(const void*);
int32_t RenderBox_marginBefore(const void*, const void*);
int32_t RenderBox_marginAfter(const void*, const void*);
int32_t RenderBox_marginTop(const void*);
void RenderBox_setMarginTop(void*, int32_t);
int32_t RenderBox_marginBottom(const void*);
void RenderBox_setMarginBottom(void*, int32_t);
int32_t RenderBox_marginLeft(const void*);
void RenderBox_setMarginLeft(void*, int32_t);
int32_t RenderBox_marginRight(const void*);
void RenderBox_setMarginRight(void*, int32_t);
void RenderBox_setMarginBefore(void*, int32_t, const void*);
void RenderBox_setMarginAfter(void*, int32_t, const void*);
void RenderBox_layout(void*);
int32_t RenderBox_minPreferredLogicalWidth(const void*);
bool RenderBox_isSelfCollapsingBlock(const void*);
int32_t RenderBox_maxPreferredLogicalWidth(const void*);
void RenderBox_clearOverridingContainingBlockContentSize(void*);
void RenderBox_clearOverridingContentSize(void*);
void RenderBox_setOverridingLogicalHeight(void*, int32_t);
void RenderBox_setOverridingLogicalWidth(void*, int32_t);
void RenderBox_clearOverridingLogicalHeight(void*);
void RenderBox_clearOverridingLogicalWidth(void*);
void RenderBox_setOverridingLogicalWidthLength(void*, const void*);
void RenderBox_clearOverridingLogicalWidthLength(void*);
void RenderBox_clearOverridingLogicalHeightLength(void*);
void RenderBox_setOverridingLogicalHeightLength(void*, const void*);
void RenderBox_computeAndSetBlockDirectionMargins(void*, const void*);
void RenderBox_repaintDuringLayoutIfMoved(void*, struct LayoutRectRaw);
bool RenderBox_shrinkToAvoidFloats(const void*);
struct OptionalLayoutUnitRaw RenderBox_inlineBlockBaseline(const void*, bool);
bool RenderBox_avoidsFloats(const void*);
bool RenderBox_isUnsplittableForPagination(const void*);
bool RenderBox_canHaveOutsideFragmentRange(const void*);
void RenderBox_borderBoxRectInFragment(const void*, const void*, bool, int32_t*);
bool RenderBox_needsLayoutAfterFragmentRangeChange(const void*);
void RenderBox_scrollPosition(const void*, int32_t*, int32_t*);
int32_t RenderBox_logicalWidth(const void*);
int32_t RenderBox_logicalHeight(const void*);
void RenderBox_flipForWritingModeForChild(const void*, const void*, int32_t, int32_t, int32_t*, int32_t*);
int32_t RenderBox_offsetFromLogicalTopOfFirstPage(const void*);
void RenderBox_computeLogicalHeight(const void*, int32_t, int32_t, int32_t*);
void RenderBox_markForPaginationRelayoutIfNeeded(void*);
void RenderBox_flipForWritingMode(const void*, int32_t*);
int32_t RenderBox_availableLogicalWidth(const void*);
int32_t RenderBox_logicalLeft(const void*);
struct LayoutPointRaw RenderBox_location(const void*);
void RenderBox_setLocation(void* p, int32_t x, int32_t y);
void RenderBox_move(void* p, int32_t dx, int32_t dy);
struct LayoutRectRaw RenderBox_frameRect(const void*);
void RenderBox_addLayoutOverflow(void*, struct LayoutRectRaw);
void RenderBox_addVisualOverflow(void* p, struct LayoutRectRaw);
int32_t RenderBox_contentWidth(const void*);
int32_t RenderBox_contentHeight(const void*);
int32_t RenderBox_contentLogicalSize_width(const void*);
int32_t RenderBox_contentLogicalSize_height(const void*);
int32_t RenderBox_paddingBoxWidth(const void*);
int32_t RenderBox_paddingBoxHeight(const void*);
int32_t RenderBox_paddingBoxRectIncludingScrollbar_width(const void*);
int32_t RenderBox_paddingBoxRectIncludingScrollbar_height(const void*);
int32_t RenderBox_paddingBoxRectIncludingScrollbar_x(const void*);
int32_t RenderBox_paddingBoxRectIncludingScrollbar_y(const void*);
int32_t RenderBox_marginStart(const void*, const void*);
int32_t RenderBox_marginEnd(const void*, const void*);
struct LayoutRectRaw RenderBox_logicalVisualOverflowRectForPropagation(const void* p, const void* style_raw);
struct LayoutRectRaw RenderBox_visualOverflowRectForPropagation(const void* p, const void* parent_style_raw);
struct LayoutRectRaw RenderBox_layoutOverflowRectForPropagation(const void* p, const void* style_raw);
bool RenderBox_needsPreferredWidthsRecalculation(const void*);
bool RenderBox_hasRelativeDimensions(const void*);
bool RenderBox_hasRelativeLogicalHeight(const void*);
bool RenderBox_isFlexItem(const void*);
const void* RenderBox_shapeOutsideInfo(const void*);
bool RenderBox_shouldTrimChildMarginForBox(const void*, uint8_t, const void*);
int32_t RenderBoxModelObject_paddingStart(const void*);
int32_t RenderBoxModelObject_paddingEnd(const void*);
int32_t RenderBoxModelObject_borderStart(const void*);
int32_t RenderBoxModelObject_borderEnd(const void*);
int32_t RenderBoxModelObject_borderAndPaddingBefore(const void*);
int32_t RenderBoxModelObject_borderAndPaddingAfter(const void*);
int32_t RenderBoxModelObject_baselinePosition(const void*, uint8_t, bool, uint8_t, uint8_t);
void* RenderBoxModelObject_inlineContinuation(const void*);
bool RenderFlexibleBox_avoidsFloats(const void*);
void RenderFlexibleBox_setCachedFlexItemIntrinsicContentLogicalHeight(void*, const void*, int32_t);
bool RenderListMarker_isInside(const void*);
void* RenderListMarker_listItem(void*);
struct IntRectRaw RenderText_linesBoundingBox(const void*);
const void* RenderText_firstLineStyle(const void*);
void* RenderText_textNode(const void*);
const void* RenderText_text(const void*);
const void* RenderText_spellingErrorPseudoStyle(const void*);
const void* RenderText_grammarErrorPseudoStyle(const void*);
void RenderText_setNeedsVisualReordering(void*);
uint32_t RenderText_countRenderedCharacterOffsetsUntil(const void*, uint32_t);
void RenderLayer_addBlockSelectionGapsBounds(void*, struct LayoutRectRaw);
bool RenderText_canUseSimpleFontCodePath(const void*);
void RenderText_styleDidChange(void*, uint8_t, const void*);
void RenderText_resetMinMaxWidth(void*);
void originalTextMap_remove(const void*);
void originalTextMap_set(const void*, const void*);
const void* originalTextMap_get(const void*);
const void* RenderImage_altText(const void*);
bool originalTextMap_contains(const void*);
void* inlineWrapperForDisplayContentsMap_get(const void*);
void inlineWrapperForDisplayContentsMap_add(const void*, void*);
void inlineWrapperForDisplayContentsMap_remove(const void*);
bool inlineWrapperForDisplayContentsMap_contains(const void*);
int32_t RenderInline_marginStart(const void*, const void*);
int32_t RenderInline_marginEnd(const void*, const void*);
void* RenderHighlight_start(const void*);
void* RenderHighlight_end(const void*);
unsigned RenderHighlight_startOffset(const void*);
unsigned RenderHighlight_endOffset(const void*);
uint8_t RenderHighlight_highlightStateForTextBox(void*, const void*, struct TextBoxSelectableRangeRaw);
void RenderHighlight_rangeForTextBox(void*, const void*, struct TextBoxSelectableRangeRaw, unsigned*, unsigned*);
void RenderListItem_layout(void*);
bool Box_isContainingBlockForFixedPosition(const void*);
bool Box_isContainingBlockForOutOfFlowPosition(const void*);
bool Box_isAnonymous(const void*);
bool Box_isBlockLevelBox(const void*);
bool Box_isBlockContainer(const void*);
bool Box_isInlineLevelBox(const void*);
bool Box_isInlineBox(const void*);
bool Box_isInlineTextBox(const void*);
bool Box_isPositioned(const void*);
bool Box_isInFlowPositioned(const void*);
bool Box_isOutOfFlowPositioned(const void*);
bool Box_isFixedPositioned(const void*);
bool Box_isFloatingPositioned(const void*);
bool Box_isAtomicInlineBox(const void*);
bool Box_isInlineBlockBox(const void*);
bool Box_isInlineTableBox(const void*);
bool Box_isInitialContainingBlock(const void*);
bool Box_isRubyAnnotationBox(const void*);
bool Box_isRuby(const void*);
bool Box_isRubyBase(const void*);
bool Box_isRubyInlineBox(const void*);
bool Box_isWordBreakOpportunity(const void*);
bool Box_isLineBreakBox(const void*);
bool Box_isListMarkerBox(const void*);
bool Box_isReplacedBox(const void*);
bool Box_isInlineIntegrationRoot(const void*);
bool Box_isFirstChildForIntegration(const void*);
bool Box_isElementBox(const void*);
bool Box_establishesFormattingContext(const void*);
bool Box_establishesBlockFormattingContext(const void*);
bool Box_establishesInlineFormattingContext(const void*);
const void* Box_parent(const void*);
const void* Box_nextSibling(const void*);
const void* Box_nextInFlowSibling(const void*);
const void* Box_nextInFlowOrFloatingSibling(const void*);
const void* Box_previousInFlowSibling(const void*);
const void* Box_firstLineStyle(const void*);
const void* Box_associatedRubyAnnotationBox(const void*);
const void* Box_style(const void*);
const void* Box_shape(const void*);
void Box_setIsInlineIntegrationRoot(const void*);
void Box_setIsFirstChildForIntegration(const void*, bool);
void Box_setShape(const void* box_raw, const void* shape);
void* Box_rendererForIntegration(const void*);
void Box_setRendererForIntegration(const void*, void*);
const void* RenderStyle_create();
void RenderStyle_inheritFrom(const void*, const void*);
void RenderStyle_setWhiteSpaceCollapse(const void*, uint8_t);
void RenderStyle_setTextTransform(const void*, uint8_t);
const void* RenderStyle_clone(const void*);
const void* RenderStyle_replace(const void*, const void*);
const void* RenderStyle_createAnonymousStyleWithDisplay(const void*, uint8_t);
void RenderStyle_destroy(const void*);
const void* RenderStyle_pseudoElementNameArgument(const void*);
const void* RenderStyle_addCachedPseudoStyle(const void*, void*);
const void* RenderStyle_getCachedPseudoStyle(const void*, uint32_t, const void*);
bool RenderStyle_isFloating(const void*);
const void* RenderStyle_gridColumnTrackSizes(const void*);
const void* RenderStyle_gridRowTrackSizes(const void*);
const void* RenderStyle_gridAutoRepeatColumns(const void*);
const void* RenderStyle_gridAutoRepeatRows(const void*);
const void* RenderStyle_gridAutoColumns(const void*);
const void* RenderStyle_gridAutoRows(const void*);
uint64_t GridTrackSizeVector_size(const void*);
struct GridTrackSizeRaw GridTrackSizeVector_at(const void*, uint64_t);
struct GridPositionRaw RenderStyle_gridItemColumnStart(const void*);
struct GridPositionRaw RenderStyle_gridItemColumnEnd(const void*);
struct GridPositionRaw RenderStyle_gridItemRowStart(const void*);
struct GridPositionRaw RenderStyle_gridItemRowEnd(const void*);
const void* RenderStyle_namedGridColumnLines(const void*);
const void* RenderStyle_namedGridRowLines(const void*);
const void* RenderStyle_orderedNamedGridColumnLines(const void*);
const void* RenderStyle_orderedNamedGridRowLines(const void*);
const void* RenderStyle_autoRepeatNamedGridColumnLines(const void*);
const void* RenderStyle_autoRepeatNamedGridRowLines(const void*);
const void* RenderStyle_autoRepeatOrderedNamedGridColumnLines(const void*);
const void* RenderStyle_autoRepeatOrderedNamedGridRowLines(const void*);
const void* RenderStyle_implicitNamedGridColumnLines(const void*);
const void* RenderStyle_implicitNamedGridRowLines(const void*);
struct GridAreaRaw RenderStyle_findNamedGridArea(const void*, const void* name);
bool NamedGridLinesMap_equals(const void*, const void*);
const uint32_t* NamedGridLinesMap_find(const void*, const void* name, uint64_t* size);
uint64_t OrderedNamedGridLinesMap_size(const void*);
const void* RenderStyle_borderImage(const void*);
float RenderStyle_borderStartWidth(const void*);
float RenderStyle_borderEndWidth(const void*);
const void* RenderStyle_metricsOfPrimaryFont(const void*);
const void* RenderStyle_fontDescription(const void*);
float RenderStyle_computedFontSize(const void*);
bool RenderStyle_hasPseudoStyle(const void*, uint32_t);
const void* RenderStyle_backgroundLayers(const void*);
const void* RenderStyle_maskLayers(const void*);
const void* RenderStyle_maskBorder(const void*);
struct ListStyleTypeRaw RenderStyle_listStyleType(const void*);
bool ListStyleType_isCircle(uint8_t, const void*);
const void* CSSCounterStyle_text(void*, int32_t, uint8_t, bool);
uint16_t CSSProperty_resolveDirectionAwareProperty(uint16_t, bool, uint8_t);
struct CounterStyleSymbolRaw CSSCounterStyle_prefix(const void*);
struct CounterStyleSymbolRaw CSSCounterStyle_suffix(const void*);
void CSSCounterStyle_deref(void*);
bool ListStyleType_isSquare(uint8_t, const void*);
bool ListStyleType_isDisc(uint8_t, const void*);
void* RenderStyle_listStyleImage(const void*);
const void* RenderStyle_boxShadow(const void*);
struct LayoutBoxExtentRaw RenderStyle_boxShadowExtent(const void*);
struct LayoutBoxExtentRaw RenderStyle_boxShadowInsetExtent(const void*);
void* RenderStyle_boxReflect(const void*);
const void* RenderStyle_computedLocale(const void*);
bool RenderStyle_hasInlineColumnAxis(const void*);
bool RenderStyle_specifiesColumns(const void*);
bool RenderStyle_affectsTransform(const void*);
bool RenderStyle_hasTransform(const void*);
uint8_t RenderStyle_columnRuleStyle(const void*);
uint16_t RenderStyle_columnRuleWidth(const void*);
bool RenderStyle_columnRuleIsTransparent(const void*);
const void* RenderStyle_textEmphasisMarkString(const void*);
bool RenderStyle_isInterCharacterRubyPosition(const void*);
int32_t RenderStyle_initialLetterDrop(const void*);
int32_t RenderStyle_initialLetterHeight(const void*);
bool RenderStyle_hasSnapPosition(const void*);
struct ScrollSnapAlignRaw RenderStyle_scrollSnapAlign(const void*);
struct ScrollbarGutterRaw RenderStyle_scrollbarGutter(const void* p);
bool RenderStyle_isHorizontalWritingMode(const void*);
bool RenderStyle_isVerticalWritingMode(const void*);
bool RenderStyle_isFlippedLinesWritingMode(const void*);
bool RenderStyle_isFlippedBlocksWritingMode(const void*);
uint8_t RenderStyle_blockFlowDirection(const void*);
bool RenderStyle_typographicMode(const void*);
uint8_t RenderStyle_imageOrientation(const void*);
const void* RenderStyle_filter(const void*);
bool RenderStyle_hasFilter(const void*);
bool RenderStyle_hasReferenceFilterOnly(const void*);
bool RenderStyle_hasBackdropFilter(const void*);
bool RenderStyle_hasAppleColorFilter(const void*);
bool RenderStyle_hasBlendMode(const void*);
bool RenderStyle_usesStandardScrollbarStyle(const void*);
struct RoundedRectRaw RenderStyle_getRoundedInnerBorderFor_instance(
    const void* p,
    struct LayoutRectRaw borderRectRaw,
    int32_t topWidthRaw,
    int32_t bottomWidthRaw,
    int32_t leftWidthRaw,
    int32_t rightWidthRaw,
    bool includeLogicalLeftEdge,
    bool includeLogicalRightEdge);
struct RoundedRectRaw RenderStyle_getRoundedInnerBorderFor(
    struct LayoutRectRaw borderRectRaw,
    int32_t topWidthRaw,
    int32_t bottomWidthRaw,
    int32_t leftWidthRaw,
    int32_t rightWidthRaw,
    struct OptionalBorderDataRadiiRaw radiiRaw,
    bool isHorizontalWritingMode,
    bool includeLogicalLeftEdge,
    bool includeLogicalRightEdge);
void RenderStyle_setUsedZIndex(const void*, int32_t);
void RenderStyle_setFlexGrow(const void*, float);
void RenderStyle_setFlexShrink(const void*, float);
void RenderStyle_setMinWidth(const void*, const void*);
void RenderStyle_setMinHeight(const void*, const void*);
void RenderStyle_setWidth(const void*, const void*);
void RenderStyle_setHeight(const void*, const void*);
void RenderStyle_setLogicalWidth(const void*, const void*);
void RenderStyle_setLogicalHeight(const void*, const void*);
void RenderStyle_setMarginTop(const void*, const void*);
void RenderStyle_setMarginBottom(const void*, const void*);
void RenderStyle_setMarginLeft(const void*, const void*);
void RenderStyle_setMarginRight(const void*, const void*);
void RenderStyle_setAlignSelfPosition(const void*, uint8_t);
void RenderStyle_setFlexDirection(const void*, uint8_t);
void RenderStyle_setFlexWrap(const void*, uint8_t);
void RenderStyle_setColumnSpan(const void*, bool);
void RenderStyle_setLineBoxContain(const void*, uint8_t);
float RenderStyle_computedStrokeWidth(const void*, int32_t, int32_t);
bool RenderStyle_hasExplicitlySetStrokeWidth(const void*);
void* RenderStyle_willChange(const void*);
void* RenderStyle_initialMinSize();
void* RenderStyle_initialMaxSize();
const void* RenderStyle_hyphenString(const void*);
bool RenderStyle_isDisplayInlineType(const void*);
bool RenderStyle_isOriginalDisplayInlineType(const void*);
bool RenderStyle_isDisplayFlexibleBoxIncludingDeprecatedOrGridBox(const void*);
bool RenderStyle_isDisplayBlockLevel(const void*);
bool RenderStyle_isOriginalDisplayBlockType(const void*);
bool RenderStyle_isDisplayTableOrTablePart(const void*);
bool RenderStyle_isOriginalDisplayListItemType(const void*);
struct ColorRaw RenderStyle_visitedDependentColorWithColorFilter(const void*, uint16_t, uint32_t);
struct ColorRaw RenderStyle_colorByApplyingColorFilter(const void* p, struct ColorRaw);
float RenderStyle_letterSpacing(const void*);
int32_t RenderStyle_getBoxShadowHorizontalExtentLeft(const void*);
int32_t RenderStyle_getBoxShadowHorizontalExtentRight(const void*);
int32_t RenderStyle_getBoxShadowVerticalExtentTop(const void*);
int32_t RenderStyle_getBoxShadowVerticalExtentBottom(const void*);
bool RenderStyle_hasBorder(const void*);
bool RenderStyle_hasBorderImage(const void*);
bool RenderStyle_hasUsedAppearance(const void*);
bool RenderStyle_hasBackground(const void*);
bool RenderStyle_hasBorderImageOutsets(const void*);
struct LayoutBoxExtentRaw RenderStyle_borderImageOutsets(const void*);
struct LayoutBoxExtentRaw RenderStyle_maskBorderOutsets(const void*);
struct IntOutsetsRaw RenderStyle_filterOutsets(const void*);
bool RenderStyle_hasStaticInlinePosition(const void*, bool);
bool RenderStyle_hasStaticBlockPosition(const void*, bool);
bool RenderStyle_hasViewportConstrainedPosition(const void*);
bool RenderStyle_hasVisibleBorder(const void*);
bool RenderStyle_hasPadding(const void*);
bool RenderStyle_hasBackgroundImage(const void*);
bool RenderStyle_hasAnyFixedBackground(const void*);
bool RenderStyle_hasEntirelyFixedBackground(const void*);
bool RenderStyle_hasOutline(const void*);
uint8_t RenderStyle_outlineStyle(const void*);
bool RenderStyle_isOverflowVisible(const void*);
uint8_t RenderStyle_usedVisibility(const void*);
float RenderStyle_computedLineHeight(const void*);
const void* InlineFormattingContext_root(const void*);
void* InlineFormattingContext_globalLayoutState(void*);
void InlineFormattingContext_setClearGapAfterLastLine(void*, float);
uint16_t RenderStyle_lineFitEdge(const void*);
uint8_t RenderStyle_backgroundClip(const void*);
uint8_t RenderStyle_backgroundSizeType(const void*);
struct LengthSizeRaw RenderStyle_backgroundSizeLength(const void*);
bool RenderStyle_hasTransformRelatedProperty(const void*);
void RenderStyle_applyTransform(const void*, void*, struct TransformOperationDataRaw, uint8_t);
bool RenderStyle_hasPositionedMask(const void*);
bool RenderStyle_hasMask(const void*);
float RenderStyle_usedPerspective(const void*);
bool RenderStyle_hasPerspective(const void*);
bool RenderStyle_equal(const void*, const void*);
float RenderStyle_borderLeftWidth(const void*);
uint8_t RenderStyle_borderLeftStyle(const void*);
bool RenderStyle_borderLeftIsTransparent(const void*);
float RenderStyle_borderRightWidth(const void*);
uint8_t RenderStyle_borderRightStyle(const void*);
bool RenderStyle_borderRightIsTransparent(const void*);
float RenderStyle_borderTopWidth(const void*);
uint8_t RenderStyle_borderTopStyle(const void*);
bool RenderStyle_borderTopIsTransparent(const void*);
float RenderStyle_borderBottomWidth(const void*);
uint8_t RenderStyle_borderBottomStyle(const void*);
bool RenderStyle_borderBottomIsTransparent(const void*);
float RenderStyle_outlineSize(const void*);
float RenderStyle_outlineWidth(const void*);
bool RenderStyle_outlineStyleIsAuto(const void*);
bool RenderStyle_hasOutlineInVisualOverflow(const void*);
struct TextEdgeRaw RenderStyle_textBoxEdge(const void*);
struct TextDecorationThicknessRaw RenderStyle_textDecorationThickness(const void*);
bool RenderStyle_isFixedTableLayout(const void*);
const void* RenderStyle_marginStartUsing(const void*, const void*);
const void* RenderStyle_marginEndUsing(const void*, const void*);
const void* RenderStyle_marginBeforeUsing(const void*, const void*);
const void* RenderStyle_marginAfterUsing(const void*, const void*);
double RenderStyle_aspectRatioLogicalWidth(const void*);
double RenderStyle_aspectRatioLogicalHeight(const void*);
double RenderStyle_logicalAspectRatio(const void*);
bool RenderStyle_boxSizingForAspectRatio(const void*);
bool RenderStyle_hasAspectRatio(const void*);
uint32_t RenderStyle_gridAutoRepeatColumnsInsertionPoint(const void*);
uint32_t RenderStyle_gridAutoRepeatRowsInsertionPoint(const void*);
uint8_t RenderStyle_gridAutoRepeatColumnsType(const void*);
uint8_t RenderStyle_gridAutoRepeatRowsType(const void*);
uint64_t RenderStyle_namedGridAreaRowCount(const void*);
uint64_t RenderStyle_namedGridAreaColumnCount(const void*);
uint8_t RenderStyle_gridAutoFlow(const void*);
bool RenderStyle_isGridAutoFlowDirectionColumn(const void*);
bool RenderStyle_isGridAutoFlowAlgorithmDense(const void*);
float RenderStyle_outlineOffset(const void*);
uint8_t RenderStyle_usedContain(const void*);
bool RenderStyle_containsPaint(const void*);
bool RenderStyle_containsLayoutOrPaint(const void*);
bool RenderStyle_hasSkippedContent(const void*);
bool RenderStyle_containIntrinsicWidthHasAuto(const void*);
bool RenderStyle_containIntrinsicHeightHasAuto(const void*);
bool RenderStyle_containIntrinsicLogicalWidthHasAuto(const void*);
bool RenderStyle_containIntrinsicLogicalHeightHasAuto(const void*);
void* RenderStyle_containIntrinsicWidth(const void*);
void* RenderStyle_containIntrinsicHeight(const void*);
bool RenderStyle_hasAutoLengthContainIntrinsicSize(const void*);
bool RenderStyle_isRowFlexDirection(const void*);
bool RenderStyle_isColumnFlexDirection(const void*);
bool RenderStyle_gridSubgridRows(const void*);
bool RenderStyle_gridSubgridColumns(const void*);
bool RenderStyle_gridMasonryRows(const void*);
bool RenderStyle_gridMasonryColumns(const void*);
struct StyleContentAlignmentDataRaw RenderStyle_alignContent(const void*);
struct StyleContentAlignmentDataRaw RenderStyle_justifyContent(const void*);
struct StyleSelfAlignmentDataRaw RenderStyle_alignItems(const void*);
const void* RenderStyle_counterDirectives(const void*);
struct CounterDirectivesRaw CounterDirectiveMap_get(const void*, const void*);
void RenderStyle_setAlignContent(const void*, struct StyleContentAlignmentDataRaw);
void RenderStyle_setAlignItems(const void*, struct StyleSelfAlignmentDataRaw);
void RenderStyle_setJustifyContent(const void*, struct StyleContentAlignmentDataRaw);
struct StyleSelfAlignmentDataRaw RenderStyle_alignSelf(const void*);
struct StyleSelfAlignmentDataRaw RenderStyle_justifyItems(const void*);
struct StyleSelfAlignmentDataRaw RenderStyle_justifySelf(const void*);
uint8_t RenderStyle_usedPointerEvents(const void*);
uint8_t RenderStyle_usedTransformStyle3D(const void*);
bool RenderStyle_preserves3D(const void*);
void RenderStyle_setUnicodeBidi(const void*, uint8_t);
bool RenderStyle_setFontDescription(const void*, const void*);
void RenderStyle_setTextWrapMode(const void*, bool);
bool RenderStyle_hasVisibleStroke(const void*);
struct ColorRaw RenderStyle_computedStrokeColor(const void*);
void* RenderStyle_shapeOutside(const void*);
void* RenderStyle_initialShapeMargin();
void* RenderStyle_offsetPath(const void*);
struct PathOperationRaw RenderStyle_clipPath(const void*);
struct LineClampValueRaw RenderStyle_lineClamp(const void*);
struct BlockEllipsisRaw RenderStyle_blockEllipsis(const void*);
struct OffsetRotationRaw RenderStyle_offsetRotate(const void*);
bool RenderStyle_autoWrap(const void*);
bool RenderStyle_preserveNewline(const void*);
const void* RenderStyle_textShadow(const void*);
int32_t RenderStyle_textShadowExtent_top(const void*);
int32_t RenderStyle_textShadowExtent_right(const void*);
int32_t RenderStyle_textShadowExtent_bottom(const void*);
int32_t RenderStyle_textShadowExtent_left(const void*);
bool RenderStyle_hasOpacity(const void*);
uint8_t RenderStyle_textEmphasisMark(const void*);
bool RenderStyle_hasTextCombine(const void*);
void RenderStyle_setFloating(const void*, uint8_t);
bool RenderStyle_borderIsEquivalentForPainting(const void*, const void*);
struct ScopedNameRaw RenderStyle_viewTransitionName(const void*);
void RenderStyle_setDisplay(const void*, uint8_t);
void RenderStyle_setPosition(const void*, uint8_t);
void RenderStyle_setTextAlign(const void*, uint8_t);
void RenderStyle_setDirection(const void*, bool);
void* RenderStyle_blockStepSize(const void*);
bool RenderStyle_scrollAnchoringSuppressionStyleDidChange(const void*, const void*);
bool RenderStyle_outOfFlowPositionStyleDidChange(const void*, const void*);
bool LineBreakTable_unsafeLookup(uint16_t, uint16_t);
uint16_t BreakLines_classify(uint16_t, uint8_t);
void LayoutState_updateQuirksMode(void*, const void*);
bool LayoutState_inStandardsMode(const void*);
const void* LayoutState_securityOrigin(const void*);
int32_t ConstraintsForInlineContent_horizontal_logicalLeft(const void*);
int32_t ConstraintsForInlineContent_horizontal_logicalWidth(const void*);
int32_t ConstraintsForInlineContent_logicalTop(const void*);
int32_t ConstraintsForInlineContent_visualLeft(const void*);
uint8_t ConstraintsForInlineContent_baseTypeFlags(const void*);
void* LayoutState_ensureGeometryForBox(void*, const void*);
void* LayoutState_geometryForBox(const void*, const void*);
bool LayoutState_hasBoxGeometry(const void*, const void*);
void* LayoutState_createForView(const void*, const void*);
void LayoutState_destroy(const void*);
void* PaintInfo_context(const void*);
void PaintInfo_updateSubtreePaintRootForChildren(void* p, const void*);
bool PaintInfo_shouldPaintWithinRoot(void* p, const void*);
bool PaintInfo_forceBlackText(const void*);
bool PaintInfo_forceWhiteText(const void*);
bool PaintInfo_skipRootBackground(const void*);
bool PaintInfo_paintRootBackgroundOnly(const void*);
void* PaintInfo_paintContainer(const void*);
void* PaintInfo_enclosingSelfPaintingLayer(const void*);
bool PaintInfo_hasOverlapTestRequests(const void*);
void* PaintInfo_regionContext(void*);
void* PaintInfo_eventRegionContext(void*);
bool RegionContext_isEventRegionContext(const void*);
bool RegionContext_isAccessibilityRegionContext(const void*);
bool PaintInfo_requireSecurityOriginAccessForWidgets(const void*);
void* InlineDamage_create();
void InlineDamage_destroy(const void*);
struct LayoutPositionRaw InlineDamage_layoutStartPosition(const void*);
bool InlineDamage_isInlineItemListDirty(const void*);
void InlineDamage_setInlineItemListClean(void*);
uint8_t InlineDamage_reasons(const void*);
void InlineDamage_setDamageReason(void*, uint8_t);
void InlineDamage_resetLayoutPosition(void*);
void InlineDamage_setLayoutStartPosition(void*, struct LayoutPositionRaw);
void InlineDamage_addDetachedBox(void*, void*);
bool InlineDamage_hasDetachedContent(const void*);
void InlineDamage_setInlineItemListDirty(void*);
const void* CPtrArrElement(const void* const*, uint64_t);
int32_t I32ArrElement(const void*, uint64_t);
struct BoxGeometryHorizontalEdgesRaw BoxGeometry_horizontalMargin(const void*);
int32_t BoxGeometry_marginBefore(const void*);
int32_t BoxGeometry_marginStart(const void*);
int32_t BoxGeometry_marginAfter(const void*);
int32_t BoxGeometry_marginEnd(const void*);
int32_t BoxGeometry_borderBefore(const void*);
int32_t BoxGeometry_borderStart(const void*);
int32_t BoxGeometry_borderEnd(const void*);
int32_t BoxGeometry_paddingStart(const void*);
int32_t BoxGeometry_paddingEnd(const void*);
int32_t BoxGeometry_borderAndPaddingBefore(const void*);
int32_t BoxGeometry_borderAndPaddingAfter(const void*);
int32_t BoxGeometry_horizontalBorderAndPadding(const void*);
int32_t BoxGeometry_verticalBorderAndPadding(const void*);
int32_t BoxGeometry_contentBoxLeft(const void*);
int32_t BoxGeometry_contentBoxRight(const void*);
int32_t BoxGeometry_contentBoxHeight(const void*);
int32_t BoxGeometry_contentBoxWidth(const void*);
int32_t BoxGeometry_borderBoxHeight(const void*);
int32_t BoxGeometry_borderBoxWidth(const void*);
int32_t BoxGeometry_marginBoxHeight(const void*);
int32_t BoxGeometry_marginBoxWidth(const void*);
int32_t BoxGeometry_marginBorderAndPaddingStart(const void*);
int32_t BoxGeometry_marginBorderAndPaddingEnd(const void*);
int32_t BoxGeometry_horizontalMarginBorderAndPadding(const void*);
void BoxGeometry_setTopLeft(void*, int32_t, int32_t);
void BoxGeometry_setLeft(void*, int32_t);
void BoxGeometry_moveHorizontally(void*, int32_t);
void BoxGeometry_setContentBoxHeight(void*, int32_t);
void BoxGeometry_setContentBoxWidth(void*, int32_t);
void BoxGeometry_setHorizontalMargin(void*, int32_t, int32_t);
void BoxGeometry_setVerticalMargin(void*, int32_t, int32_t);
void BoxGeometry_setHorizontalBorder(void*, struct BoxGeometryHorizontalEdgesRaw);
void BoxGeometry_setBorder(void* p, struct BoxGeometryEdgesRaw);
void BoxGeometry_setHorizontalPadding(void*, struct BoxGeometryHorizontalEdgesRaw);
void BoxGeometry_setPadding(void* p, struct BoxGeometryEdgesRaw);
void BoxGeometry_setVerticalSpaceForScrollbar(void*, int32_t);
void BoxGeometry_setHorizontalSpaceForScrollbar(void*, int32_t);
int32_t BoxGeometry_top(const void*);
int32_t BoxGeometry_left(const void*);
struct GlyphOverflowRaw visualOverflowForDecorations(const void*, float, float);
struct GlyphOverflowRaw visualOverflowForDecorationsByStyle(const void*);
bool isAlignedForUnderByStyle(const void*);
float computedUnderlineOffsetByStyle(const void*, bool, float, float);
void RenderBlockFlow_setStaticInlinePositionForChild(void* p, void* child_raw, int32_t block_offset_raw, int32_t inline_position_raw);
bool RenderBlockFlow_containsFloats(const void*);
int32_t RenderBlockFlow_lowestFloatLogicalBottom(const void* p, uint8_t float_type_raw);
int32_t RenderBlockFlow_endPaddingWidthForCaret(const void*);
int CaretRectComputation_caretWidth(void);
struct OptionalLayoutUnitRaw RenderBlockFlow_lowestInitialLetterLogicalBottom(const void*);
int32_t RenderBlockFlow_maxPositiveMarginBefore(const void*);
int32_t RenderBlockFlow_maxNegativeMarginBefore(const void*);
int32_t RenderBlockFlow_maxPositiveMarginAfter(const void*);
int32_t RenderBlockFlow_maxNegativeMarginAfter(const void*);
void RenderBlockFlow_dirtyLineFromChangedChild(void*);
bool RenderBlockFlow_hasLines(const void*);
void RenderBlockFlow_marginBeforeEstimateForChild(const void*, void*, int32_t*, int32_t*);
bool RenderBlockFlow_hasNonSyntheticBaseline(const void*);
void* RenderBlockFlow_insertFloatingObjectForIFC(void* floating_object_raw, void* float_box_raw);
struct LayoutRectRaw PaintInfo_rect(const void*);
void PaintInfo_applyTransform(void*, const double*);
void PaintInfo_setRect(void*, struct LayoutRectRaw);
void* PaintInfo_deepCopy(const void*);
void PaintInfo_destroy(const void*);
uint16_t PaintInfo_phase(const void*);
void PaintInfo_setPhase(void*, uint16_t);
uint32_t PaintInfo_paintBehavior(const void*);
void PaintInfo_setPaintBehavior(void*, uint32_t);
void RenderBlock_setHasMarginBeforeQuirk(void*, bool);
void RenderBlock_setHasMarginAfterQuirk(void*, bool);
bool RenderBlock_hasMarginBeforeQuirk(const void*);
bool RenderBlock_hasMarginAfterQuirk(const void*);
void RenderBlock_markForPaginationRelayoutIfNeeded(void*);
bool RenderBlock_containsFloats(const void*);
int32_t RenderBlock_intrinsicBorderForFieldset(const void*);
void RenderBlock_setMarginBeforeForChild(void*, void*, int32_t);
void RenderBlock_setMarginAfterForChild(void*, void*, int32_t);
int32_t RenderBlock_logicalLeftOffsetForContent(const void*);
void RenderBlock_layout(void*);
bool RenderBlock_isSelfCollapsingBlock(const void*);
void RenderBlock_paint(void*, void*, struct LayoutPointRaw);
bool RenderBlock_shouldPaintSelectionGaps(const void*);
void RenderBlock_insertPositionedObject(void*, void*);
bool RenderLayerScrollableArea_hitTestOverflowControls(void*, int32_t x, int32_t y, void** scrollbar);
void* RenderLayerScrollableArea_scrollAnchoringController(void*);
void* LocalFrameView_scrollAnchoringController(void*);
bool ScrollAnchoringController_hasAnchorElement(const void*);
void ScrollAnchoringController_notifyChildHadSuppressingStyleChange(void*);
bool ScrollAnchoringController_isInScrollAnchoringAncestorChain(void*, const void*);
int32_t RenderLayerScrollableArea_verticalScrollbarWidth(const void*, bool, bool);
int32_t RenderLayerScrollableArea_horizontalScrollbarHeight(const void*, bool, bool);
void RenderLayerScrollableArea_paintOverflowControls(void*, void*, struct IntPointRaw, struct IntRectRaw, bool);
void* RenderLayerScrollableArea_marquee(const void*);
void* RenderLayerScrollableArea_horizontalScrollbar(const void*);
void* RenderLayerScrollableArea_verticalScrollbar(const void*);
bool RenderLayerScrollableArea_scrollingMayRevealBackground(const void*);
void StyleImage_addClient(void*, void*);
void StyleImage_removeClient(void*, void*);
bool StyleImage_hasClient(const void*, void*);
const void* StyleImage_data(const void*);
bool StyleImage_isLoaded(const void*, const void*);
bool StyleImage_errorOccurred(const void*);
bool StyleImage_equals(const void*, const void*);
bool StyleImage_usesDataProtocol(const void*);
bool StyleImage_hasImage(const void*);
void StyleImage_imageSize(const void*, const void*, float, float*, float*);
float StyleImage_imageScaleFactor(const void*);
void StyleImage_computeIntrinsicDimensions(const void*, const void* renderer, const void** intrinsicWidth, const void** intrinsicHeight, float* ratioWidth, float* ratioHeight);
bool StyleImage_imageHasNaturalDimensions(const void*);
bool StyleImage_canRender(const void*, const void*, float);
void* StyleImage_cachedImage(const void*);
void* StyleImage_image(const void*, const void* renderer, float width, float height, bool isForFirstLine);
bool Image_isBitmapImage(const void*);
bool Image_isPDFDocumentImage(const void*);
void Image_deref(void*);
void StyleImage_setContainerContextForRenderer(void*, const void*, float, float, float);
bool StyleImage_isGeneratedImage(const void*);
bool StyleImage_hasCachedImage(const void*);
bool RenderMarquee_isHorizontal(const void*);
bool u_hasBinaryProperty_scion(int32_t c, uint32_t which);
uint32_t u_getIntPropertyValue_scion(uint16_t character, uint32_t property);
int32_t u_toupper_scion(int32_t);
int32_t u_totitle_scion(int32_t);
void* wordBreakIterator_scion(const uint16_t* characters, uint32_t length);
uint32_t numCodeUnitsInGraphemeClusters_scion(const void*, uint32_t);
int32_t ubrk_first_scion(void*);
int32_t ubrk_next_scion(void*);
int32_t ubrk_preceding_scion(void*, int32_t);
void* sentenceBreakIterator_scion(const void*);
void ubidi_close_scion(void*);
struct UBiDiLogicalRunRaw ubidi_getLogicalRun_scion(void* p, int32_t logical_position);
void* ubidi_open_scion();
int32_t ubidi_setPara_scion(void* p, const void* text, uint32_t length, uint8_t para_level);
void ubidi_reorderVisual_scion(const uint8_t* levels, uint64_t length, int32_t* index_map);
uint8_t ubidi_getBaseDirection_scion(const uint16_t* text, int32_t length);
uint8_t u_charDirection_scion(int32_t);
int8_t u_charType_scion(int32_t);
uint32_t U16_GET_scion(const uint16_t* s, int32_t start, int32_t i, uint32_t length);
struct NextU16Raw U16_NEXT_scion(const void* characters_raw, uint64_t position, uint32_t content_length);
struct NextU16Raw U16_NEXT_buff_scion(const void* characters_raw, uint64_t position, uint32_t content_length);
uint32_t U16_FWD_1_scion(const void* s_raw, uint32_t i, uint32_t length);
uint32_t U16_FWD_1_uchar_scion(const uint16_t* s, uint32_t i, uint32_t length);
void U16_SET_CP_START_scion(const void* s_raw, uint32_t start, uint32_t i);
bool Hyphenation_canHyphenate(const void*);
uint64_t Hyphenation_lastHyphenLocation(const void* string_raw, uint64_t before_index, const void* locale_identifier_raw);
const void* makeString_scion(const void* string_view_raw, const void* atom_string_raw);
bool WTF_areEssentiallyEqual(float, float);
int32_t ShapeOutsideInfo_shapeLogicalBottom(const void*);
const void* ShapeOutsideInfo_computedShape(const void*);
bool Shape_lineOverlapsShapeMarginBounds(const void* p, int32_t line_top_raw, int32_t line_height_raw);
struct LineSegmentRaw Shape_getExcludedInterval(const void* p, int32_t logical_top_raw, int32_t logical_height_raw);
void* FormattingContextBoxIteratorAdapter_new(const void*);
void FormattingContextBoxIteratorAdapter_destroy(const void*);
void* FormattingContextBoxIteratorAdapter_begin(void*);
void* FormattingContextBoxIteratorAdapter_end(void*);
void FormattingContextBoxIterator_destroy(const void*);
const void* FormattingContextBoxIterator_deref(void*);
void* FormattingContextBoxIterator_preinc(void*);
bool FormattingContextBoxIterator_equal(const void*, const void*);
void FloatingObject_setIsPlaced(void*, bool);
void FloatingObject_setMarginOffset(void* p, int32_t width, int32_t height);
void FloatingObject_setFrameRect(void* p, int32_t x, int32_t y, int32_t width, int32_t height);
void* FloatingObjectSet_create();
void FloatingObjectSet_destroy(void*);
uint32_t FloatingObjectSet_size(const void*);
bool FloatingObjectSet_isEmpty(const void*);
void* FloatingObjectSet_begin(void*);
void* FloatingObjectSet_end(void*);
void* FloatingObjectSet_last(void*);
void* FloatingObjectSet_find(void*, void*);
bool FloatingObjectSet_contains(void*, void*);
bool FloatingObjectSet_containsBox(void*, void*);
void FloatingObjectSet_add(void*, void*);
void FloatingObjectSet_clear(void*);
bool FloatingObjectSetIterator_atEnd(void*);
void* FloatingObjectSetIterator_deref(void*);
void FloatingObjectSetIterator_inc(void*);
void FloatingObjectSetIterator_dec(void*);
bool FloatingObjectSetIterator_eq(const void*, const void*);
void FloatingObjectSetIterator_destroy(void*);
void* FloatingObjectTree_create();
void FloatingObjectTree_destroy(void*);
void FloatingObjectTree_add(void*, int32_t, int32_t, void*);
void FloatingObjectTree_allOverlapsWithComputeFloatOffsetForFloatLayoutAdapter(const void*, void*);
void FloatingObjectTree_allOverlapsWithFindNextFloatLogicalBottomAdapter(const void* p, void*);
void* RenderLayerModelObject_layer(const void*);
bool RenderLayerModelObject_shouldPlaceVerticalScrollbarOnLeft(const void*);
void* RenderLayer_create(void*);
void RenderLayer_destroy(const void*);
void* RenderLayer_scrollableArea(const void*);
bool RenderBox_foregroundIsKnownToBeOpaqueInRect(const void*, struct LayoutRectRaw, uint32_t);
int32_t RenderLayer_scrollWidth(const void*);
int32_t RenderLayer_scrollHeight(const void*);
void* RenderLayer_renderer(const void*);
void* RenderLayer_renderBox(const void*);
void RenderLayer_contentChanged(void*, uint8_t changeType);
void RenderLayer_repaintIncludingDescendants(void*);
void* RenderLayer_parent(const void*);
void* RenderLayer_commonAncestorWithLayer(const void*, void*);
void RenderLayer_addChild(void*, void*, void*);
void RenderLayer_removeChild(void*, void*);
void RenderLayer_insertOnlyThisLayer(void*, bool);
void RenderLayer_removeOnlyThisLayer(void*, bool);
bool RenderLayer_hasTransformedAncestor(const void*);
void* RenderLayer_paintOrderParent(const void*);
void RenderLayer_setBackingNeedsRepaint(void*, bool);
void RenderLayer_setBackingNeedsRepaintInRect(void*, struct LayoutRectRaw, bool);
void RenderLayer_styleChanged(void*, uint8_t, const void*);
bool RenderLayer_isSelfPaintingLayer(const void*);
bool RenderLayer_cannotBlitToWindow(const void*);
struct IntSizeRaw RenderLayer_size(const void*);
bool RenderLayer_hasOverlayScrollbars(const void*);
void RenderLayer_updateScrollInfoAfterLayout(void*);
void RenderLayer_updateScrollbarSteps(void*);
void RenderLayer_updateTransform(void*);
void RenderLayer_setHasVisibleContent(void*);
void RenderLayer_dirtyVisibleContentStatus(void*);
struct LayoutSizeRaw RenderLayer_offsetForInFlowPosition(const void*);
struct EnclosingCompositingLayerStatusRaw RenderLayer_enclosingCompositingLayerForRepaint(const void*, bool);
bool RenderLayer_needsFullRepaint(const void*);
void RenderLayer_setIsSimplifiedLayoutRoot(void*);
int32_t RenderLayer_staticInlinePosition(const void*);
int32_t RenderLayer_staticBlockPosition(const void*);
void RenderLayer_setStaticInlinePosition(void* p, int32_t position);
void RenderLayer_setStaticBlockPosition(void* p, int32_t position);
bool RenderLayer_isTransformed(const void*);
bool RenderLayer_isTransparent(const void*);
bool RenderLayer_hasFilter(const void*);
void* RenderLayer_currentTransform(const void*);
bool RenderLayer_participatesInPreserve3D(const void*);
bool RenderLayer_isBackdropRoot(const void*);
bool RenderLayer_isolatesBlending(const void*);
bool RenderLayer_isComposited(const void*);
bool RenderLayer_hasCompositedMask(const void*);
void* RenderLayer_backing(const void*);
bool RenderLayer_usesCompositedScrolling(const void*);
bool RenderLayer_invalidateEventRegion(void*, uint8_t);
void RenderLayer_setIsHiddenByOverflowTruncation(void* p, bool is_hidden);
bool RenderLayerBacking_startAnimation(void*, double timeOffset, const void* animation, const void* keyframes);
void RenderLayerBacking_animationPaused(void*, double timeOffset, const void* name);
void RenderLayerBacking_animationFinished(void*, const void* name);
void RenderLayerBacking_transformRelatedPropertyDidChange(void*);
bool RenderLayerBacking_paintsIntoWindow(const void*);
void* Document_frame(const void*);
void* Document_documentElement(const void*);
bool Document_isImageDocument(const void*);
bool Document_isSVGDocument(const void*);
bool Document_isPluginDocument(const void*);
bool Document_hasSVGRootNode(const void*);
float Document_deviceScaleFactor(const void*);
bool Document_useDarkAppearance(const void* raw, const void* style_raw);
uint32_t Document_styleColorOptions(const void* raw, const void* style_raw);
uint8_t Document_compositeOperatorForBackgroundColor(const void*, struct ColorRaw, const void*);
void* Document_view(const void* raw);
void* Document_page(const void*);
const void* Document_settings(const void* raw);
void* Document_renderView(const void* raw);
bool Document_renderTreeBeingDestroyed(const void*);
void* Document_existingAXObjectCache(const void*);
bool Document_printing(const void* raw);
bool Document_paginated(const void* raw);
bool Document_inQuirksMode(const void* raw);
bool Document_inLimitedQuirksMode(const void* raw);
bool Document_inNoQuirksMode(const void*);
void* Document_cachedResourceLoader(void*);
bool Document_hasPendingStyleRecalc(const void*);
void* Document_focusedElement(const void*);
void* Document_ownerElement(const void*);
const void* Document_displayStringModifiedByEncoding(const void*, const void* string);
void* Document_body(const void*);
void* Document_bodyOrFrameset(const void*);
void* Document_markersIfExists(void*);
bool DocumentMarkerController_hasMarkers(const void*);
void DocumentMarkerController_markersFor(const void*, void* node, uint32_t types, void* markers, void (*append)(void* markers, void* marker));
void DocumentMarkerController_markerYPositionAndHeightForFont(const void* font, float* y, float* height);
uint32_t DocumentMarker_type(const void*);
unsigned DocumentMarker_startOffset(const void*);
unsigned DocumentMarker_endOffset(const void*);
void* DocumentMarker_dataNode(const void*);
float RenderedDocumentMarker_opacity(const void*);
void* Document_topDocument(const void* raw);
uint8_t Document_backForwardCacheState(const void*);
void* Document_decoder(const void*);
void Document_invalidateRenderingDependentRegions(void*);
bool Document_visualUpdatesAllowed(const void*);
bool Document_inRenderTreeUpdate(const void*);
void* Document_securityOrigin(const void* raw);
bool Document_activeViewTransitionCapturedDocumentElement(const void*);
bool Document_hasViewTransitionPseudoElementTree(const void*);
void* Document_fontSelector(const void*);
void* Document_counterStyleRegistry(void*);
void* CSSCounterStyleRegistry_resolvedCounterStyle(void*, uint8_t, const void*);
bool Document_renderingIsSuppressedForViewTransition(const void*);
bool Document_hasTopLayerElement(const void*);
uint64_t Document_topLayerElementCount(const void*);
void Document_topLayerElements(const void*, void** elements);
void ContentVisibilityDocumentState_observe(void* element);
void ContentVisibilityDocumentState_unobserve(void* element);
void ContentVisibilityDocumentState_updateAnimations(const void* element, bool wasSkipped, bool becomesSkipped);
bool Document_hasHighlight(const void*);
void* Document_highlightRegistryIfExists(void*);
void* Document_fragmentHighlightRegistryIfExists(void*);
uint64_t HighlightRegistry_highlightNameCount(const void*);
const void* HighlightRegistry_highlightNameAt(const void*, uint64_t);
void* HighlightRegistry_get(const void*, const void* name);
int32_t Highlight_priority(const void*);
uint64_t Highlight_rangeCount(const void*);
void* Highlight_rangeAt(const void*, uint64_t);
void* HighlightRange_range(const void*);
struct PositionRaw HighlightRange_startPosition(const void*);
struct PositionRaw HighlightRange_endPosition(const void*);
bool HighlightRange_hasRenderer(const void*);
bool AbstractRange_isStaticRange(const void*);
bool StaticRange_collapsed(const void*);
bool StaticRange_computeValidity(const void*);
bool Document_activeDOMObjectsAreSuspended(const void*);
bool Settings_flexFormattingContextIntegrationEnabled(const void*);
bool Settings_acceleratedCompositingEnabled(const void*);
bool Settings_acceleratedCompositingForFixedPositionEnabled(const void*);
bool Settings_acceleratedDrawingEnabled(const void*);
bool Settings_alignContentOnBlocksEnabled(const void*);
bool Settings_appleMailPaginationQuirkEnabled(const void*);
bool Settings_animatedImageAsyncDecodingEnabled(const void*);
bool Settings_asyncOverflowScrollingEnabled(const void*);
bool Settings_backgroundShouldExtendBeyondPage(const void*);
bool Settings_caretBrowsingEnabled(const void*);
bool Settings_clientCoordinatesRelativeToLayoutViewport(const void*);
bool Settings_css3DTransformBackfaceVisibilityInteroperabilityEnabled(const void*);
bool Settings_cssScrollAnchoringEnabled(const void*);
bool Settings_cssUnprefixedBackdropFilterEnabled(const void*);
bool Settings_fixedBackgroundsPaintRelativeToDocument(const void*);
bool Settings_forceCompositingMode(const void*);
bool Settings_grammarAndSpellingPseudoElementsEnabled(const void*);
bool Settings_highlightAPIEnabled(const void*);
bool Settings_imageSubsamplingEnabled(const void*);
bool Settings_incompleteImageBorderEnabled(const void*);
bool Settings_largeImageAsyncDecodingEnabled(const void*);
bool Settings_layerBasedSVGEngineEnabled(const void*);
bool Settings_legacyLineLayoutVisualCoverageEnabled(const void*);
bool Settings_overlappingBackingStoreProvidersEnabled(const void*);
bool Settings_scrollToTextFragmentEnabled(const void*);
bool Settings_scrollingPerformanceTestingEnabled(const void*);
bool Settings_shouldAllowUserInstalledFonts(const void*);
bool Settings_shouldPrintBackgrounds(const void*);
bool Settings_showDebugBorders(const void*);
bool Settings_showRepaintCounter(const void*);
bool Settings_systemLayoutDirection(const void*);
bool Settings_userInterfaceDirectionPolicy(const void*);
bool Settings_visualViewportEnabled(const void*);
bool Node_hasFieldsetTagName(const void*);
bool Node_hasBodyTagName(const void*);
void InspectorInstrumentation_didAddOrRemoveScrollbars(void*);
bool Node_hasHRTagName(const void*);
bool Node_hasMtdTagName(const void*);
bool Node_hasColTagName(const void*);
bool Node_hasColgroupTagName(const void*);
bool Node_hasLegendTagName(const void*);
bool Node_hasMarqueeTagName(const void*);
bool Node_hasTextPathTagName(const void*);
bool Node_hasUseTagName(const void*);
bool Node_hasChildNodes(const void*);
uint32_t Node_length(const void*);
void* Node_shadowRoot(const void*);
bool Node_isElementNode(const void*);
bool Node_isSVGElement(const void*);
bool Node_isPseudoElement(const void*);
void* PseudoElement_hostElement(const void*);
uint8_t ShadowRoot_mode(const void*);
bool Node_isBeforePseudoElement(const void*);
bool Node_isAfterPseudoElement(const void*);
bool Node_isDocumentNode(const void*);
bool Node_hasCustomStyleResolveCallbacks(const void*);
bool Node_needsSVGRendererUpdate(const void*);
void Node_setNeedsSVGRendererUpdate(void*, bool);
void* Node_containingShadowRoot(const void*);
bool Node_hasEverPaintedImages(const void*);
void* Node_shadowHost(const void*);
void* Node_parentElement(const void*);
void* Node_parentOrShadowHostElement(const void*);
void Node_setHasEverPaintedImages(void*, bool);
bool Node_isRootEditableElement(const void*);
bool Node_isEditingText(const void*);
bool Node_hasEditableStyle(const void*, bool);
uint32_t Node_computeNodeIndex(const void*);
void* Node_document(const void*);
bool TextBoundaries_requiresContextForWordBoundary(uint32_t);
uint32_t TextBoundaries_endOfFirstWordBoundaryContext(const void*);
uint32_t TextBoundaries_startOfLastWordBoundaryContext(const void*);
void TextBoundaries_findWordBoundary(const void*, int32_t, int32_t*, int32_t*);
void TextBoundaries_findEndWordBoundary(const void*, int32_t, int32_t*);
int8_t BoundaryPoint_treeOrder(int32_t type, struct BoundaryPointRaw, struct BoundaryPointRaw);
bool Node_isDescendantOf(const void*, const void*);
void* Node_renderer(const void*);
void Node_setRenderer(void*, void*);
void* Node_renderBox(const void*);
const void* Node_computedStyle(void*);
void* Node_debugDescription(const void*);
const void* BoxTree_handleNullRootBox(void*);
void BoxTree_buildTreeForInlineContent(void*);
void BoxTree_insert(void*, const void*);
void* BoxTree_remove(void*);
void BoxTree_updateStyle(void*);
void BoxTree_updateContent(const void*);
void* InlineWalker_new(const void*);
void InlineWalker_destroy(const void*);
void* InlineWalker_current(void*);
bool InlineWalker_atEnd(void*);
void InlineWalker_advance(void*);
void* FillLayer_image(const void*);
const void* FillLayer_xPosition(const void*);
const void* FillLayer_yPosition(const void*);
uint8_t FillLayer_backgroundXOrigin(const void*);
uint8_t FillLayer_backgroundYOrigin(const void*);
uint8_t FillLayer_attachment(const void*);
uint8_t FillLayer_clip(const void*);
uint8_t FillLayer_origin(const void*);
struct FillRepeatXYRaw FillLayer_repeat(const void*);
uint8_t FillLayer_blendMode(const void*);
uint8_t FillLayer_sizeType(const void*);
struct LengthSizeRaw FillLayer_sizeLength(const void*);
uint8_t FillLayer_maskMode(const void*);
uint8_t FillLayer_compositeForPainting(const void*);
bool FillLayer_isEmpty(const void*);
bool FillLayer_hasImage(const void*);
bool FillLayer_hasRepeatXY(const void*);
const void* FillLayer_next(const void*);
bool FillLayer_hasOpaqueImage(const void*, const void*);
bool FillLayer_clipOccludesNextLayers(const void*, bool);
void* Region_new(int32_t x, int32_t y, int32_t width, int32_t height);
void Region_delete(void*);
// Rects are written as x, y, width and height.
void Region_bounds(const void*, int32_t* rect);
uint64_t Region_rectCount(const void*);
void Region_rects(const void*, int32_t* rects);
void Region_unite(void*, const void*);
uint32_t Region_gridSize(const void*);
void* NinePieceImage_image(const void*);
void NinePieceImage_paint(const void*, void* context, const void* renderer, const void* style, struct LayoutRectRaw destination, int32_t sourceWidth, int32_t sourceHeight, float deviceScaleFactor, uint8_t op);
uint8_t ShapeValue_effectiveCSSBox(const void*);
void* ShapeValue_image(const void*);
bool ShapeValue_isImageValid(const void*);
void* Frame_page(const void*);
void* Frame_settings(void*);
bool Frame_isMainFrame(const void*);
void* Frame_ownerElement(const void*);
void* Frame_ownerRenderer(const void*);
bool Frame_isRootFrame(const void*);
void Page_didFinishLoadingImageForElement(void*, void*);
void* Page_mainFrame(const void*);
const void* Page_dragCaretController(const void*);
void* Page_settings(const void*);
float Page_pageScaleFactor(const void*);
bool Page_imageAnimationEnabled(const void*);
struct PaginationRaw Page_pagination(const void*);
void Page_scheduleRenderingUpdate(void*, uint32_t step);
bool Page_delegatesScaling(const void*);
float Page_deviceScaleFactor(const void*);
bool Page_useSystemAppearance(const void*);
uint8_t Page_preferredFilterRenderingModes(const void*);
bool Page_isVisible(const void*);
bool Page_inLowQualityImageInterpolationMode(const void*);
bool Page_isInWindow(const void*);
void Page_addRelevantUnpaintedObject(void*, const void*, struct LayoutRectRaw);
void Page_addRelevantRepaintedObject(void*, const void*, struct LayoutRectRaw);
bool Page_hasEverSetVisibilityAdjustment(const void*);
const void* FilterOperations_create();
void FilterOperations_destroy(const void*);
bool FilterOperations_eq(const void*, const void*);
bool FilterOperations_isEmpty(const void*);
uint64_t FilterOperations_size(const void*);
bool FilterOperations_hasFilterThatAffectsOpacity(const void*);
bool FilterOperations_hasFilterThatMovesPixels(const void*);
bool FilterOperations_hasFilterThatShouldBeRestrictedBySecurityOrigin(const void*);
bool FilterOperations_hasReferenceFilter(const void*);
bool FilterOperations_isReferenceFilter(const void*);
bool WillChangeData_canCreateStackingContext(const void*);
bool WillChangeData_createsContainingBlockForAbsolutelyPositioned(const void*, bool);
bool WillChangeData_createsContainingBlockForOutOfFlowPositioned(const void*, bool);
bool WillChangeData_canTriggerCompositing(const void*);
bool WillChangeData_canTriggerCompositingOnInline(const void*);
bool Element_hasNowrapAttr(const void*);
bool Element_hasAltAttr(const void*);
const void* Element_innerText(void*);
void Element_dispatchWebKitImageReadyEventForTesting(void*);
const void* Element_idForStyleResolution(const void*);
void Element_invalidateStyle(void*);
bool Element_hasFontTag(const void*);
const void* Element_renderOrDisplayContentsStyle(const void*);
void* ElementTraversal_nextIncludingPseudo(const void*, const void*);
void* ElementTraversal_nextIncludingPseudoSkippingChildren(const void*, const void*);
void* ElementTraversal_previousIncludingPseudo(const void*, const void*);
void Element_setActive(void*, bool);
void* Element_shadowRoot(const void*);
uint8_t Element_wrapperType(const void*);
bool Element_isFormControlElement(const void*);
bool Element_isDisabledFormControl(const void*);
bool Element_childShouldCreateRenderer(const void* p, const void* child);
bool Element_isLink(const void*);
bool Element_isInTopLayer(const void*);
void Element_willAttachRenderers(void*);
void Element_didAttachRenderers(void*);
void Element_willDetachRenderers(void*);
void Element_didDetachRenderers(void*);
void Element_clearBeforePseudoElement(void*);
void Element_clearAfterPseudoElement(void*);
void Element_clearHoverAndActiveStatusBeforeDetachingRenderer(void*);
void* Element_styleResolver(void*);
bool Element_hasDisplayContents(void*);
void Element_clearDisplayContentsOrNoneStyle(void*);
struct OptionalLayoutUnitRaw Element_lastRememberedLogicalWidth(void*);
struct OptionalLayoutUnitRaw Element_lastRememberedLogicalHeight(void*);
void Element_clearLastRememberedLogicalWidth(void*);
void Element_clearLastRememberedLogicalHeight(void*);
bool Element_isRelevantToUser(void*);
struct IntPointRaw Element_savedLayerScrollPosition(const void*);
void Element_setSavedLayerScrollPosition(void* p, struct IntPointRaw raw);
void RenderGeometryMap_push(void*, const void*, struct LayoutSizeRaw, bool, bool, bool, bool);
void RenderGeometryMap_pushView(void* raw, const void* view_raw, struct LayoutSizeRaw scroll_offset_raw, const void* t_raw);
int32_t ScrollView_width(const void*);
int32_t ScrollView_height(const void*);
struct IntRectRaw ScrollView_windowClipRect(const void*);
void ScrollView_positionScrollbarLayers(void*);
uint8_t ScrollView_delegatedScrollingMode(const void*);
struct IntSizeRaw ScrollView_sizeForVisibleContent(const void*, bool);
struct IntSizeRaw ScrollView_layoutSize(const void*);
int32_t ScrollView_layoutWidth(const void*);
int32_t ScrollView_layoutHeight(const void*);
struct IntSizeRaw ScrollView_fixedLayoutSize(const void*);
struct IntSizeRaw ScrollView_contentsSize(const void*);
struct IntPointRaw ScrollView_documentScrollPositionRelativeToViewOrigin(const void*);
struct IntRectRaw ScrollView_windowToContents(const void* p, struct IntRectRaw);
bool ScrollView_isOffscreen(const void*);
bool ScrollView_managesScrollbars(const void*);
void ScrollView_updateScrollbarSteps(void*);
bool ScrollView_useFixedLayout(const void*);
struct IntSizeRaw ScrollView_size(const void*);
struct IntPointRaw ScrollView_location(const void*);
void ScrollView_paint(void*, void*, struct IntRectRaw, uint8_t, void*);
void ScrollView_setFrameRect(void* p, struct IntRectRaw);
struct IntRectRaw ScrollView_frameRect(const void*);
void ScrollView_show(void*);
void ScrollView_hide(void*);
uint8_t ScrollableArea_horizontalScrollbarMode(const void*);
uint8_t ScrollableArea_verticalScrollbarMode(const void*);
struct ScrollbarGutterRaw ScrollableArea_scrollbarGutterStyle(const void*);
uint8_t ScrollableArea_scrollbarWidthStyle(const void*);
bool ScrollableArea_inLiveResize(const void*);
bool ScrollableArea_hasOverlayScrollbars(const void*);
void* ScrollableArea_scrollbarsController(const void*);
void ScrollbarsController_scrollbarLayoutDirectionChanged(void*, bool);
bool ScrollableArea_isScrollCornerVisible(const void*);
struct IntRectRaw ScrollableArea_scrollCornerRect(const void*);
void ScrollableArea_invalidateScrollCorner(void*, struct IntRectRaw);
struct IntPointRaw ScrollableArea_scrollPosition(const void*);
struct IntPointRaw ScrollableArea_scrollOffset(const void*);
bool ScrollableArea_currentScrollType(const void*);
struct IntRectRaw ScrollableArea_visibleContentRect(const void*);
struct IntSizeRaw ScrollableArea_visibleSize(const void*);
struct IntSizeRaw ScrollableArea_contentsSize(const void*);
bool ScrollableArea_useDarkAppearance(const void*);
void ScrollableArea_scrollbarWidthChanged(void*, uint8_t);
void* RenderSelection_create(void*);
void RenderSelection_destroy(const void*);
const void* InitialContainingBlock_create(const void*);
void InitialContainingBlock_destroy(const void*);
uint32_t ContainerNode_countChildNodes(const void*);
void* ContainerNode_firstChild(const void*);
void* ContainerNode_renderer(const void*);
struct ColorRaw LocalFrameView_documentBackgroundColor(const void*);
void LocalFrameView_incrementVisuallyNonEmptyPixelCount(void*, int, int);
bool LocalFrameView_hasEnoughContentForVisualMilestones(const void*);
bool LocalFrameView_isScrollable(void*, bool);
bool LocalFrameView_isTrackingRepaints(const void*);
bool GraphicsContext_paintingDisabled(const void*);
bool GraphicsContext_performingPaintInvalidation(const void*);
bool GraphicsContext_invalidatingControlTints(const void*);
bool GraphicsContext_invalidatingImagesWithAsyncDecodes(const void*);
bool GraphicsContext_detectingContentfulPaint(const void*);
struct ColorRaw GraphicsContext_fillColor(const void*);
void GraphicsContext_setFillColor(void*, struct ColorRaw);
void GraphicsContext_setFillRule(void*, uint8_t);
struct ColorRaw GraphicsContext_strokeColor(const void*);
uint8_t GraphicsContext_strokeStyle(const void*);
void GraphicsContext_setStrokeStyle(void*, uint8_t);
void GraphicsContext_setDropShadow(void*, float offsetWidth, float offsetHeight, float radius, struct ColorRaw, bool legacyRadiusMode, float opacity);
void GraphicsContext_clearDropShadow(void*);
void GraphicsContext_setStrokeColor(void*, struct ColorRaw);
float GraphicsContext_strokeThickness(const void*);
void GraphicsContext_setStrokeThickness(void*, float);
uint8_t GraphicsContext_compositeOperation(const void*);
void GraphicsContext_setCompositeOperation(void*, uint8_t, uint8_t);
float GraphicsContext_alpha(const void*);
void GraphicsContext_setAlpha(void*, float);
uint8_t GraphicsContext_textDrawingMode(const void*);
void GraphicsContext_setTextDrawingMode(void*, uint8_t);
uint8_t GraphicsContext_imageInterpolationQuality(const void*);
void GraphicsContext_setImageInterpolationQuality(void*, uint8_t);
bool GraphicsContext_shouldAntialias(const void*);
void GraphicsContext_setShouldAntialias(void*, bool);
bool GraphicsContext_shouldSubpixelQuantizeFonts(const void*);
void GraphicsContext_setShouldSubpixelQuantizeFonts(void*, bool);
void GraphicsContext_setDrawLuminanceMask(void*, bool);
void GraphicsContext_save(void*, uint8_t);
void GraphicsContext_restore(void*, uint8_t);
struct FloatPairRaw GraphicsContext_adjustLineToPixelBoundaries(
    void*, struct FloatPointRaw, struct FloatPointRaw, float, uint8_t);
void GraphicsContext_drawRect(void*, struct FloatRectRaw, float);
void GraphicsContext_drawLine(void*, struct FloatPointRaw, struct FloatPointRaw);
void GraphicsContext_fillPath(void*, const void*);
void GraphicsContext_strokePath(void* p, const void*);
void GraphicsContext_fillEllipse(void*, struct FloatRectRaw);
void GraphicsContext_strokeEllipse(void*, struct FloatRectRaw);
void GraphicsContext_fillRectWithClipping(void*, struct FloatRectRaw, bool);
void GraphicsContext_fillRect(void* p, struct FloatRectRaw, struct ColorRaw);
void GraphicsContext_drawFocusRingPath(void*, const void* path, float outlineWidth, struct ColorRaw);
void* PathUtilities_pathWithShrinkWrappedRectsForOutline(const float* rects, uint64_t count, struct BorderDataRadiiRaw, float outlineOffset, uint8_t direction, uint8_t writingMode, float deviceScaleFactor);
void GraphicsContext_drawFocusRingRects(void*, const struct FloatRectRaw*, uint64_t, float outlineOffset, float outlineWidth, struct ColorRaw);
void GraphicsContext_fillRectComposite(void* p, struct FloatRectRaw, struct ColorRaw, uint8_t, uint8_t);
struct ImagePaintingOptionsRaw {
    uint8_t compositeOperator;
    uint8_t blendMode;
    uint8_t decodingMode;
    uint8_t orientation;
    uint8_t interpolationQuality;
    uint8_t allowImageSubsampling;
    uint8_t showDebugBackground;
};
uint8_t GraphicsContext_drawTiledImage(void*, void* image, struct FloatRectRaw destination, struct FloatPointRaw source, struct FloatSizeRaw tileSize, struct FloatSizeRaw spacing, struct ImagePaintingOptionsRaw);
uint8_t GraphicsContext_drawImage(void*, void* image, struct FloatRectRaw destination, struct ImagePaintingOptionsRaw);
void GraphicsContext_fillRoundedRect(void*, struct FloatRoundedRectRaw, struct ColorRaw, uint8_t);
void GraphicsContext_fillRectWithRoundedHole(void*, struct FloatRectRaw, struct FloatRoundedRectRaw, struct ColorRaw);
void GraphicsContext_clearRect(void*, struct FloatRectRaw);
void GraphicsContext_strokeRect(void*, struct FloatRectRaw, float);
void GraphicsContext_setLineCap(void*, uint8_t);
void GraphicsContext_setLineDash(void*, const double* dashes, uint64_t dashesCount, float dashOffset);
void GraphicsContext_setLineJoin(void*, uint8_t);
void GraphicsContext_setMiterLimit(void*, float);
void GraphicsContext_clip(void*, struct FloatRectRaw);
void GraphicsContext_clipRoundedRect(void*, struct FloatRoundedRectRaw);
void GraphicsContext_clipOut(void*, struct FloatRectRaw);
void GraphicsContext_clipOutRoundedRect(void*, struct FloatRoundedRectRaw);
void GraphicsContext_clipPath(void*, const void*, bool);
struct FloatSizeRaw GraphicsContext_drawText(void*, const void*, const void*, struct FloatPointRaw, uint32_t, struct OptionalUIntRaw);
const void* StringTruncator_centerTruncate(const void*, float, const void*);
const void* StringTruncator_rightTruncate(const void*, float, const void*);
void GraphicsContext_drawBidiText(void*, const void*, const void*, struct FloatPointRaw, bool);
void GraphicsContext_drawEmphasisMarks(void*, const void*, const void*, const void*, struct FloatPointRaw, uint32_t, struct OptionalUIntRaw);
struct FloatRectRaw GraphicsContext_computeUnderlineBoundsForText(void*, struct FloatRectRaw, bool);
void GraphicsContext_drawLineForText(void*, struct FloatRectRaw, bool printing, bool doubleUnderlines, uint8_t);
void GraphicsContext_drawDotsForDocumentMarker(void*, struct FloatRectRaw, uint8_t mode, struct ColorRaw color);
void GraphicsContext_drawLinesForText(void*, struct FloatPointRaw, float thickness, const double* widths, uint64_t widthsCount, bool printing, bool doubleUnderlines, uint8_t);
void GraphicsContext_drawDisplayListItems(void*, const void*, const void*, void*, struct FloatPointRaw);
void GraphicsContext_beginTransparencyLayer(void*, float);
void GraphicsContext_endTransparencyLayer(void*);
void GraphicsContext_scale(void*, float);
void GraphicsContext_rotate(void* p, float);
void GraphicsContext_translateBySize(void*, struct FloatSizeRaw);
void GraphicsContext_translateByPoint(void*, struct FloatPointRaw);
void GraphicsContext_translateByXy(void*, float, float);
void GraphicsContext_concatCTM(void*, struct AffineTransformRaw);
struct AffineTransformRaw GraphicsContext_getCTM(const void*, bool);
struct FloatSizeRaw GraphicsContext_scaleFactor(const void*);
void GraphicsContext_setContentfulPaintDetected(void*);
bool GraphicsContext_contentfulPaintDetected(const void*);
uint8_t GraphicsLayer_type(const void*);
void* GraphicsLayer_parent(const void*);
void GraphicsLayer_removeAllChildren(void*);
void GraphicsLayer_removeFromParent(void*);
void GraphicsLayer_setIsBackdropRoot(void*, bool);
bool GraphicsLayer_isBackdropRoot(const void*);
void GraphicsLayer_setReplicatedLayerPosition(void*, struct FloatPointRaw);
struct FloatSizeRaw GraphicsLayer_offsetFromRenderer(const void*);
void GraphicsLayer_setOffsetFromRenderer(void*, struct FloatSizeRaw, bool);
bool GraphicsLayer_drawsContent(const void*);
struct IntPointRaw GraphicsLayer_scrollOffset(const void*);
void GraphicsLayer_setScrollOffset(void*, struct IntPointRaw, bool);
struct FloatPointRaw GraphicsLayer_position(const void*);
void GraphicsLayer_setPosition(void*, struct FloatPointRaw);
struct FloatSizeRaw GraphicsLayer_size(const void*);
void GraphicsLayer_setSize(void*, struct FloatSizeRaw);
void GraphicsLayer_setBoundsOrigin(void*, struct FloatPointRaw);
void GraphicsLayer_syncBoundsOrigin(void*, struct FloatPointRaw);
void GraphicsLayer_setTransform(void*, const void*);
void GraphicsLayer_setChildrenTransform(void*, const void*);
void GraphicsLayer_setPreserves3D(void*, bool);
void GraphicsLayer_setMasksToBounds(void*, bool);
void GraphicsLayer_setDrawsContent(void*, bool);
void GraphicsLayer_setContentsVisible(void*, bool);
void GraphicsLayer_setUserInteractionEnabled(void*, bool);
void GraphicsLayer_setContentsOpaque(void*, bool);
void GraphicsLayer_setBackfaceVisibility(void*, bool);
void GraphicsLayer_setOpacity(void*, float);
void GraphicsLayer_setBlendMode(void*, uint8_t);
void GraphicsLayer_setPaintingPhase(void*, uint8_t);
void GraphicsLayer_setNeedsDisplay(void*);
void GraphicsLayer_setNeedsDisplayInRect(void*, struct FloatRectRaw, bool);
void GraphicsLayer_setContentsNeedsDisplay(void*);
void GraphicsLayer_markDamageRectsUnreliable(void*);
void GraphicsLayer_setContentsTilePhase(void*, struct FloatSizeRaw);
void GraphicsLayer_setContentsTileSize(void*, struct FloatSizeRaw);
void GraphicsLayer_setContentsRect(void*, struct FloatRectRaw);
void GraphicsLayer_setContentsClippingRect(void*, struct FloatRoundedRectRaw);
void GraphicsLayer_setContentsRectClipsDescendants(void*, bool);
void GraphicsLayer_setShapeLayerWindRule(void*, bool);
bool GraphicsLayer_usesContentsLayer(const void*);
void GraphicsLayer_setContentsMinificationFilter(void*, uint8_t);
void GraphicsLayer_setContentsMagnificationFilter(void*, uint8_t);
void GraphicsLayer_setShowRepaintCounter(void*, bool);
struct FloatSizeRaw GraphicsLayer_pixelAlignmentOffset(const void*);
void GraphicsLayer_setAppliesPageScale(void*, bool);
void GraphicsLayer_setAppliesDeviceScale(void*, bool);
bool GraphicsLayer_appliesDeviceScale(const void*);
void GraphicsLayer_setAllowsBackingStoreDetaching(void*, bool);
void GraphicsLayer_setAllowsTiling(void*, bool);
void GraphicsLayer_setShouldUpdateRootRelativeScaleFactor(void*, bool);
void GraphicsLayer_setTileCoverage(void*, uint8_t);
bool GraphicsLayer_supportsLayerType(uint8_t);
bool GraphicsLayer_supportsContentsTiling();
void GraphicsLayer_setShouldPaintUsingCompositeCopy(void*, bool);
void* FrameSelection_caretRendererWithoutUpdatingLayout(const void*);
const void* FrameSelection_selection(const void*);
void FrameSelection_setNeedsSelectionUpdate(void* p, bool);
void FrameSelection_paintCaret(void*, void*, int32_t, int32_t);
bool FrameSelection_isCaret(const void*);
bool FrameSelection_isFocusedAndActive(const void*);
bool FrameSelection_shouldShowBlockCursor(const void*);
bool VisibleSelection_hasEditableStyle(const void*);
void* DragCaretController_caretRenderer(const void*);
bool DragCaretController_isContentEditable(const void*);
void EventHandler_stopAutoscrollTimer(void*, bool);
void* EventHandler_autoscrollRenderer(const void*);
void EventHandler_scheduleCursorUpdate(void*);
void Style_loadPendingResources(const void* style, void* document, const void* element);
bool HTMLElement_hasFrameTag(const void*);
bool HTMLFrameSetElement_noResize(const void*);
int32_t HTMLFrameSetElement_totalRows(const void*);
int32_t HTMLFrameSetElement_totalCols(const void*);
int32_t HTMLFrameSetElement_border(const void*);
bool HTMLFrameSetElement_hasBorderColor(const void*);
struct IntSizeRaw HTMLCanvasElement_size(const void*);
void* HTMLCanvasElement_renderingContext(const void*);
bool CanvasRenderingContext_delegatesDisplay(const void*);
bool CanvasRenderingContext_is2dBase(const void*);
bool CanvasRenderingContext2DBase_isAccelerated(const void*);
void HTMLCanvasElement_paint(void*, void*, struct LayoutRectRaw);
void HTMLCanvasElement_setIsSnapshotting(void*, bool);
bool HTMLImageElement_allowsAnimation(const void*);
uint8_t HTMLImageElement_decodingMode(const void*);
bool HTMLOptionElement_selected(const void*, bool);
uint8_t HTMLImageElement_compositeOperator(const void*);
bool HTMLImageElement_isDeferred(const void*);
bool HTMLImageElement_allowsOrientationOverride(const void*);
const void* HTMLImageElement_currentURL(const void*);
const void* HTMLImageElement_altText(const void*);
bool SVGImage_isInSVGImage(const void*);
bool SVGElement_supportsMarkers(const void*);
bool SVGElement_hasRelativeLengths(const void*);
void SVGGraphicsElement_animatedLocalTransform(const void*, double*);
bool SVGGraphicsElement_shouldIsolateBlending(const void*);
void SVGGraphicsElement_setShouldIsolateBlending(void*, bool);
void SVGSVGElement_viewBox(const void*, float*);
bool SVGResourcesCache_hasCachedResourcesForRenderer(const void*);
void SVGResourcesCache_clientWasAddedToTree(void*);
void SVGResourcesCache_clientWillBeRemovedFromTree(void*);
void SVGResourcesCache_clientLayoutChanged(void*);
void SVGResourcesCache_clientStyleChanged(void*, uint8_t, const void*, const void*);
bool SVGSVGElement_hasEmptyViewBox(const void*);
void SVGSVGElement_currentTranslateValue(const void*, float*);
bool SVGSVGElement_resumePausedAnimationsIfNeeded(void*, int, int, int, int);
bool SVGSVGElement_hasIntrinsicWidth(const void*);
bool SVGSVGElement_hasIntrinsicHeight(const void*);
void* SVGSVGElement_intrinsicWidth(const void*);
void* SVGSVGElement_intrinsicHeight(const void*);
void SVGSVGElement_viewBoxToViewTransform(const void*, float, float, double*);
void* HTMLFrameOwnerElement_contentDocument(const void*);
void* HTMLFrameOwnerElement_contentRemoteFrame(const void*);
void HTMLFrameOwnerElement_scheduleInvalidateStyleAndLayerComposition(void*);
bool Widget_isLocalFrameView(const void*);
bool Widget_isRemoteFrameView(const void*);
bool Widget_transformsAffectFrameRect(void*);
void Widget_clipRectChanged(void*);
void Widget_willBeDestroyed(void*);
void Widget_ref(void*);
void Widget_deref(void*);
void* Widget_toLocalFrameView(void*);
void* Widget_toRemoteFrameView(void*);
void* ScrollView_asWidget(void*);
void LocalFrameView_didAddWidgetToRenderTree(void*, void*);
void LocalFrameView_willRemoveWidgetFromRenderTree(void*, void*);
void RenderWidget_moveWidgetToParentSoon(void*, void*);
void RenderWidget_widgetRendererMapAdd(void*, void*);
void RenderWidget_widgetRendererMapRemove(void*);
bool HTMLInputElement_hasAutoFillStrongPasswordButton(const void*);
const void* HTMLInputElement_altText(const void*);
bool HTMLInputElement_sizeShouldIncludeDecoration(const void*, int*);
float HTMLInputElement_decorationWidth(const void*);
void* HTMLInputElement_containerElement(const void*);
void* HTMLInputElement_innerBlockElement(const void*);
void* HTMLInputElement_innerSpinButtonElement(const void*);
void* HTMLInputElement_autoFillButtonElement(const void*);
int32_t HTMLOListElement_start(const void*);
uint32_t HTMLTableCellElement_colSpan(const void*);
uint32_t HTMLTableCellElement_rowSpan(const void*);
uint32_t HTMLTableColElement_span(const void*);
bool HTMLOListElement_isReversed(const void*);
void HTMLOListElement_itemCountChanged(void*);
const void* HTMLInputElement_displayString(const void*);
void* HTMLInputElement_icon(const void*);
void Icon_paint(void*, void*, struct FloatRectRaw);
bool HTMLInputElement_multiple(const void*);
bool HTMLInputElement_isFileUpload(const void*);
void* HTMLInputElement_files(void*);
uint32_t FileList_length(const void*);
bool FileList_isEmpty(const void*);
bool HTMLInputElement_canReceiveDroppedFiles(const void*);
const void* HTMLInputElement_valueWithDefault(const void*);
void* RenderTextFragment_createFromContentString(void*, const void*);
void* RenderImage_imageResource(void*);
void RenderImageResource_initialize(void*, void*);
void RenderImageResource_shutdown(void*);
void* RenderImageResource_cachedImage(const void*);
void* RenderImageResource_image(const void*, int, int);
bool RenderImageResource_errorOccurred(const void*);
bool RenderImageResource_imageHasRelativeWidth(const void*);
bool RenderImageResource_imageHasRelativeHeight(const void*);
void RenderImageResource_imageSize(const void*, float, int32_t*, int32_t*);
void RenderImageResource_intrinsicSize(const void*, float, int32_t*, int32_t*);
void RenderImageResource_setContainerContext(void*, int, int, const void*);
const void* RenderImageResource_imagePtr(const void*);
void* CachedImage_image(const void*);
void* CachedImage_imageForRenderer(void*, const void*);
bool CachedImage_hasImage(const void*);
bool CachedImage_currentFrameKnownToBeOpaque(void*, const void*);
void* CachedImage_brokenImage(const void*, float, float*);
bool CachedImage_willPaintBrokenImage(const void*);
bool CachedImage_canRender(void*, const void*, float);
bool CachedImage_isClientWaitingForAsyncDecoding(const void*, void*);
void CachedImage_addClientWaitingForAsyncDecoding(void*, void*);
void CachedImage_removeAllClientsWaitingForAsyncDecoding(void*);
void CachedResourceLoader_notifyFinished(void*, void*);
bool CachedResource_isLoaded(const void*);
bool CachedResource_isLoading(const void*);
void Image_ref(void*);
bool Image_isSVGImage(const void*);
void Image_startAnimation(void*);
void* Image_imageObserver(const void*);
void ImageObserver_deref(void*);
uint32_t ImageObserver_numberOfClients(const void*);
void SVGImage_scheduleStartAnimation(void*);
void* DeferrableOneShotTimer_new(void (*function)(void*), void* context, double delay);
void DeferrableOneShotTimer_destroy(void*);
void DeferrableOneShotTimer_restart(void*);
void DeferrableOneShotTimer_stop(void*);
bool DeferrableOneShotTimer_isActive(const void*);
bool BitmapImage_isAnimated(const void*);
bool BitmapImage_isLargeForDecoding(const void*);
bool BitmapImage_isAsyncDecodingEnabledForTesting(const void*);
struct FloatSizeRaw Image_size(const void*, uint8_t orientation);
void RenderTreeBuilder_attach(void*, void*);
void RenderTreeBuilder_destroy(void*);
void HTMLTextFormControlElement_updatePlaceholderVisibility(void*);
bool HTMLTextFormControlElement_isInnerTextElementEditable(const void*);
void* HTMLTextFormControlElement_innerTextElement(const void*);
void* HTMLTextFormControlElement_placeholderElement(const void*);
void* HTMLTextFormControlElement_createInnerTextStyle(void*, const void*);
uint32_t HTMLSelectElement_size(const void*);
int32_t HTMLSelectElement_activeSelectionStartListIndex(const void*);
int32_t HTMLSelectElement_activeSelectionEndListIndex(const void*);
void HTMLSelectElement_setActiveSelectionEndIndex(void*, int32_t);
bool HTMLSelectElement_allowsNonContiguousSelection(const void*);
unsigned HTMLTextAreaElement_cols(const void*);
unsigned HTMLTextAreaElement_rows(const void*);
const void* CharacterData_data(const void*);
uint32_t CharacterData_length(const void*);
bool CharacterData_containsOnlyASCIIWhitespace(const void*);
void* Editor_compositionNode(const void*);
uint32_t Editor_compositionStart(const void*);
uint32_t Editor_compositionEnd(const void*);
bool Editor_compositionUsesCustomUnderlines(const void*);
bool Editor_compositionUsesCustomHighlights(const void*);
bool Editor_markedTextMatchesAreHighlighted(const void*);
int32_t Editor_editingBehaviorType(const void*);
bool SecurityOrigin_isSameOriginDomain(const void*, const void*);
void* TransformState_create(bool, struct FloatPointRaw, struct FloatQuadRaw);
void* TransformState_create_from_point(bool, struct FloatPointRaw);
void TransformState_destroy(void*);
void TransformState_setTransformMatrixTracking(void*, uint8_t);
uint8_t TransformState_transformMatrixTracking(const void*);
void TransformState_move(void*, struct LayoutSizeRaw, uint8_t);
void TransformState_transformFromContainer(void*, const void*, uint8_t);
void TransformState_flatten(void*);
struct FloatPointRaw TransformState_lastPlanarPoint(const void*);
struct FloatQuadRaw TransformState_lastPlanarQuad(const void*);
struct FloatPointRaw TransformState_mappedPoint(const void*);
struct FloatQuadRaw TransformState_mappedQuad(const void*);
void* TransformState_releaseTrackedTransform(void*);
bool TransformState_direction(const void*);
void* TransformationMatrix_create();
void* TransformationMatrix_makeIdentity(void*);
struct FloatRectRaw TransformationMatrix_mapFloatRect(const void*, struct FloatRectRaw);
struct IntRectRaw TransformationMatrix_mapIntRect(const void* p, struct IntRectRaw);
struct LayoutRectRaw TransformationMatrix_mapLayoutRect(const void* p, struct LayoutRectRaw);
double TransformationMatrix_e(const void*);
void TransformationMatrix_setE(void*, double);
double TransformationMatrix_f(const void*);
void TransformationMatrix_setF(void*, double);
void* TransformationMatrix_multiply(void*, const void*);
void* TransformationMatrix_scaleNonUniform(void*, double, double);
void* TransformationMatrix_translate(void*, double, double);
void* TransformationMatrix_translateRight(void*, double, double);
void* TransformationMatrix_translateRight3d(void*, double, double, double);
void* TransformationMatrix_applyPerspective(void*, double);
bool TransformationMatrix_isInvertible(const void*);
void* TransformationMatrix_inverse(const void*);
bool TransformationMatrix_isAffine(const void*);
void TransformationMatrix_makeAffine(void*);
bool TransformationMatrix_isIntegerTranslation(const void*);
void* TransformationMatrix_copy(const void*);
void TransformationMatrix_destroy(const void*);
void RenderCounterSet_add(void* set, void* counter);
void RenderBoxSet_add(void* set, const void* box);
void* Styleable_create(void*, bool, uint32_t, const void*);
void* Styleable_fromElement(void*);
void Styleable_destroy(void*);
bool Styleable_hasRunningAcceleratedAnimations(const void*);
bool Styleable_capturedInViewTransition(const void*);
struct ChangedContextSensitiveProperties RenderStyle_changeRequiresLayout(const void*, const void*);
struct ChangedContextSensitiveProperties RenderStyle_changeRequiresPositionedLayoutOnly(const void*, const void*);
struct ChangedContextSensitiveProperties RenderStyle_changeRequiresLayerRepaint(const void*, const void*);
struct ChangedContextSensitiveProperties RenderStyle_changeRequiresRepaint(const void*, const void*);
struct ChangedContextSensitiveProperties RenderStyle_changeRequiresRepaintIfText(const void*, const void*);
struct ChangedContextSensitiveProperties RenderStyle_changeRequiresRecompositeLayer(const void*, const void*);
void RenderCounter_destroyCounterNodes(void*);
void RenderCounter_rendererStyleChanged(void*, const void*, const void*);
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

struct ShadowDataRaw {
    const void* x;
    const void* y;
    const void* spread;
    const void* radius;
    struct StyleColorRaw color;
    uint8_t style;
    bool isWebkitBoxShadow;
    const void* next;
};
struct ShadowDataRaw ShadowData_raw(const void*);
struct ColorRaw StyleColor_resolveColor(const void*, struct ColorRaw);
bool StyleColor_equals(const void*, const void*);
const void* TextResourceDecoder_encoding(const void*);
uint16_t TextEncoding_backslashAsCurrencySymbol(const void*);
void* InlineDisplayBoxScion_create(void*);
void InlineDisplayBoxScion_destroy(void*);
void* GlyphDisplayListCacheInlineDisplay_get(const void*, const void*, void*, const void*, const void*);
void* LegacyInlineTextBoxScion_create(void*);
void LegacyInlineTextBoxScion_destroy(void*);
void* ControlFactory_shared();
void* GlyphDisplayListCacheLegacyInlineTextBox_get(const void*, const void*, void*, const void*, const void*);
void* RenderTheme_singleton();
struct LayoutRectRaw RenderTheme_adjustedPaintRect(const void*, const void*, struct LayoutRectRaw);
const void* RenderTheme_fileListDefaultLabel(const void*, bool);
const void* RenderTheme_fileListNameForWidth(const void*, const void*, const void*, int32_t, bool);
bool RenderTheme_canCreateControlPartForRenderer(const void*, const void*);
bool RenderTheme_supportsFocusRing(const void*, const void* style);
bool RenderTheme_canCreateControlPartForBorderOnly(const void*, const void*);
bool RenderTheme_canCreateControlPartForDecorations(const void*, const void*);
void* RenderTheme_createControlPart(const void*, const void*);
uint8_t ControlPart_type(const void*);
void ControlPart_deref(void*);
bool RenderTheme_paintControlPart(const void*, const void*, void*, const void*, struct LayoutRectRaw);
bool RenderTheme_paint(const void*, const void*, const void*, struct LayoutRectRaw);
bool RenderTheme_paintBorderOnly(const void*, const void*, const void*, struct LayoutRectRaw);
void RenderTheme_paintDecorations(const void*, const void*, const void*, struct LayoutRectRaw);
struct FloatRectRaw RenderTheme_adjustRepaintRect(const void*, const void*, struct FloatRectRaw);
int32_t RenderTheme_baselinePosition(const void*, const void*);
struct ColorRaw RenderTheme_activeSelectionBackgroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_inactiveSelectionBackgroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_transformSelectionBackgroundColor(const void*, struct ColorRaw, uint32_t);
struct ColorRaw RenderTheme_activeSelectionForegroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_inactiveSelectionForegroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_activeListBoxSelectionBackgroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_activeListBoxSelectionForegroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_inactiveListBoxSelectionBackgroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_inactiveListBoxSelectionForegroundColor(const void*, uint32_t);
struct ColorRaw RenderTheme_textSearchHighlightColor(const void*, uint32_t);
struct ColorRaw RenderTheme_annotationHighlightColor(const void*, uint32_t);
struct ColorRaw RenderTheme_defaultButtonTextColor(const void*, uint32_t);
struct ColorRaw RenderTheme_documentMarkerLineColor(const void*, const void*, uint8_t);
struct ColorRaw RenderTheme_focusRingColor(const void*, uint32_t);
void* Path_create();
void* Path_create_from_points(uint32_t n, const float* x, const float* y);
void Path_destroy(const void*);
void Path_moveTo(void*, struct FloatPointRaw);
void Path_addLineTo(void*, struct FloatPointRaw);
void Path_addBezierCurveTo(void*, struct FloatPointRaw, struct FloatPointRaw, struct FloatPointRaw);
void Path_addRect(void*, struct FloatRectRaw);
void Path_addRoundedRect(void*, struct FloatRoundedRectRaw, bool);
void Path_addRoundedRectSameRadii(void*, struct FloatRectRaw, struct FloatSizeRaw, bool);
void Path_addLayoutRoundedRect(void*, struct RoundedRectRaw);
void Path_translate(void* p, struct FloatSizeRaw);
void Path_transform(void* p, struct AffineTransformRaw);
bool Path_isEmpty(const void*);
bool Path_definitelySingleLine(const void*);
float Path_length(const void*);
struct FloatRectRaw Path_fastBoundingRect(const void*);
struct FloatRectRaw Path_boundingRect(const void*);
bool ScrollbarTheme_usesOverlayScrollbars(const void*);
int ScrollbarTheme_scrollbarThickness(void*, uint8_t, uint8_t);
void* ScrollbarTheme_theme();
void TextStream_writeChars(void*, const char*);
void TextStream_writeInt(void*, int32_t);
void TextStream_writeString(void*, const void*);
void TextStream_writeStringView(void*, const void*);
void TextStream_indent(void*);
void* Text_renderer(const void*);
void* Resolver_styleForPseudoElement(void*, void*, struct PseudoElementRequestRaw, const void*);
void EventRegionContext_unite(void*, struct FloatRoundedRectRaw, void*, const void*, bool);
bool EventRegionContext_contains(void*, struct IntRectRaw);
struct ColorRaw Color_toSRGBALossy(struct ColorRaw);
double Color_luminance(struct ColorRaw);
struct ColorRaw Color_lightened(struct ColorRaw);
struct ColorRaw Color_darkened(struct ColorRaw);
struct ColorRaw Color_invertedColorWithAlpha(struct ColorRaw, float);
struct ColorRaw Color_colorWithAlphaMultipliedBy(struct ColorRaw, float);
struct ColorRaw Color_colorWithAlpha(struct ColorRaw, float);

bool Node_canContainRangeEndPoint(const void*);
int32_t Node_computeEditability(const void*, int32_t, int32_t);
bool Node_contains(const void*, void*);
bool Node_containsIncludingShadowDOM(const void*, void*);
void* Node_firstChild(const void*);
bool Node_hasBlockquoteTagName(const void*);
bool Node_hasBrTagName(const void*);
bool Node_hasDdTagName(const void*);
bool Node_hasDivTagName(const void*);
bool Node_hasDlTagName(const void*);
bool Node_hasDtTagName(const void*);
bool Node_hasH1TagName(const void*);
bool Node_hasH2TagName(const void*);
bool Node_hasH3TagName(const void*);
bool Node_hasH4TagName(const void*);
bool Node_hasH5TagName(const void*);
bool Node_hasH6TagName(const void*);
bool Node_hasHtmlTagName(const void*);
bool Node_hasLiTagName(const void*);
bool Node_hasListingTagName(const void*);
bool Node_hasMeterTagName(const void*);
bool Node_hasOlTagName(const void*);
bool Node_hasPTagName(const void*);
bool Node_hasPictureTagName(const void*);
bool Node_hasPreTagName(const void*);
bool Node_hasProgressTagName(const void*);
bool Node_hasRichlyEditableStyle(const void*);
bool Node_hasTdTagName(const void*);
bool Node_hasThTagName(const void*);
bool Node_hasTrTagName(const void*);
bool Node_hasUlTagName(const void*);
bool Node_hasXmpTagName(const void*);
bool Node_isCharacterDataNode(const void*);
bool Node_isConnected(const void*);
bool Node_isDescendantOrShadowDescendantOf(const void*, void*);
bool Node_isInShadowTree(const void*);
bool Node_isShadowRoot(const void*);
bool Node_isTextNode(const void*);
void* Node_lastChild(const void*);
void* Node_lastDescendant(const void*);
void* Node_nextSibling(const void*);
void* Node_nonShadowBoundaryParentNode(const void*);
void* Node_parentInComposedTree(const void*);
void* Node_parentNode(const void*);
void* Node_parentOrShadowHostNode(const void*);
void* Node_previousSibling(const void*);
void* Node_protectedDocument(const void*);
void* Node_protectedParentNode(const void*);
void* Node_protectedParentOrShadowHostNode(const void*);
void* Node_protectedPreviousSibling(const void*);
void* Node_rootEditableElement(const void*);
void* Node_traverseToChildAt(const void*, uint32_t);
bool Document_inDesignMode(const void*);
int32_t Document_updateLayoutIgnorePendingStylesheets(void*);
const void* Element_classAttributeWithoutSynchronization(const void*);
bool Element_hasEquivalentAttributes(const void*, void*);
const void* Element_localName(const void*);
const void* Element_roleAttributeWithoutSynchronization(const void*);
const void* Element_typeAttributeWithoutSynchronization(const void*);
const void* HTMLDetailsElement_openAttributeWithoutSynchronization(const void*);
bool Node_connectedInSameTreeScope(const void*, const void*);
void* ComposedTreeIterator_firstChildInComposedTreeIgnoringUserAgentShadow(void*);
bool ImageOverlay_hasOverlay(const void*);
void* NodeTraversal_next(const void*);
void* NodeTraversal_next_2(const void*, const void*);
void* ComposedTreeIterator_nextInComposedTreeIgnoringUserAgentShadow(void*);
void* ComposedTreeIterator_nextSiblingInComposedTreeIgnoringUserAgentShadow(void*);
void* NodeTraversal_nextSkippingChildren(const void*);
void* NodeTraversal_nextSkippingChildren_2(const void*, const void*);
void* NodeTraversal_previousPostOrder(const void*, const void*);
void* SearchBuffer_create(const void*, uint32_t);
uint64_t SearchBuffer_append(void*, const void*);
bool SearchBuffer_needsMoreContext(const void*);
void SearchBuffer_prependContext(void*, const void*);
void SearchBuffer_reachedBreak(void*);
uint64_t SearchBuffer_search(void*, uint64_t*);
bool SearchBuffer_atBreak(const void*);
void SearchBuffer_destroy(void*);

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
struct RenderStyleInheritedFlagsRaw RenderStyle_inheritedFlags(const void*);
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
struct RenderStyleNonInheritedFlagsRaw RenderStyle_nonInheritedFlags(const void*);

struct StyleSurroundDataRaw {
    bool hasExplicitlySetBorderBottomLeftRadius;
    bool hasExplicitlySetBorderBottomRightRadius;
    bool hasExplicitlySetBorderTopLeftRadius;
    bool hasExplicitlySetBorderTopRightRadius;
    struct LengthBoxRaw offset;
    struct LengthBoxRaw margin;
    struct LengthBoxRaw padding;
};
struct StyleSurroundDataRaw RenderStyle_surroundData(const void*);
struct StyleMiscNonInheritedDataRaw {
    float opacity;
    double aspectRatioWidth;
    double aspectRatioHeight;
    struct LengthPointRaw objectPosition;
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
struct StyleMiscNonInheritedDataRaw RenderStyle_miscNonInheritedData(const void*);
struct StyleRareNonInheritedDataRaw {
    struct LengthRaw perspectiveOriginX;
    struct LengthRaw perspectiveOriginY;
    uint64_t maxLines;
    uint8_t overflowContinue;
    struct LengthBoxRaw clip;
    struct LengthBoxRaw scrollMargin;
    struct LengthBoxRaw scrollPadding;
    struct LengthSizeRaw pageSize;
    struct LengthRaw shapeMargin;
    float shapeImageThreshold;
    float perspective;
    struct StyleColorRaw textDecorationColor;
    struct GapLengthRaw columnGap;
    struct GapLengthRaw rowGap;
    struct LengthRaw offsetDistance;
    struct LengthPointRaw offsetPosition;
    struct LengthPointRaw offsetAnchor;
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
struct StyleRareNonInheritedDataRaw RenderStyle_rareNonInheritedData(const void*);
struct StyleRareInheritedDataRaw {
    float textStrokeWidth;
    struct StyleColorRaw textStrokeColor;
    struct StyleColorRaw textFillColor;
    struct StyleColorRaw textEmphasisColor;
    struct StyleColorRaw visitedLinkTextStrokeColor;
    struct StyleColorRaw visitedLinkTextFillColor;
    struct StyleColorRaw visitedLinkTextEmphasisColor;
    struct StyleColorRaw caretColor;
    struct StyleColorRaw visitedLinkCaretColor;
    struct StyleColorRaw accentColor;
    struct LengthRaw indent;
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
    struct LengthRaw strokeWidth;
    struct StyleColorRaw strokeColor;
    struct StyleColorRaw visitedLinkStrokeColor;
    int16_t hyphenationLimitBefore;
    int16_t hyphenationLimitAfter;
    int16_t hyphenationLimitLines;
};
struct StyleRareInheritedDataRaw RenderStyle_rareInheritedData(const void*);
struct StyleInheritedDataRaw {
    float horizontalBorderSpacing;
    float verticalBorderSpacing;
    struct LengthRaw lineHeight;
    struct ColorRaw color;
    struct ColorRaw visitedLinkColor;
};
struct StyleInheritedDataRaw RenderStyle_inheritedData(const void*);

struct StyleBoxDataRaw {
    struct LengthRaw width;
    struct LengthRaw height;
    struct LengthRaw minWidth;
    struct LengthRaw maxWidth;
    struct LengthRaw minHeight;
    struct LengthRaw maxHeight;
    struct LengthRaw verticalAlignLength;
    int32_t specifiedZIndex;
    int32_t usedZIndex;
    bool hasAutoSpecifiedZIndex;
    bool hasAutoUsedZIndex;
    uint8_t boxSizing;
    uint8_t boxDecorationBreak;
    uint8_t verticalAlign;
};
struct StyleBoxDataRaw RenderStyle_boxData(const void*);

struct StyleDeprecatedFlexibleBoxDataRaw {
    float flex;
    uint32_t flexGroup;
    uint32_t ordinalGroup;
    uint8_t align;
    uint8_t pack;
    uint8_t orient;
    uint8_t lines;
};
struct StyleDeprecatedFlexibleBoxDataRaw RenderStyle_deprecatedFlexibleBoxData(const void*);
struct StyleFlexibleBoxDataRaw {
    float flexGrow;
    float flexShrink;
    struct LengthRaw flexBasis;
    uint8_t flexDirection;
    uint8_t flexWrap;
};
struct StyleFlexibleBoxDataRaw RenderStyle_flexibleBoxData(const void*);
struct StyleMultiColDataRaw {
    float width;
    uint16_t count;
    struct StyleColorRaw visitedLinkColumnRuleColor;
    bool autoWidth;
    bool autoCount;
    uint8_t fill;
    uint8_t columnSpan;
    uint8_t axis;
    uint8_t progression;
};
struct StyleMultiColDataRaw RenderStyle_multiColData(const void*);
struct StyleTransformDataRaw {
    struct LengthRaw x;
    struct LengthRaw y;
    float z;
    uint8_t transformBox;
};
struct StyleTransformDataRaw RenderStyle_transformData(const void*);

struct BorderDataRaw {
    struct BorderValueRaw left;
    struct BorderValueRaw right;
    struct BorderValueRaw top;
    struct BorderValueRaw bottom;
    struct BorderDataRadiiRaw radii;
};
struct BorderDataRaw RenderStyle_borderData(const void*);

struct StyleBackgroundDataRaw {
    struct StyleColorRaw color;
};
struct StyleBackgroundDataRaw RenderStyle_backgroundData(const void*);
struct StyleVisitedLinkColorDataRaw {
    struct StyleColorRaw background;
    struct StyleColorRaw borderLeft;
    struct StyleColorRaw borderRight;
    struct StyleColorRaw borderTop;
    struct StyleColorRaw borderBottom;
    struct StyleColorRaw textDecoration;
    struct StyleColorRaw outline;
};
struct StyleVisitedLinkColorDataRaw RenderStyle_visitedLinkColorData(const void*);
