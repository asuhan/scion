/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 * Copyright (C) 2003-2023 Apple Inc. All rights reserved.
 * Copyright (C) 2014-2021 Google Inc. All rights reserved.
 * Copyright (C) 2006 Graham Dennis (graham.dennis@gmail.com)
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

typealias LayoutBoxExtent = RectEdges<LayoutUnit>

enum CSSPropertyID: UInt16 {
  case CSSPropertyInvalid
  case CSSPropertyCustom
  case CSSPropertyColorScheme
  case CSSPropertyRubyPosition
  case CSSPropertyWritingMode
  case CSSPropertyWebkitRubyPosition
  case CSSPropertyColor
  case CSSPropertyDirection
  case CSSPropertyDisplay
  case CSSPropertyFontFamily
  case CSSPropertyFontFeatureSettings
  case CSSPropertyFontKerning
  case CSSPropertyFontOpticalSizing
  case CSSPropertyFontPalette
  case CSSPropertyFontSize
  case CSSPropertyFontSizeAdjust
  case CSSPropertyFontStretch
  case CSSPropertyFontStyle
  case CSSPropertyFontSynthesisSmallCaps
  case CSSPropertyFontSynthesisStyle
  case CSSPropertyFontSynthesisWeight
  case CSSPropertyFontVariantAlternates
  case CSSPropertyFontVariantCaps
  case CSSPropertyFontVariantEastAsian
  case CSSPropertyFontVariantEmoji
  case CSSPropertyFontVariantLigatures
  case CSSPropertyFontVariantNumeric
  case CSSPropertyFontVariantPosition
  case CSSPropertyFontVariationSettings
  case CSSPropertyFontWeight
  case CSSPropertyTextOrientation
  case CSSPropertyTextRendering
  case CSSPropertyZoom
  case CSSPropertyWebkitFontSmoothing
  case CSSPropertyWebkitLocale
  case CSSPropertyWebkitTextZoom
  case CSSPropertyLetterSpacing
  case CSSPropertyTextAutospace
  case CSSPropertyTextSpacingTrim
  case CSSPropertyAccentColor
  case CSSPropertyAdditiveSymbols
  case CSSPropertyAlignContent
  case CSSPropertyAlignItems
  case CSSPropertyAlignSelf
  case CSSPropertyAlignmentBaseline
  case CSSPropertyAnchorName
  case CSSPropertyAnimationComposition
  case CSSPropertyAnimationDelay
  case CSSPropertyAnimationDirection
  case CSSPropertyAnimationDuration
  case CSSPropertyAnimationFillMode
  case CSSPropertyAnimationIterationCount
  case CSSPropertyAnimationName
  case CSSPropertyAnimationPlayState
  case CSSPropertyAnimationTimeline
  case CSSPropertyAnimationTimingFunction
  case CSSPropertyAppearance
  case CSSPropertyAspectRatio
  case CSSPropertyBackdropFilter
  case CSSPropertyBackfaceVisibility
  case CSSPropertyBackgroundAttachment
  case CSSPropertyBackgroundBlendMode
  case CSSPropertyBackgroundClip
  case CSSPropertyBackgroundColor
  case CSSPropertyBackgroundImage
  case CSSPropertyBackgroundOrigin
  case CSSPropertyBackgroundPositionX
  case CSSPropertyBackgroundPositionY
  case CSSPropertyBackgroundRepeat
  case CSSPropertyBackgroundSize
  case CSSPropertyBasePalette
  case CSSPropertyBaselineShift
  case CSSPropertyBlockEllipsis
  case CSSPropertyBlockStepInsert
  case CSSPropertyBlockStepSize
  case CSSPropertyBorderCollapse
  case CSSPropertyBorderImageOutset
  case CSSPropertyBorderImageRepeat
  case CSSPropertyBorderImageSlice
  case CSSPropertyBorderImageSource
  case CSSPropertyBorderImageWidth
  case CSSPropertyBoxShadow
  case CSSPropertyBoxSizing
  case CSSPropertyBreakAfter
  case CSSPropertyBreakBefore
  case CSSPropertyBreakInside
  case CSSPropertyBufferedRendering
  case CSSPropertyCaptionSide
  case CSSPropertyCaretColor
  case CSSPropertyClear
  case CSSPropertyClip
  case CSSPropertyClipPath
  case CSSPropertyClipRule
  case CSSPropertyColorInterpolation
  case CSSPropertyColorInterpolationFilters
  case CSSPropertyColumnCount
  case CSSPropertyColumnFill
  case CSSPropertyColumnGap
  case CSSPropertyColumnRuleColor
  case CSSPropertyColumnRuleStyle
  case CSSPropertyColumnRuleWidth
  case CSSPropertyColumnSpan
  case CSSPropertyColumnWidth
  case CSSPropertyContain
  case CSSPropertyContainerName
  case CSSPropertyContainerType
  case CSSPropertyContent
  case CSSPropertyContentVisibility
  case CSSPropertyContinue
  case CSSPropertyCounterIncrement
  case CSSPropertyCounterReset
  case CSSPropertyCounterSet
  case CSSPropertyCursor
  case CSSPropertyCx
  case CSSPropertyCy
  case CSSPropertyD
  case CSSPropertyDominantBaseline
  case CSSPropertyEmptyCells
  case CSSPropertyFallback
  case CSSPropertyFieldSizing
  case CSSPropertyFill
  case CSSPropertyFillOpacity
  case CSSPropertyFillRule
  case CSSPropertyFilter
  case CSSPropertyFlexBasis
  case CSSPropertyFlexDirection
  case CSSPropertyFlexGrow
  case CSSPropertyFlexShrink
  case CSSPropertyFlexWrap
  case CSSPropertyFloat
  case CSSPropertyFloodColor
  case CSSPropertyFloodOpacity
  case CSSPropertyFontDisplay
  case CSSPropertyGlyphOrientationHorizontal
  case CSSPropertyGlyphOrientationVertical
  case CSSPropertyGridAutoColumns
  case CSSPropertyGridAutoFlow
  case CSSPropertyGridAutoRows
  case CSSPropertyGridColumnEnd
  case CSSPropertyGridColumnStart
  case CSSPropertyGridRowEnd
  case CSSPropertyGridRowStart
  case CSSPropertyGridTemplateAreas
  case CSSPropertyGridTemplateColumns
  case CSSPropertyGridTemplateRows
  case CSSPropertyHangingPunctuation
  case CSSPropertyHyphenateCharacter
  case CSSPropertyHyphens
  case CSSPropertyImageOrientation
  case CSSPropertyImageRendering
  case CSSPropertyInherits
  case CSSPropertyInitialValue
  case CSSPropertyInputSecurity
  case CSSPropertyIsolation
  case CSSPropertyJustifyContent
  case CSSPropertyJustifyItems
  case CSSPropertyJustifySelf
  case CSSPropertyLightingColor
  case CSSPropertyLineBreak
  case CSSPropertyLineFitEdge
  case CSSPropertyLineHeight
  case CSSPropertyListStyleImage
  case CSSPropertyListStylePosition
  case CSSPropertyListStyleType
  case CSSPropertyMarginTrim
  case CSSPropertyMarkerEnd
  case CSSPropertyMarkerMid
  case CSSPropertyMarkerStart
  case CSSPropertyMaskBorderOutset
  case CSSPropertyMaskBorderRepeat
  case CSSPropertyMaskBorderSlice
  case CSSPropertyMaskBorderSource
  case CSSPropertyMaskBorderWidth
  case CSSPropertyMaskClip
  case CSSPropertyMaskComposite
  case CSSPropertyMaskImage
  case CSSPropertyMaskMode
  case CSSPropertyMaskOrigin
  case CSSPropertyMaskRepeat
  case CSSPropertyMaskSize
  case CSSPropertyMaskType
  case CSSPropertyMasonryAutoFlow
  case CSSPropertyMathStyle
  case CSSPropertyMaxLines
  case CSSPropertyMixBlendMode
  case CSSPropertyNavigation
  case CSSPropertyNegative
  case CSSPropertyObjectFit
  case CSSPropertyObjectPosition
  case CSSPropertyOffsetAnchor
  case CSSPropertyOffsetDistance
  case CSSPropertyOffsetPath
  case CSSPropertyOffsetPosition
  case CSSPropertyOffsetRotate
  case CSSPropertyOpacity
  case CSSPropertyOrder
  case CSSPropertyOrphans
  case CSSPropertyOutlineColor
  case CSSPropertyOutlineOffset
  case CSSPropertyOutlineStyle
  case CSSPropertyOutlineWidth
  case CSSPropertyOverflowAnchor
  case CSSPropertyOverflowWrap
  case CSSPropertyOverflowX
  case CSSPropertyOverflowY
  case CSSPropertyOverrideColors
  case CSSPropertyPad
  case CSSPropertyPage
  case CSSPropertyPaintOrder
  case CSSPropertyPerspective
  case CSSPropertyPerspectiveOriginX
  case CSSPropertyPerspectiveOriginY
  case CSSPropertyPointerEvents
  case CSSPropertyPosition
  case CSSPropertyPositionAnchor
  case CSSPropertyPrefix
  case CSSPropertyPrintColorAdjust
  case CSSPropertyQuotes
  case CSSPropertyR
  case CSSPropertyRange
  case CSSPropertyResize
  case CSSPropertyRotate
  case CSSPropertyRowGap
  case CSSPropertyRubyAlign
  case CSSPropertyRubyOverhang
  case CSSPropertyRx
  case CSSPropertyRy
  case CSSPropertyScale
  case CSSPropertyScrollBehavior
  case CSSPropertyScrollSnapAlign
  case CSSPropertyScrollSnapStop
  case CSSPropertyScrollSnapType
  case CSSPropertyScrollTimelineAxis
  case CSSPropertyScrollTimelineName
  case CSSPropertyScrollbarColor
  case CSSPropertyScrollbarGutter
  case CSSPropertyScrollbarWidth
  case CSSPropertyShapeImageThreshold
  case CSSPropertyShapeMargin
  case CSSPropertyShapeOutside
  case CSSPropertyShapeRendering
  case CSSPropertySize
  case CSSPropertySizeAdjust
  case CSSPropertySpeakAs
  case CSSPropertySrc
  case CSSPropertyStopColor
  case CSSPropertyStopOpacity
  case CSSPropertyStroke
  case CSSPropertyStrokeColor
  case CSSPropertyStrokeDasharray
  case CSSPropertyStrokeDashoffset
  case CSSPropertyStrokeLinecap
  case CSSPropertyStrokeLinejoin
  case CSSPropertyStrokeMiterlimit
  case CSSPropertyStrokeOpacity
  case CSSPropertyStrokeWidth
  case CSSPropertySuffix
  case CSSPropertySymbols
  case CSSPropertySyntax
  case CSSPropertySystem
  case CSSPropertyTabSize
  case CSSPropertyTableLayout
  case CSSPropertyTextAlign
  case CSSPropertyTextAlignLast
  case CSSPropertyTextAnchor
  case CSSPropertyTextBoxEdge
  case CSSPropertyTextBoxTrim
  case CSSPropertyTextCombineUpright
  case CSSPropertyTextDecorationColor
  case CSSPropertyTextDecorationLine
  case CSSPropertyTextDecorationSkipInk
  case CSSPropertyTextDecorationStyle
  case CSSPropertyTextDecorationThickness
  case CSSPropertyTextEmphasisColor
  case CSSPropertyTextEmphasisPosition
  case CSSPropertyTextEmphasisStyle
  case CSSPropertyTextGroupAlign
  case CSSPropertyTextIndent
  case CSSPropertyTextJustify
  case CSSPropertyTextOverflow
  case CSSPropertyTextShadow
  case CSSPropertyTextTransform
  case CSSPropertyTextUnderlineOffset
  case CSSPropertyTextUnderlinePosition
  case CSSPropertyTextWrapMode
  case CSSPropertyTextWrapStyle
  case CSSPropertyTimelineScope
  case CSSPropertyTouchAction
  case CSSPropertyTransform
  case CSSPropertyTransformBox
  case CSSPropertyTransformOriginX
  case CSSPropertyTransformOriginY
  case CSSPropertyTransformOriginZ
  case CSSPropertyTransformStyle
  case CSSPropertyTransitionBehavior
  case CSSPropertyTransitionDelay
  case CSSPropertyTransitionDuration
  case CSSPropertyTransitionProperty
  case CSSPropertyTransitionTimingFunction
  case CSSPropertyTranslate
  case CSSPropertyTypes
  case CSSPropertyUnicodeBidi
  case CSSPropertyUnicodeRange
  case CSSPropertyVectorEffect
  case CSSPropertyVerticalAlign
  case CSSPropertyViewTimelineAxis
  case CSSPropertyViewTimelineInset
  case CSSPropertyViewTimelineName
  case CSSPropertyViewTransitionClass
  case CSSPropertyViewTransitionName
  case CSSPropertyVisibility
  case CSSPropertyWhiteSpaceCollapse
  case CSSPropertyWidows
  case CSSPropertyWillChange
  case CSSPropertyWordBreak
  case CSSPropertyX
  case CSSPropertyY
  case CSSPropertyZIndex
  case CSSPropertyAppleColorFilter
  case CSSPropertyWebkitBackdropFilter
  case CSSPropertyWebkitBackgroundClip
  case CSSPropertyWebkitBackgroundOrigin
  case CSSPropertyWebkitBorderHorizontalSpacing
  case CSSPropertyWebkitBorderVerticalSpacing
  case CSSPropertyWebkitBoxAlign
  case CSSPropertyWebkitBoxDecorationBreak
  case CSSPropertyWebkitBoxDirection
  case CSSPropertyWebkitBoxFlex
  case CSSPropertyWebkitBoxFlexGroup
  case CSSPropertyWebkitBoxLines
  case CSSPropertyWebkitBoxOrdinalGroup
  case CSSPropertyWebkitBoxOrient
  case CSSPropertyWebkitBoxPack
  case CSSPropertyWebkitBoxReflect
  case CSSPropertyWebkitBoxShadow
  case CSSPropertyWebkitColumnAxis
  case CSSPropertyWebkitColumnProgression
  case CSSPropertyWebkitCursorVisibility
  case CSSPropertyWebkitFontSizeDelta
  case CSSPropertyWebkitHyphenateLimitAfter
  case CSSPropertyWebkitHyphenateLimitBefore
  case CSSPropertyWebkitHyphenateLimitLines
  case CSSPropertyWebkitInitialLetter
  case CSSPropertyWebkitLineAlign
  case CSSPropertyWebkitLineBoxContain
  case CSSPropertyWebkitLineClamp
  case CSSPropertyWebkitLineGrid
  case CSSPropertyWebkitLineSnap
  case CSSPropertyWebkitMarqueeDirection
  case CSSPropertyWebkitMarqueeIncrement
  case CSSPropertyWebkitMarqueeRepetition
  case CSSPropertyWebkitMarqueeSpeed
  case CSSPropertyWebkitMarqueeStyle
  case CSSPropertyWebkitMaskClip
  case CSSPropertyWebkitMaskComposite
  case CSSPropertyWebkitMaskPositionX
  case CSSPropertyWebkitMaskPositionY
  case CSSPropertyWebkitMaskSourceType
  case CSSPropertyWebkitNbspMode
  case CSSPropertyWebkitRtlOrdering
  case CSSPropertyWebkitTapHighlightColor
  case CSSPropertyWebkitTextCombine
  case CSSPropertyWebkitTextDecorationsInEffect
  case CSSPropertyWebkitTextFillColor
  case CSSPropertyWebkitTextSecurity
  case CSSPropertyWebkitTextStrokeColor
  case CSSPropertyWebkitTextStrokeWidth
  case CSSPropertyWebkitUserDrag
  case CSSPropertyWebkitUserModify
  case CSSPropertyWebkitUserSelect
  case CSSPropertyWordSpacing
  case CSSPropertyBlockSize
  case CSSPropertyBorderBlockEndColor
  case CSSPropertyBorderBlockEndStyle
  case CSSPropertyBorderBlockEndWidth
  case CSSPropertyBorderBlockStartColor
  case CSSPropertyBorderBlockStartStyle
  case CSSPropertyBorderBlockStartWidth
  case CSSPropertyBorderBottomColor
  case CSSPropertyBorderBottomLeftRadius
  case CSSPropertyBorderBottomRightRadius
  case CSSPropertyBorderBottomStyle
  case CSSPropertyBorderBottomWidth
  case CSSPropertyBorderEndEndRadius
  case CSSPropertyBorderEndStartRadius
  case CSSPropertyBorderInlineEndColor
  case CSSPropertyBorderInlineEndStyle
  case CSSPropertyBorderInlineEndWidth
  case CSSPropertyBorderInlineStartColor
  case CSSPropertyBorderInlineStartStyle
  case CSSPropertyBorderInlineStartWidth
  case CSSPropertyBorderLeftColor
  case CSSPropertyBorderLeftStyle
  case CSSPropertyBorderLeftWidth
  case CSSPropertyBorderRightColor
  case CSSPropertyBorderRightStyle
  case CSSPropertyBorderRightWidth
  case CSSPropertyBorderStartEndRadius
  case CSSPropertyBorderStartStartRadius
  case CSSPropertyBorderTopColor
  case CSSPropertyBorderTopLeftRadius
  case CSSPropertyBorderTopRightRadius
  case CSSPropertyBorderTopStyle
  case CSSPropertyBorderTopWidth
  case CSSPropertyBottom
  case CSSPropertyContainIntrinsicBlockSize
  case CSSPropertyContainIntrinsicHeight
  case CSSPropertyContainIntrinsicInlineSize
  case CSSPropertyContainIntrinsicWidth
  case CSSPropertyHeight
  case CSSPropertyInlineSize
  case CSSPropertyInsetBlockEnd
  case CSSPropertyInsetBlockStart
  case CSSPropertyInsetInlineEnd
  case CSSPropertyInsetInlineStart
  case CSSPropertyLeft
  case CSSPropertyMarginBlockEnd
  case CSSPropertyMarginBlockStart
  case CSSPropertyMarginBottom
  case CSSPropertyMarginInlineEnd
  case CSSPropertyMarginInlineStart
  case CSSPropertyMarginLeft
  case CSSPropertyMarginRight
  case CSSPropertyMarginTop
  case CSSPropertyMaxBlockSize
  case CSSPropertyMaxHeight
  case CSSPropertyMaxInlineSize
  case CSSPropertyMaxWidth
  case CSSPropertyMinBlockSize
  case CSSPropertyMinHeight
  case CSSPropertyMinInlineSize
  case CSSPropertyMinWidth
  case CSSPropertyOverscrollBehaviorBlock
  case CSSPropertyOverscrollBehaviorInline
  case CSSPropertyOverscrollBehaviorX
  case CSSPropertyOverscrollBehaviorY
  case CSSPropertyPaddingBlockEnd
  case CSSPropertyPaddingBlockStart
  case CSSPropertyPaddingBottom
  case CSSPropertyPaddingInlineEnd
  case CSSPropertyPaddingInlineStart
  case CSSPropertyPaddingLeft
  case CSSPropertyPaddingRight
  case CSSPropertyPaddingTop
  case CSSPropertyRight
  case CSSPropertyScrollMarginBlockEnd
  case CSSPropertyScrollMarginBlockStart
  case CSSPropertyScrollMarginBottom
  case CSSPropertyScrollMarginInlineEnd
  case CSSPropertyScrollMarginInlineStart
  case CSSPropertyScrollMarginLeft
  case CSSPropertyScrollMarginRight
  case CSSPropertyScrollMarginTop
  case CSSPropertyScrollPaddingBlockEnd
  case CSSPropertyScrollPaddingBlockStart
  case CSSPropertyScrollPaddingBottom
  case CSSPropertyScrollPaddingInlineEnd
  case CSSPropertyScrollPaddingInlineStart
  case CSSPropertyScrollPaddingLeft
  case CSSPropertyScrollPaddingRight
  case CSSPropertyScrollPaddingTop
  case CSSPropertyTop
  case CSSPropertyWidth
  case CSSPropertyAll
  case CSSPropertyAnimation
  case CSSPropertyBackground
  case CSSPropertyBackgroundPosition
  case CSSPropertyBorder
  case CSSPropertyBorderBlock
  case CSSPropertyBorderBlockColor
  case CSSPropertyBorderBlockEnd
  case CSSPropertyBorderBlockStart
  case CSSPropertyBorderBlockStyle
  case CSSPropertyBorderBlockWidth
  case CSSPropertyBorderBottom
  case CSSPropertyBorderColor
  case CSSPropertyBorderImage
  case CSSPropertyBorderInline
  case CSSPropertyBorderInlineColor
  case CSSPropertyBorderInlineEnd
  case CSSPropertyBorderInlineStart
  case CSSPropertyBorderInlineStyle
  case CSSPropertyBorderInlineWidth
  case CSSPropertyBorderLeft
  case CSSPropertyBorderRadius
  case CSSPropertyBorderRight
  case CSSPropertyBorderSpacing
  case CSSPropertyBorderStyle
  case CSSPropertyBorderTop
  case CSSPropertyBorderWidth
  case CSSPropertyColumnRule
  case CSSPropertyColumns
  case CSSPropertyContainIntrinsicSize
  case CSSPropertyContainer
  case CSSPropertyFlex
  case CSSPropertyFlexFlow
  case CSSPropertyFont
  case CSSPropertyFontSynthesis
  case CSSPropertyFontVariant
  case CSSPropertyGap
  case CSSPropertyGrid
  case CSSPropertyGridArea
  case CSSPropertyGridColumn
  case CSSPropertyGridRow
  case CSSPropertyGridTemplate
  case CSSPropertyInset
  case CSSPropertyInsetBlock
  case CSSPropertyInsetInline
  case CSSPropertyLineClamp
  case CSSPropertyListStyle
  case CSSPropertyMargin
  case CSSPropertyMarginBlock
  case CSSPropertyMarginInline
  case CSSPropertyMarker
  case CSSPropertyMask
  case CSSPropertyMaskBorder
  case CSSPropertyMaskPosition
  case CSSPropertyOffset
  case CSSPropertyOutline
  case CSSPropertyOverflow
  case CSSPropertyOverscrollBehavior
  case CSSPropertyPadding
  case CSSPropertyPaddingBlock
  case CSSPropertyPaddingInline
  case CSSPropertyPageBreakAfter
  case CSSPropertyPageBreakBefore
  case CSSPropertyPageBreakInside
  case CSSPropertyPerspectiveOrigin
  case CSSPropertyPlaceContent
  case CSSPropertyPlaceItems
  case CSSPropertyPlaceSelf
  case CSSPropertyScrollMargin
  case CSSPropertyScrollMarginBlock
  case CSSPropertyScrollMarginInline
  case CSSPropertyScrollPadding
  case CSSPropertyScrollPaddingBlock
  case CSSPropertyScrollPaddingInline
  case CSSPropertyScrollTimeline
  case CSSPropertyTextBox
  case CSSPropertyTextDecoration
  case CSSPropertyTextDecorationSkip
  case CSSPropertyTextEmphasis
  case CSSPropertyTextWrap
  case CSSPropertyTransformOrigin
  case CSSPropertyTransition
  case CSSPropertyViewTimeline
  case CSSPropertyWhiteSpace
  case CSSPropertyWebkitBackgroundSize
  case CSSPropertyWebkitBorderImage
  case CSSPropertyWebkitBorderRadius
  case CSSPropertyWebkitColumnBreakAfter
  case CSSPropertyWebkitColumnBreakBefore
  case CSSPropertyWebkitColumnBreakInside
  case CSSPropertyWebkitMask
  case CSSPropertyWebkitMaskBoxImage
  case CSSPropertyWebkitMaskPosition
  case CSSPropertyWebkitPerspective
  case CSSPropertyWebkitTextDecoration
  case CSSPropertyWebkitTextOrientation
  case CSSPropertyWebkitTextStroke
}

struct PseudoStyleCache {
  let styles: [RenderStyleWrapper]
}

func isSkippedContentRoot(style: RenderStyleWrapper, element: ElementWrapper?) -> Bool {
  if style.contentVisibility() == .Visible {
    return false
  }
  // FIXME (https://bugs.webkit.org/show_bug.cgi?id=265020): check more display types.
  // FIXME: try to avoid duplication with shouldApplySizeOrStyleContainment.
  let displayType = style.display()
  if (displayType != .TableCaption && style.isDisplayTableOrTablePart()) || displayType == .Contents
  {
    return false
  }
  if style.contentVisibility() == .Hidden {
    return true
  }
  assert(style.contentVisibility() == .Auto)
  return element != nil && !element!.isRelevantToUser()
}

// Heap C++ copies of the size's Lengths, for one call; destroyLengthSizeRaw deletes them.
func convertLengthSize(_ lengthSize: LengthSize) -> LengthSizeRaw {
  return LengthSizeRaw(
    width: wk_interop.Length_new_from_raw(lengthSize.width.raw()),
    height: wk_interop.Length_new_from_raw(lengthSize.height.raw()))
}

func destroyLengthSizeRaw(_ lengthSize: LengthSizeRaw) {
  if let width = lengthSize.width {
    wk_interop.Length_destroy(width)
  }
  if let height = lengthSize.height {
    wk_interop.Length_destroy(height)
  }
}

private func convertLayoutSizeRaw(_ layoutSize: LayoutSizeRaw) -> LayoutSizeWrapper {
  return LayoutSizeWrapper(
    width: LayoutUnit.fromRawValue(value: layoutSize.width),
    height: LayoutUnit.fromRawValue(value: layoutSize.height))
}

private func convertRoundedRectRadiiRaw(_ radii: RoundedRectRadiiRaw) -> RoundedRectRadii {
  return RoundedRectRadii(
    topLeft: convertLayoutSizeRaw(radii.topLeft),
    topRight: convertLayoutSizeRaw(radii.topRight),
    bottomLeft: convertLayoutSizeRaw(radii.bottomLeft),
    bottomRight: convertLayoutSizeRaw(radii.bottomRight))
}

private func emptyBorderDataRadii() -> BorderDataRadiiRaw {
  let emptyLayoutSizeRaw = LengthSizeRaw(width: nil, height: nil)
  return BorderDataRadiiRaw(
    topLeft: emptyLayoutSizeRaw, topRight: emptyLayoutSizeRaw, bottomLeft: emptyLayoutSizeRaw,
    bottomRight: emptyLayoutSizeRaw)
}

private func convertLayoutBoxExtentRaw(_ extent: LayoutBoxExtentRaw) -> LayoutBoxExtent {
  return LayoutBoxExtent(
    top: LayoutUnit.fromRawValue(value: extent.top),
    right: LayoutUnit.fromRawValue(value: extent.right),
    bottom: LayoutUnit.fromRawValue(value: extent.bottom),
    left: LayoutUnit.fromRawValue(value: extent.left))
}

private func convertLengthSizeRaw(_ lengthSize: LengthSizeRaw) -> LengthSize {
  return LengthSize(
    width: Length(p: lengthSize.width), height: Length(p: lengthSize.height))
}

// Builds the Swift shadow list over the C++ one. The Lengths and the color point into the
// C++ ShadowData, which the RenderStyle owns, like the other style accessors here. The list is
// built back to front so that long shadow lists do not recurse, as in the C++ destructor.
private func convertShadowData(_ first: UnsafeRawPointer?) -> ShadowData? {
  var raws: [ShadowDataRaw] = []
  var current = first
  while let node = current {
    let raw = wk_interop.ShadowData_raw(node)
    raws.append(raw)
    current = raw.next
  }

  var next: ShadowData? = nil
  for raw in raws.reversed() {
    next = ShadowData(
      location: LengthPoint(x: Length(p: raw.x!), y: Length(p: raw.y!)),
      spread: Length(p: raw.spread!), radius: Length(p: raw.radius!),
      color: StyleColorWrapper(raw.color!), style: ShadowStyle(rawValue: raw.style)!,
      isWebkitBoxShadow: raw.isWebkitBoxShadow, next: next)
  }
  return next
}

private func convertStyleSelfAlignmentData(_ raw: StyleSelfAlignmentDataRaw)
  -> StyleSelfAlignmentData
{
  return StyleSelfAlignmentData(
    position: ItemPosition(rawValue: raw.position)!,
    overflow: OverflowAlignment(rawValue: raw.overflow)!,
    positionType: raw.isLegacy ? .Legacy : .NonLegacy)
}

private func resolvedSelfAlignment(
  _ value: StyleSelfAlignmentData, _ normalValueBehavior: ItemPosition
) -> StyleSelfAlignmentData {
  if value.position == .Legacy || value.position == .Normal || value.position == .Auto {
    return StyleSelfAlignmentData(position: normalValueBehavior, overflow: .Default)
  }
  return value
}

private func resolvedContentAlignment(
  _ value: StyleContentAlignmentData, _ normalValueBehavior: StyleContentAlignmentData
) -> StyleContentAlignmentData {
  return (value.position == .Normal && value.distribution == .Default)
    ? normalValueBehavior : value
}

private func resolvedContentAlignmentPosition(
  _ value: StyleContentAlignmentData, _ normalValueBehavior: StyleContentAlignmentData
) -> ContentPosition {
  return (value.position == .Normal && value.distribution == .Default)
    ? normalValueBehavior.position : value.position
}

private func resolvedContentAlignmentDistribution(
  _ value: StyleContentAlignmentData, _ normalValueBehavior: StyleContentAlignmentData
) -> ContentDistribution {
  return (value.position == .Normal && value.distribution == .Default)
    ? normalValueBehavior.distribution : value.distribution
}

class RenderStyleWrapper: Equatable {
  var p: UnsafeRawPointer?
  var pOwner: Bool = false

  // The flags and data groups are copies of the C++ style's. Any write to a C++ style that Swift
  // may have converted, from Swift or through RenderElement::mutableStyle, moves the epoch on, and
  // every copy converted before is refreshed on its next read. Copies of the same style made by
  // separate crossings all see it.
  static var copiesEpoch: UInt64 = 0
  private var convertedFlagsEpoch: UInt64 = 0

  static func copiesMayChange() { copiesEpoch &+= 1 }

  func convertFlags() {
    inheritedFlags = InheritedFlags(RenderStyle_inheritedFlags(p!))
    nonInheritedFlags = NonInheritedFlags(RenderStyle_nonInheritedFlags(p!))
    convertedFlagsEpoch = RenderStyleWrapper.copiesEpoch
  }

  private func convertFlagsIfStale() {
    if p != nil && convertedFlagsEpoch != RenderStyleWrapper.copiesEpoch { convertFlags() }
  }

  private var currentInheritedFlags: InheritedFlags {
    convertFlagsIfStale()
    return inheritedFlags
  }

  private var currentNonInheritedFlags: NonInheritedFlags {
    convertFlagsIfStale()
    return nonInheritedFlags
  }

  // Each data group is copied on its first read after the epoch moves, so a style crossing into
  // Swift does not convert groups it never reads.
  private var convertedBoxEpoch = UInt64.max
  private var convertedSurroundEpoch = UInt64.max
  private var convertedMiscEpoch = UInt64.max
  private var convertedDeprecatedFlexibleBoxEpoch = UInt64.max
  private var convertedFlexibleBoxEpoch = UInt64.max
  private var convertedMultiColEpoch = UInt64.max
  private var convertedTransformEpoch = UInt64.max
  private var convertedRareNonInheritedEpoch = UInt64.max
  private var convertedRareInheritedEpoch = UInt64.max
  private var convertedInheritedEpoch = UInt64.max

  private func isStale(_ convertedEpoch: UInt64) -> Bool {
    return p != nil && convertedEpoch != RenderStyleWrapper.copiesEpoch
  }

  private var currentBoxData: StyleBoxData {
    if isStale(convertedBoxEpoch) {
      nonInheritedData.boxData = StyleBoxData(RenderStyle_boxData(p!))
      convertedBoxEpoch = RenderStyleWrapper.copiesEpoch
    }
    return nonInheritedData.boxData
  }

  private var currentSurroundData: StyleSurroundData {
    if isStale(convertedSurroundEpoch) {
      nonInheritedData.surroundData = StyleSurroundData(RenderStyle_surroundData(p!))
      convertedSurroundEpoch = RenderStyleWrapper.copiesEpoch
    }
    return nonInheritedData.surroundData
  }

  private var currentMiscData: StyleMiscNonInheritedData {
    if isStale(convertedMiscEpoch) {
      nonInheritedData.miscData = StyleMiscNonInheritedData(RenderStyle_miscNonInheritedData(p!))
      convertedMiscEpoch = RenderStyleWrapper.copiesEpoch
      // The new copy holds default sub-groups.
      convertedDeprecatedFlexibleBoxEpoch = UInt64.max
      convertedFlexibleBoxEpoch = UInt64.max
      convertedMultiColEpoch = UInt64.max
      convertedTransformEpoch = UInt64.max
    }
    return nonInheritedData.miscData
  }

  // misc data's sub-groups: converting misc data first keeps it from resetting them afterwards.
  private var currentDeprecatedFlexibleBoxData: StyleDeprecatedFlexibleBoxData {
    _ = currentMiscData
    if isStale(convertedDeprecatedFlexibleBoxEpoch) {
      nonInheritedData.miscData.deprecatedFlexibleBox =
        StyleDeprecatedFlexibleBoxData(RenderStyle_deprecatedFlexibleBoxData(p!))
      convertedDeprecatedFlexibleBoxEpoch = RenderStyleWrapper.copiesEpoch
    }
    return nonInheritedData.miscData.deprecatedFlexibleBox
  }

  private var currentFlexibleBoxData: StyleFlexibleBoxData {
    _ = currentMiscData
    if isStale(convertedFlexibleBoxEpoch) {
      nonInheritedData.miscData.flexibleBox = StyleFlexibleBoxData(RenderStyle_flexibleBoxData(p!))
      convertedFlexibleBoxEpoch = RenderStyleWrapper.copiesEpoch
    }
    return nonInheritedData.miscData.flexibleBox
  }

  private var currentMultiColData: StyleMultiColData {
    _ = currentMiscData
    if isStale(convertedMultiColEpoch) {
      nonInheritedData.miscData.multiCol = StyleMultiColData(RenderStyle_multiColData(p!))
      convertedMultiColEpoch = RenderStyleWrapper.copiesEpoch
    }
    return nonInheritedData.miscData.multiCol
  }

  private var currentTransformData: StyleTransformData {
    _ = currentMiscData
    if isStale(convertedTransformEpoch) {
      nonInheritedData.miscData.transform = StyleTransformData(RenderStyle_transformData(p!))
      convertedTransformEpoch = RenderStyleWrapper.copiesEpoch
    }
    return nonInheritedData.miscData.transform
  }

  private var currentRareNonInheritedData: StyleRareNonInheritedData {
    if isStale(convertedRareNonInheritedEpoch) {
      nonInheritedData.rareData = StyleRareNonInheritedData(RenderStyle_rareNonInheritedData(p!))
      convertedRareNonInheritedEpoch = RenderStyleWrapper.copiesEpoch
    }
    return nonInheritedData.rareData
  }

  private var currentRareInheritedData: StyleRareInheritedData {
    if isStale(convertedRareInheritedEpoch) {
      rareInheritedData.update(from: RenderStyle_rareInheritedData(p!))
      convertedRareInheritedEpoch = RenderStyleWrapper.copiesEpoch
    }
    return rareInheritedData
  }

  private var currentInheritedData: StyleInheritedData {
    if isStale(convertedInheritedEpoch) {
      inheritedData.update(from: RenderStyle_inheritedData(p!))
      convertedInheritedEpoch = RenderStyleWrapper.copiesEpoch
    }
    return inheritedData
  }

  private enum CloneTag { case Clone }

  init(
    tabSize: TabSizeWrapper = TabSizeWrapper(numOrLength: 0, isSpaces: .LengthValueType),
    fontCascade: FontCascadeWrapper = FontCascadeWrapper()
  ) {
    rareInheritedData.tabSize = tabSize
    inheritedData.fontCascade = fontCascade
  }

  private init(_ other: RenderStyleWrapper, _: CloneTag) {
    nonInheritedData = other.nonInheritedData.copy()
    nonInheritedFlags = other.nonInheritedFlags
    rareInheritedData = other.rareInheritedData.copy()
    inheritedData = other.inheritedData.copy()
    inheritedFlags = other.inheritedFlags
    m_svgStyle = other.m_svgStyle.copy()
  }

  deinit { if pOwner { wk_interop.RenderStyle_destroy(p!) } }

  func release() -> UnsafeRawPointer {
    pOwner = false
    return p!
  }

  func replace(_ newStyle: RenderStyleWrapper) -> RenderStyleWrapper {
    // The C++ style takes the contents of newStyle in place, and the result has its old ones.
    let replaced: UnsafeRawPointer = wk_interop.RenderStyle_replace(p!, newStyle.p!)
    RenderStyleWrapper.copiesMayChange()
    let style = convert_render_style(p: replaced)
    style.pOwner = true
    return style
  }

  static func create() -> RenderStyleWrapper {
    let style = convert_render_style(p: wk_interop.RenderStyle_create())
    style.pOwner = true
    return style
  }

  static func clone(style: RenderStyleWrapper) -> RenderStyleWrapper {
    if style.p != nil {
      let cloned = convert_render_style(p: wk_interop.RenderStyle_clone(style.p!))
      cloned.pOwner = true
      return cloned
    }
    return RenderStyleWrapper(style, .Clone)
  }

  static func cloneIncludingPseudoElements(style: RenderStyleWrapper) -> RenderStyleWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  static func createAnonymousStyleWithDisplay(parentStyle: RenderStyleWrapper, display: DisplayType)
    -> RenderStyleWrapper
  {
    let style = convert_render_style(
      p: wk_interop.RenderStyle_createAnonymousStyleWithDisplay(parentStyle.p!, display.rawValue))
    style.pOwner = true
    return style
  }

  static func createStyleInheritingFromPseudoStyle(pseudoStyle: RenderStyleWrapper)
    -> RenderStyleWrapper
  {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  static func == (this: RenderStyleWrapper, other: RenderStyleWrapper) -> Bool {
    return wk_interop.RenderStyle_equal(this.p!, other.p!)
  }

  func inheritFrom(inheritParent: RenderStyleWrapper) {
    wk_interop.RenderStyle_inheritFrom(p!, inheritParent.p!)
    RenderStyleWrapper.copiesMayChange()
  }

  func copyContentFrom(other: RenderStyleWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func copyPseudoElementsFrom(other: RenderStyleWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func resolvedJustifyContentPosition(normalValueBehavior: StyleContentAlignmentData)
    -> ContentPosition
  {
    return resolvedContentAlignmentPosition(justifyContent(), normalValueBehavior)
  }

  func resolvedJustifyContentDistribution(normalValueBehavior: StyleContentAlignmentData)
    -> ContentDistribution
  {
    return resolvedContentAlignmentDistribution(justifyContent(), normalValueBehavior)
  }

  func resolvedAlignContentPosition(normalValueBehavior: StyleContentAlignmentData)
    -> ContentPosition
  {
    return resolvedContentAlignmentPosition(alignContent(), normalValueBehavior)
  }

  func resolvedAlignContentDistribution(normalValueBehavior: StyleContentAlignmentData)
    -> ContentDistribution
  {
    return resolvedContentAlignmentDistribution(alignContent(), normalValueBehavior)
  }

  func resolvedAlignItems(_ normalValueBehaviour: ItemPosition) -> StyleSelfAlignmentData {
    return resolvedSelfAlignment(alignItems(), normalValueBehaviour)
  }

  func resolvedAlignSelf(parentStyle: RenderStyleWrapper?, normalValueBehaviour: ItemPosition)
    -> StyleSelfAlignmentData
  {
    // The auto keyword computes to the parent's align-items computed value.
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    if parentStyle == nil || alignSelf().position != .Auto {
      return resolvedSelfAlignment(alignSelf(), normalValueBehaviour)
    }
    return parentStyle!.resolvedAlignItems(normalValueBehaviour)
  }

  func resolvedJustifyItems(_ normalValueBehaviour: ItemPosition) -> StyleSelfAlignmentData {
    return resolvedSelfAlignment(justifyItems(), normalValueBehaviour)
  }

  func resolvedAlignContent(normalValueBehavior: StyleContentAlignmentData)
    -> StyleContentAlignmentData
  {
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    return resolvedContentAlignment(alignContent(), normalValueBehavior)
  }

  func resolvedJustifySelf(parentStyle: RenderStyleWrapper?, normalValueBehaviour: ItemPosition)
    -> StyleSelfAlignmentData
  {
    // The auto keyword computes to the parent's justify-items computed value.
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    if parentStyle == nil || justifySelf().position != .Auto {
      return resolvedSelfAlignment(justifySelf(), normalValueBehaviour)
    }
    return parentStyle!.resolvedJustifyItems(normalValueBehaviour)
  }

  func resolvedJustifyContent(normalValueBehavior: StyleContentAlignmentData)
    -> StyleContentAlignmentData
  {
    // We will return the behaviour of 'normal' value if needed, which is specific of each layout model.
    return resolvedContentAlignment(justifyContent(), normalValueBehavior)
  }

  func pseudoElementType() -> PseudoId {
    return currentNonInheritedFlags.pseudoElementType
  }

  func setPseudoElementType(pseudoElementType: PseudoId) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func pseudoElementNameArgument() -> AtomStringWrapper {
    return AtomStringWrapper(p: wk_interop.RenderStyle_pseudoElementNameArgument(p!))
  }

  func getCachedPseudoStyle(pseudoElementIdentifier: Style.PseudoElementIdentifier)
    -> RenderStyleWrapper?
  {
    let raw = wk_interop.RenderStyle_getCachedPseudoStyle(
      p, pseudoElementIdentifier.pseudoId.rawValue, pseudoElementIdentifier.nameArgument.p)
    if raw == nil {
      return nil
    }
    let cachedStyle = convert_render_style(p: raw!)
    return cachedStyle
  }

  @discardableResult
  func addCachedPseudoStyle(pseudo: RenderStyleWrapper?) -> RenderStyleWrapper? {
    guard let pseudo else {
      return nil
    }
    // The C++ style takes over ownership, like the std::unique_ptr it is passed in upstream.
    assert(pseudo.p != nil && pseudo.pOwner)
    pseudo.pOwner = false
    let cached = wk_interop.RenderStyle_addCachedPseudoStyle(
      p!, UnsafeMutableRawPointer(mutating: pseudo.p!))
    RenderStyleWrapper.copiesMayChange()
    guard let cached else { return nil }
    return convert_render_style(p: cached)
  }

  func cachedPseudoStyles() -> PseudoStyleCache? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func isFloating() -> Bool {
    return wk_interop.RenderStyle_isFloating(p!)
  }

  func position() -> PositionType {
    return currentNonInheritedFlags.position
  }

  func hasOutOfFlowPosition() -> Bool { return position() == .Absolute || position() == .Fixed }

  func hasInFlowPosition() -> Bool { return position() == .Relative || position() == .Sticky }

  func width() -> Length { return currentBoxData.width }

  func height() -> Length { return currentBoxData.height }

  func minWidth() -> Length { return currentBoxData.minWidth }

  func maxWidth() -> Length { return currentBoxData.maxWidth }

  func minHeight() -> Length { return currentBoxData.minHeight }

  func maxHeight() -> Length { return currentBoxData.maxHeight }

  func logicalWidth() -> Length { return isHorizontalWritingMode() ? width() : height() }

  func logicalHeight() -> Length { return isHorizontalWritingMode() ? height() : width() }

  func logicalMinWidth() -> Length { return isHorizontalWritingMode() ? minWidth() : minHeight() }

  func logicalMaxWidth() -> Length { return isHorizontalWritingMode() ? maxWidth() : maxHeight() }

  func logicalMinHeight() -> Length { return isHorizontalWritingMode() ? minHeight() : minWidth() }

  func logicalMaxHeight() -> Length { return isHorizontalWritingMode() ? maxHeight() : maxWidth() }

  func border() -> BorderData {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func borderLeft() -> BorderValue {
    return BorderValue(raw: wk_interop.RenderStyle_borderLeft(p!))
  }

  func borderRight() -> BorderValue {
    return BorderValue(raw: wk_interop.RenderStyle_borderRight(p!))
  }

  func borderTop() -> BorderValue {
    return BorderValue(raw: wk_interop.RenderStyle_borderTop(p!))
  }

  func borderBottom() -> BorderValue {
    return BorderValue(raw: wk_interop.RenderStyle_borderBottom(p!))
  }

  func borderBefore() -> BorderValue { return borderBefore(styleForFlow: self) }

  func borderAfter() -> BorderValue { return borderAfter(styleForFlow: self) }

  func borderStart() -> BorderValue { return borderStart(styleForFlow: self) }

  func borderEnd() -> BorderValue { return borderEnd(styleForFlow: self) }

  func borderBefore(styleForFlow: RenderStyleWrapper) -> BorderValue {
    switch styleForFlow.blockFlowDirection() {
    case .TopToBottom:
      return borderTop()
    case .BottomToTop:
      return borderBottom()
    case .LeftToRight:
      return borderLeft()
    case .RightToLeft:
      return borderRight()
    }
  }

  func borderAfter(styleForFlow: RenderStyleWrapper) -> BorderValue {
    switch styleForFlow.blockFlowDirection() {
    case .TopToBottom:
      return borderBottom()
    case .BottomToTop:
      return borderTop()
    case .LeftToRight:
      return borderRight()
    case .RightToLeft:
      return borderLeft()
    }
  }

  func borderStart(styleForFlow: RenderStyleWrapper) -> BorderValue {
    if styleForFlow.isHorizontalWritingMode() {
      return styleForFlow.isLeftToRightDirection() ? borderLeft() : borderRight()
    }
    return styleForFlow.isLeftToRightDirection() ? borderTop() : borderBottom()
  }

  func borderEnd(styleForFlow: RenderStyleWrapper) -> BorderValue {
    if styleForFlow.isHorizontalWritingMode() {
      return styleForFlow.isLeftToRightDirection() ? borderRight() : borderLeft()
    }
    return styleForFlow.isLeftToRightDirection() ? borderBottom() : borderTop()
  }

  func fontCascade() -> FontCascadeWrapper {
    // The inherited data is copy-on-write in C++, so a font cascade cached when the style was
    // wrapped dangles once the C++ style replaces it (setFontDescription, inheritFrom, or a move
    // into the same style object). Read it through instead.
    if let p { return FontCascadeWrapper(p: wk_interop.RenderStyle_fontCascade(p)) }
    return inheritedData.fontCascade
  }

  func metricsOfPrimaryFont() -> FontMetricsWrapper {
    return FontMetricsWrapper(p: wk_interop.RenderStyle_metricsOfPrimaryFont(p!))
  }

  func fontDescription() -> FontCascadeDescriptionWrapper {
    return FontCascadeDescriptionWrapper(p: wk_interop.RenderStyle_fontDescription(p!))
  }

  func computedFontSize() -> Float32 {
    return wk_interop.RenderStyle_computedFontSize(p!)
  }

  func hasBorder() -> Bool { return wk_interop.RenderStyle_hasBorder(p!) }

  func hasBorderImage() -> Bool {
    return wk_interop.RenderStyle_hasBorderImage(p!)
  }

  func hasVisibleBorderDecoration() -> Bool {
    return hasVisibleBorder() || hasBorderImage()
  }

  func hasVisibleBorder() -> Bool {
    return wk_interop.RenderStyle_hasVisibleBorder(p!)
  }

  func hasPadding() -> Bool { return wk_interop.RenderStyle_hasPadding(p!) }

  func hasBackgroundImage() -> Bool { return wk_interop.RenderStyle_hasBackgroundImage(p!) }

  func hasAnyFixedBackground() -> Bool { return wk_interop.RenderStyle_hasAnyFixedBackground(p!) }

  func hasEntirelyFixedBackground() -> Bool {
    return wk_interop.RenderStyle_hasEntirelyFixedBackground(p!)
  }

  func hasUsedAppearance() -> Bool {
    return wk_interop.RenderStyle_hasUsedAppearance(p!)
  }

  func hasBackground() -> Bool { return wk_interop.RenderStyle_hasBackground(p!) }

  func imageOutsets(image: NinePieceImage) -> LayoutBoxExtent {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func hasBorderImageOutsets() -> Bool { return wk_interop.RenderStyle_hasBorderImageOutsets(p!) }

  func borderImageOutsets() -> LayoutBoxExtent {
    return convertLayoutBoxExtentRaw(wk_interop.RenderStyle_borderImageOutsets(p!))
  }

  func maskBorderOutsets() -> LayoutBoxExtent {
    return convertLayoutBoxExtentRaw(wk_interop.RenderStyle_maskBorderOutsets(p!))
  }

  func filterOutsets() -> IntOutsets {
    let raw = wk_interop.RenderStyle_filterOutsets(p!)
    return IntOutsets(top: raw.top, right: raw.right, bottom: raw.bottom, left: raw.left)
  }

  func rtlOrdering() -> Order {
    return currentInheritedFlags.rtlOrdering
  }

  func hasPseudoStyle(pseudo: PseudoId) -> Bool {
    return wk_interop.RenderStyle_hasPseudoStyle(p!, pseudo.rawValue)
  }

  func hasDisplayAffectedByAnimations() -> Bool {
    return currentMiscData.hasDisplayAffectedByAnimations
  }

  func display() -> DisplayType {
    return currentNonInheritedFlags.effectiveDisplay
  }

  func left() -> Length { return currentSurroundData.offset.left() }

  func right() -> Length { return currentSurroundData.offset.right() }

  func top() -> Length { return currentSurroundData.offset.top() }

  func bottom() -> Length { return currentSurroundData.offset.bottom() }

  func logicalLeft() -> Length { return currentSurroundData.offset.start(writingMode()) }

  func logicalRight() -> Length { return currentSurroundData.offset.end(writingMode()) }

  func logicalTop() -> Length { return currentSurroundData.offset.before(writingMode()) }

  func logicalBottom() -> Length { return currentSurroundData.offset.after(writingMode()) }

  // Whether or not a positioned element requires normal flow x/y to be computed to determine its position.
  func hasStaticInlinePosition(horizontal: Bool) -> Bool {
    return wk_interop.RenderStyle_hasStaticInlinePosition(p!, horizontal)
  }

  func hasStaticBlockPosition(horizontal: Bool) -> Bool {
    return wk_interop.RenderStyle_hasStaticBlockPosition(p!, horizontal)
  }

  func hasViewportConstrainedPosition() -> Bool {
    return wk_interop.RenderStyle_hasViewportConstrainedPosition(p!)
  }

  func floating() -> Float {
    return currentNonInheritedFlags.floating
  }

  static func usedFloat(renderer: RenderObjectWrapper) -> UsedFloat {
    let computedValue = renderer.style().floating()
    switch computedValue {
    case .None:
      return .None
    case .Left:
      return .Left
    case .Right:
      return .Right
    case .InlineStart, .InlineEnd:
      let containingBlockDirection = renderer.containingBlock()!.style().direction()
      if containingBlockDirection == .RTL {
        return computedValue == .InlineStart ? .Right : .Left
      }
      return computedValue == .InlineStart ? .Left : .Right
    }
  }

  func borderImage() -> NinePieceImage {
    return NinePieceImage(wk_interop.RenderStyle_borderImage(p!)!)
  }

  func borderStartWidth() -> Float32 { return wk_interop.RenderStyle_borderStartWidth(p!) }

  func borderEndWidth() -> Float32 { return wk_interop.RenderStyle_borderEndWidth(p!) }

  func borderTopLeftRadius() -> LengthSize {
    return convertLengthSizeRaw(wk_interop.RenderStyle_borderTopLeftRadius(p!))
  }

  func borderTopRightRadius() -> LengthSize {
    return convertLengthSizeRaw(wk_interop.RenderStyle_borderTopRightRadius(p!))
  }

  func borderBottomLeftRadius() -> LengthSize {
    return convertLengthSizeRaw(wk_interop.RenderStyle_borderBottomLeftRadius(p!))
  }

  func borderBottomRightRadius() -> LengthSize {
    return convertLengthSizeRaw(wk_interop.RenderStyle_borderBottomRightRadius(p!))
  }

  func borderRadii() -> BorderDataRadii {
    let raw = wk_interop.RenderStyle_borderRadii(p!)
    return BorderDataRadii(
      topLeft: convertLengthSizeRaw(raw.topLeft), topRight: convertLengthSizeRaw(raw.topRight),
      bottomLeft: convertLengthSizeRaw(raw.bottomLeft),
      bottomRight: convertLengthSizeRaw(raw.bottomRight))
  }

  func hasBorderRadius() -> Bool { return wk_interop.RenderStyle_hasBorderRadius(p!) }

  func hasOutline() -> Bool { return wk_interop.RenderStyle_hasOutline(p!) }

  func outlineStyle() -> BorderStyle {
    return BorderStyle(rawValue: wk_interop.RenderStyle_outlineStyle(p!))!
  }

  func overflowX() -> Overflow {
    return currentNonInheritedFlags.overflowX
  }

  func overflowY() -> Overflow {
    return currentNonInheritedFlags.overflowY
  }

  func isOverflowVisible() -> Bool { return wk_interop.RenderStyle_isOverflowVisible(p!) }

  func overscrollBehaviorX() -> OverscrollBehavior {
    return currentRareNonInheritedData.overscrollBehaviorX
  }

  func overscrollBehaviorY() -> OverscrollBehavior {
    return currentRareNonInheritedData.overscrollBehaviorY
  }

  func visibility() -> Visibility {
    return currentInheritedFlags.visibility
  }

  func usedVisibility() -> Visibility {
    return Visibility(rawValue: wk_interop.RenderStyle_usedVisibility(p!))!
  }

  func verticalAlign() -> VerticalAlign { return currentBoxData.verticalAlign }

  func verticalAlignLength() -> Length { return currentBoxData.verticalAlignLength }

  func lineHeight() -> Length { return currentInheritedData.lineHeight }

  func computedLineHeight() -> Float32 {
    return wk_interop.RenderStyle_computedLineHeight(p!)
  }

  func whiteSpace() -> WhiteSpace {
    let whiteSpaceCollapse = currentInheritedFlags.whiteSpaceCollapse
    let textWrapMode = currentInheritedFlags.textWrapMode
    if whiteSpaceCollapse == .BreakSpaces && textWrapMode == .Wrap {
      return .BreakSpaces
    }
    if whiteSpaceCollapse == .Collapse && textWrapMode == .Wrap {
      return .Normal
    }
    if whiteSpaceCollapse == .Collapse && textWrapMode == .NoWrap {
      return .NoWrap
    }
    if whiteSpaceCollapse == .Preserve && textWrapMode == .NoWrap {
      return .Pre
    }
    if whiteSpaceCollapse == .PreserveBreaks && textWrapMode == .Wrap {
      return .PreLine
    }
    if whiteSpaceCollapse == .Preserve && textWrapMode == .Wrap {
      return .PreWrap
    }

    // Reachable for combinations that can't be represented with the
    // white-space syntax. Do nothing for now since this is a temporary
    // function.
    return .Normal
  }

  func autoWrap() -> Bool {
    return wk_interop.RenderStyle_autoWrap(p!)
  }

  func preserveNewline() -> Bool { return wk_interop.RenderStyle_preserveNewline(p!) }

  func textShadow() -> ShadowData? {
    return convertShadowData(wk_interop.RenderStyle_textShadow(p!))
  }

  func textShadowExtent() -> LayoutBoxExtent {
    let top = LayoutUnit.fromRawValue(value: wk_interop.RenderStyle_textShadowExtent_top(p!))
    let right = LayoutUnit.fromRawValue(value: wk_interop.RenderStyle_textShadowExtent_right(p!))
    let bottom = LayoutUnit.fromRawValue(value: wk_interop.RenderStyle_textShadowExtent_bottom(p!))
    let left = LayoutUnit.fromRawValue(value: wk_interop.RenderStyle_textShadowExtent_left(p!))
    return LayoutBoxExtent(top: top, right: right, bottom: bottom, left: left)
  }

  func textStrokeWidth() -> Float32 {
    return currentRareInheritedData.textStrokeWidth
  }

  func opacity() -> Float32 {
    return currentMiscData.opacity
  }

  func hasOpacity() -> Bool { return wk_interop.RenderStyle_hasOpacity(p!) }

  func usedAppearance() -> StyleAppearance {
    return currentMiscData.usedAppearance
  }

  func collapseWhiteSpace(mode: WhiteSpace) -> Bool {
    // Pre and prewrap do not collapse whitespace.
    return mode != .Pre && mode != .PreWrap && mode != .BreakSpaces
  }

  func collapseWhiteSpace() -> Bool {
    return collapseWhiteSpace(mode: whiteSpace())
  }

  func isCollapsibleWhiteSpace(_ character: UChar) -> Bool {
    switch character {
    case UChar(Character(" ").asciiValue!), UChar(Character("\t").asciiValue!):
      return collapseWhiteSpace()
    case UChar(Character("\n").asciiValue!):
      return !preserveNewline()
    default:
      return false
    }
  }

  func marginStart() -> Length {
    return currentSurroundData.margin.start(writingMode(), direction())
  }

  func marginBefore() -> Length { return currentSurroundData.margin.before(writingMode()) }

  func marginAfter() -> Length { return currentSurroundData.margin.after(writingMode()) }

  func marginEnd() -> Length { return currentSurroundData.margin.end(writingMode(), direction()) }

  func marginStartUsing(otherStyle: RenderStyleWrapper) -> Length {
    return Length(p: wk_interop.RenderStyle_marginStartUsing(p!, otherStyle.p!))
  }

  func marginEndUsing(otherStyle: RenderStyleWrapper) -> Length {
    return Length(p: wk_interop.RenderStyle_marginEndUsing(p!, otherStyle.p!))
  }

  func marginBeforeUsing(otherStyle: RenderStyleWrapper) -> Length {
    return Length(p: wk_interop.RenderStyle_marginBeforeUsing(p!, otherStyle.p!))
  }

  func marginAfterUsing(otherStyle: RenderStyleWrapper) -> Length {
    return Length(p: wk_interop.RenderStyle_marginAfterUsing(p!, otherStyle.p!))
  }

  func direction() -> TextDirection {
    return currentInheritedFlags.direction
  }

  func isLeftToRightDirection() -> Bool {
    return direction() == .LTR
  }

  func aspectRatioType() -> AspectRatioType {
    return currentMiscData.aspectRatioType
  }

  func aspectRatioWidth() -> Float64 {
    return currentMiscData.aspectRatioWidth
  }

  func aspectRatioHeight() -> Float64 {
    return currentMiscData.aspectRatioHeight
  }

  func aspectRatioLogicalWidth() -> Float64 {
    return wk_interop.RenderStyle_aspectRatioLogicalWidth(p!)
  }

  func aspectRatioLogicalHeight() -> Float64 {
    return wk_interop.RenderStyle_aspectRatioLogicalHeight(p!)
  }

  func logicalAspectRatio() -> Float64 {
    return wk_interop.RenderStyle_logicalAspectRatio(p!)
  }

  func boxSizingForAspectRatio() -> BoxSizing {
    return wk_interop.RenderStyle_boxSizingForAspectRatio(p!) ? .BorderBox : .ContentBox
  }

  func hasAspectRatio() -> Bool { return wk_interop.RenderStyle_hasAspectRatio(p!) }

  func boxAlign() -> BoxAlignment {
    return BoxAlignment(rawValue: wk_interop.RenderStyle_boxAlign(p!))!
  }

  func boxFlex() -> Float32 { return wk_interop.RenderStyle_boxFlex(p!) }

  func boxFlexGroup() -> UInt32 { return wk_interop.RenderStyle_boxFlexGroup(p!) }

  func boxLines() -> BoxLines { return wk_interop.RenderStyle_boxLines(p!) ? .Multiple : .Single }

  func boxOrient() -> BoxOrient {
    return wk_interop.RenderStyle_boxOrient(p!) ? .Vertical : .Horizontal
  }

  func boxPack() -> BoxPack { return BoxPack(rawValue: wk_interop.RenderStyle_boxPack(p!))! }

  func gridColumnTrackSizes() -> ArraySlice<GridTrackSize> {
    return convertGridTrackSizes(wk_interop.RenderStyle_gridColumnTrackSizes(p!)!)[...]
  }

  func gridRowTrackSizes() -> ArraySlice<GridTrackSize> {
    return convertGridTrackSizes(wk_interop.RenderStyle_gridRowTrackSizes(p!)!)[...]
  }

  func gridTrackSizes(_ direction: GridTrackSizingDirection) -> ArraySlice<GridTrackSize> {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func gridAutoRepeatColumns() -> ArraySlice<GridTrackSize> {
    return convertGridTrackSizes(wk_interop.RenderStyle_gridAutoRepeatColumns(p!)!)[...]
  }

  func gridAutoRepeatRows() -> ArraySlice<GridTrackSize> {
    return convertGridTrackSizes(wk_interop.RenderStyle_gridAutoRepeatRows(p!)!)[...]
  }

  func gridAutoRepeatColumnsInsertionPoint() -> UInt32 {
    return wk_interop.RenderStyle_gridAutoRepeatColumnsInsertionPoint(p!)
  }

  func gridAutoRepeatRowsInsertionPoint() -> UInt32 {
    return wk_interop.RenderStyle_gridAutoRepeatRowsInsertionPoint(p!)
  }

  func gridAutoRepeatColumnsType() -> AutoRepeatType {
    return AutoRepeatType(rawValue: wk_interop.RenderStyle_gridAutoRepeatColumnsType(p!))!
  }

  func gridAutoRepeatRowsType() -> AutoRepeatType {
    return AutoRepeatType(rawValue: wk_interop.RenderStyle_gridAutoRepeatRowsType(p!))!
  }

  func namedGridAreaRowCount() -> UInt64 { return wk_interop.RenderStyle_namedGridAreaRowCount(p!) }

  func namedGridAreaColumnCount() -> UInt64 {
    return wk_interop.RenderStyle_namedGridAreaColumnCount(p!)
  }

  func gridAutoFlow() -> GridAutoFlow {
    return GridAutoFlow(rawValue: wk_interop.RenderStyle_gridAutoFlow(p!))
  }

  func isGridAutoFlowDirectionColumn() -> Bool {
    return wk_interop.RenderStyle_isGridAutoFlowDirectionColumn(p!)
  }

  func isGridAutoFlowAlgorithmDense() -> Bool {
    return wk_interop.RenderStyle_isGridAutoFlowAlgorithmDense(p!)
  }

  func gridAutoColumns() -> [GridTrackSize] {
    return convertGridTrackSizes(wk_interop.RenderStyle_gridAutoColumns(p!)!)
  }

  func gridAutoRows() -> [GridTrackSize] {
    return convertGridTrackSizes(wk_interop.RenderStyle_gridAutoRows(p!)!)
  }

  func columnCount() -> UInt16 { return wk_interop.RenderStyle_columnCount(p!) }

  func columnRuleStyle() -> BorderStyle {
    return BorderStyle(rawValue: wk_interop.RenderStyle_columnRuleStyle(p!))!
  }

  func columnRuleWidth() -> UInt16 { return wk_interop.RenderStyle_columnRuleWidth(p!) }

  func columnRuleIsTransparent() -> Bool {
    return wk_interop.RenderStyle_columnRuleIsTransparent(p!)
  }

  func columnSpan() -> ColumnSpan {
    return wk_interop.RenderStyle_columnSpan(p!) ? .All : .None
  }

  func textEmphasisMark() -> TextEmphasisMark {
    return TextEmphasisMark(rawValue: wk_interop.RenderStyle_textEmphasisMark(p!))!
  }

  func textEmphasisPosition() -> TextEmphasisPosition {
    return currentRareInheritedData.textEmphasisPosition
  }

  func hasTextCombine() -> Bool {
    return wk_interop.RenderStyle_hasTextCombine(p!)
  }

  func setFloating(v: Float) {
    wk_interop.RenderStyle_setFloating(p!, v.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func getRoundedInnerBorderFor(
    borderRect: LayoutRectWrapper, topWidth: LayoutUnit, bottomWidth: LayoutUnit,
    leftWidth: LayoutUnit, rightWidth: LayoutUnit,
    includeLogicalLeftEdge: Bool = true,
    includeLogicalRightEdge: Bool = true
  ) -> RoundedRect {
    let roundedRectRaw = wk_interop.RenderStyle_getRoundedInnerBorderFor_instance(
      p!, convertLayoutRect(borderRect), topWidth.rawValue(), bottomWidth.rawValue(),
      leftWidth.rawValue(), rightWidth.rawValue(), includeLogicalLeftEdge, includeLogicalRightEdge)
    return RoundedRect(
      rect: convertLayoutRect(roundedRectRaw.rect),
      radii: convertRoundedRectRadiiRaw(roundedRectRaw.radii))
  }

  static func getRoundedInnerBorderFor(
    borderRect: LayoutRectWrapper, topWidth: LayoutUnit, bottomWidth: LayoutUnit,
    leftWidth: LayoutUnit, rightWidth: LayoutUnit, radii: BorderDataRadii?,
    isHorizontalWritingMode: Bool, includeLogicalLeftEdge: Bool, includeLogicalRightEdge: Bool
  ) -> RoundedRect {
    let radiiRaw =
      radii != nil
      ? OptionalBorderDataRadiiRaw(
        value: BorderDataRadiiRaw(
          topLeft: convertLengthSize(radii!.topLeft),
          topRight: convertLengthSize(radii!.topRight),
          bottomLeft: convertLengthSize(radii!.bottomLeft),
          bottomRight: convertLengthSize(radii!.bottomRight)), is_valid: true)
      : OptionalBorderDataRadiiRaw(value: emptyBorderDataRadii(), is_valid: false)
    let roundedRectRaw = wk_interop.RenderStyle_getRoundedInnerBorderFor(
      convertLayoutRect(borderRect), topWidth.rawValue(), bottomWidth.rawValue(),
      leftWidth.rawValue(), rightWidth.rawValue(), radiiRaw, isHorizontalWritingMode,
      includeLogicalLeftEdge, includeLogicalRightEdge)
    if radiiRaw.is_valid {
      destroyLengthSizeRaw(radiiRaw.value.topLeft)
      destroyLengthSizeRaw(radiiRaw.value.topRight)
      destroyLengthSizeRaw(radiiRaw.value.bottomLeft)
      destroyLengthSizeRaw(radiiRaw.value.bottomRight)
    }
    return RoundedRect(
      rect: convertLayoutRect(roundedRectRaw.rect),
      radii: convertRoundedRectRadiiRaw(roundedRectRaw.radii))
  }

  func tabSize() -> TabSizeWrapper {
    return rareInheritedData.tabSize
  }

  func textAlignLast() -> TextAlignLast {
    return currentRareInheritedData.textAlignLast
  }

  func clip() -> LengthBox { return currentRareNonInheritedData.clip }

  func hasClip() -> Bool {
    return currentRareNonInheritedData.hasClip
  }

  func unicodeBidi() -> UnicodeBidi {
    return currentNonInheritedFlags.unicodeBidi
  }

  func textDecorationsInEffect() -> TextDecorationLine {
    return currentInheritedFlags.textDecorationLines
  }

  func textDecorationLine() -> TextDecorationLine {
    return currentNonInheritedFlags.textDecorationLine
  }

  func textUnderlinePosition() -> TextUnderlinePosition {
    return currentRareInheritedData.textUnderlinePosition
  }

  func textDecorationStyle() -> TextDecorationStyle {
    return currentRareNonInheritedData.textDecorationStyle
  }

  func borderLeftWidth() -> Float32 {
    return wk_interop.RenderStyle_borderLeftWidth(p!)
  }

  func borderLeftStyle() -> BorderStyle {
    return BorderStyle(rawValue: wk_interop.RenderStyle_borderLeftStyle(p!))!
  }

  func borderLeftIsTransparent() -> Bool {
    return wk_interop.RenderStyle_borderLeftIsTransparent(p!)
  }

  func borderRightWidth() -> Float32 {
    return wk_interop.RenderStyle_borderRightWidth(p!)
  }

  func borderRightStyle() -> BorderStyle {
    return BorderStyle(rawValue: wk_interop.RenderStyle_borderRightStyle(p!))!
  }

  func borderRightIsTransparent() -> Bool {
    return wk_interop.RenderStyle_borderRightIsTransparent(p!)
  }

  func borderTopWidth() -> Float32 {
    return wk_interop.RenderStyle_borderTopWidth(p!)
  }

  func borderTopStyle() -> BorderStyle {
    return BorderStyle(rawValue: wk_interop.RenderStyle_borderTopStyle(p!))!
  }

  func borderTopIsTransparent() -> Bool { return wk_interop.RenderStyle_borderTopIsTransparent(p!) }

  func borderBottomWidth() -> Float32 {
    return wk_interop.RenderStyle_borderBottomWidth(p!)
  }

  func borderBottomStyle() -> BorderStyle {
    return BorderStyle(rawValue: wk_interop.RenderStyle_borderBottomStyle(p!))!
  }

  func borderBottomIsTransparent() -> Bool {
    return wk_interop.RenderStyle_borderBottomIsTransparent(p!)
  }

  func borderBeforeWidth() -> Float32 {
    switch blockFlowDirection() {
    case .TopToBottom:
      return borderTopWidth()
    case .BottomToTop:
      return borderBottomWidth()
    case .LeftToRight:
      return borderLeftWidth()
    case .RightToLeft:
      return borderRightWidth()
    }
  }

  func borderAfterWidth() -> Float32 {
    switch blockFlowDirection() {
    case .TopToBottom:
      return borderBottomWidth()
    case .BottomToTop:
      return borderTopWidth()
    case .LeftToRight:
      return borderRightWidth()
    case .RightToLeft:
      return borderLeftWidth()
    }
  }

  func borderIsEquivalentForPainting(_ otherStyle: RenderStyleWrapper) -> Bool {
    return wk_interop.RenderStyle_borderIsEquivalentForPainting(p!, otherStyle.p!)
  }

  func outlineSize() -> Float32 {
    return wk_interop.RenderStyle_outlineSize(p!)
  }

  func outlineWidth() -> Float32 { return wk_interop.RenderStyle_outlineWidth(p!) }

  func outlineStyleIsAuto() -> OutlineIsAuto {
    return wk_interop.RenderStyle_outlineStyleIsAuto(p!) ? .On : .Off
  }

  func hasOutlineInVisualOverflow() -> Bool {
    return wk_interop.RenderStyle_hasOutlineInVisualOverflow(p!)
  }

  func clipLeft() -> Length { return currentRareNonInheritedData.clip.left() }

  func clipRight() -> Length { return currentRareNonInheritedData.clip.right() }

  func clipTop() -> Length { return currentRareNonInheritedData.clip.top() }

  func clipBottom() -> Length { return currentRareNonInheritedData.clip.bottom() }

  func clear() -> Clear {
    return currentNonInheritedFlags.clear
  }

  static func usedClear(renderer: RenderObjectWrapper) -> UsedClear {
    let computedValue = renderer.style().clear()
    switch computedValue {
    case .None:
      return .None
    case .Left:
      return .Left
    case .Right:
      return .Right
    case .Both:
      return .Both
    case .InlineStart, .InlineEnd:
      let containingBlockDirection = renderer.containingBlock()!.style().direction()
      if containingBlockDirection == .RTL {
        return computedValue == .InlineStart ? .Right : .Left
      }
      return computedValue == .InlineStart ? .Left : .Right
    }
  }

  func fieldSizing() -> FieldSizing {
    return currentRareNonInheritedData.fieldSizing
  }

  func textIndent() -> Length { return currentRareInheritedData.indent }

  func textDecorationThickness() -> TextDecorationThickness {
    let raw = wk_interop.RenderStyle_textDecorationThickness(p!)
    switch raw.type {
    case TextDecorationThickness.Type_.Auto.rawValue:
      return TextDecorationThickness.createWithAuto()
    case TextDecorationThickness.Type_.FromFont.rawValue:
      return TextDecorationThickness.createFromFont()
    case TextDecorationThickness.Type_.Length.rawValue:
      return TextDecorationThickness.createWithLength(
        Length(adopting: raw.length!))
    default:
      fatalError("Not reached")
    }
  }

  func textIndentLine() -> TextIndentLine {
    return currentRareInheritedData.textIndentLine
  }

  func textBoxTrim() -> TextBoxTrim {
    return currentRareNonInheritedData.textBoxTrim
  }

  func textBoxEdge() -> TextEdge {
    let raw = wk_interop.RenderStyle_textBoxEdge(p!)
    return TextEdge(
      over: TextEdgeType(rawValue: raw.over)!, under: TextEdgeType(rawValue: raw.under)!)
  }

  func lineFitEdge() -> TextEdge {
    let packed = wk_interop.RenderStyle_lineFitEdge(p!)
    let over = TextEdgeType(rawValue: UInt8(packed / 256))!
    let under = TextEdgeType(rawValue: UInt8(packed % 256))!
    return TextEdge(over: over, under: under)
  }

  func marginTrim() -> MarginTrimType {
    return currentRareNonInheritedData.marginTrim
  }

  func textIndentType() -> TextIndentType {
    return currentRareInheritedData.textIndentType
  }

  func textAlign() -> TextAlignMode {
    return currentInheritedFlags.textAlign
  }

  func textTransform() -> TextTransform {
    return currentInheritedFlags.textTransform
  }

  func textDecorationSkipInk() -> TextDecorationSkipInk {
    return currentRareInheritedData.textDecorationSkipInk
  }

  func usedZoom() -> Float32 {
    return currentRareInheritedData.usedZoom
  }

  func whiteSpaceCollapse() -> WhiteSpaceCollapse {
    return currentInheritedFlags.whiteSpaceCollapse
  }

  func textWrapMode() -> TextWrapMode {
    return currentInheritedFlags.textWrapMode
  }

  func textWrapStyle() -> TextWrapStyle {
    return currentInheritedFlags.textWrapStyle
  }

  func backgroundClip() -> FillBox {
    return FillBox(rawValue: wk_interop.RenderStyle_backgroundClip(p!))!
  }

  func backgroundSizeType() -> FillSizeType {
    return FillSizeType(rawValue: wk_interop.RenderStyle_backgroundSizeType(p!))!
  }

  func backgroundSizeLength() -> LengthSize {
    let length = wk_interop.RenderStyle_backgroundSizeLength(p!)
    return LengthSize(
      width: Length(p: length.width), height: Length(p: length.height))
  }

  func backgroundLayers() -> FillLayerWrapper {
    return FillLayerWrapper(wk_interop.RenderStyle_backgroundLayers(p!))
  }

  func protectedBackgroundLayers() -> FillLayerWrapper {
    return backgroundLayers()  // TODO(asuhan): just remove this wrapper, not needed in Swift
  }

  func maskLayers() -> FillLayerWrapper {
    return FillLayerWrapper(wk_interop.RenderStyle_maskLayers(p!))
  }

  func protectedMaskLayers() -> FillLayerWrapper {
    return maskLayers()  // TODO(asuhan): just remove this wrapper, not needed in Swift
  }

  func maskBorder() -> NinePieceImage {
    return NinePieceImage(wk_interop.RenderStyle_maskBorder(p!)!)
  }

  func borderCollapse() -> BorderCollapse {
    return currentInheritedFlags.borderCollapse
  }

  func horizontalBorderSpacing() -> Float32 {
    return currentInheritedData.horizontalBorderSpacing
  }

  func verticalBorderSpacing() -> Float32 {
    return currentInheritedData.verticalBorderSpacing
  }

  func emptyCells() -> EmptyCell {
    return currentInheritedFlags.emptyCells
  }

  func captionSide() -> CaptionSide {
    return currentInheritedFlags.captionSide
  }

  func listStyleType() -> ListStyleType {
    let raw = wk_interop.RenderStyle_listStyleType(p!)
    let type: ListStyleType.`Type`? = .init(rawValue: raw.type)
    return ListStyleType(
      type: type!,
      identifier: AtomStringWrapper(p: raw.identifier, true))
  }

  func listStyleImage() -> StyleImage? {
    guard let image = wk_interop.RenderStyle_listStyleImage(p!) else { return nil }
    return StyleImage(image)
  }

  func listStylePosition() -> ListStylePosition {
    return currentInheritedFlags.listStylePosition
  }

  func isFixedTableLayout() -> Bool { return wk_interop.RenderStyle_isFixedTableLayout(p!) }

  func marginTop() -> Length { return currentSurroundData.margin.top() }

  func marginBottom() -> Length { return currentSurroundData.margin.bottom() }

  func marginLeft() -> Length { return currentSurroundData.margin.left() }

  func marginRight() -> Length { return currentSurroundData.margin.right() }

  func paddingTop() -> Length { return currentSurroundData.padding.top() }

  func paddingBottom() -> Length { return currentSurroundData.padding.bottom() }

  func paddingLeft() -> Length { return currentSurroundData.padding.left() }

  func paddingRight() -> Length { return currentSurroundData.padding.right() }

  func paddingBefore() -> Length { return currentSurroundData.padding.before(writingMode()) }

  func paddingAfter() -> Length { return currentSurroundData.padding.after(writingMode()) }

  func paddingStart() -> Length {
    return currentSurroundData.padding.start(writingMode(), direction())
  }

  func paddingEnd() -> Length { return currentSurroundData.padding.end(writingMode(), direction()) }

  func insideLink() -> InsideLink {
    return currentInheritedFlags.insideLink
  }

  func isLink() -> Bool {
    return currentNonInheritedFlags.isLink
  }

  func insideDefaultButton() -> Bool {
    return currentInheritedFlags.insideDefaultButton
  }

  func widows() -> UInt16 {
    return currentRareInheritedData.widows
  }

  func orphans() -> UInt16 {
    return currentRareInheritedData.orphans
  }

  func hasAutoWidows() -> Bool {
    return currentRareInheritedData.hasAutoWidows
  }

  func hasAutoOrphans() -> Bool {
    return currentRareInheritedData.hasAutoOrphans
  }

  func breakInside() -> BreakInside {
    return currentRareNonInheritedData.breakInside
  }

  func breakBefore() -> BreakBetween {
    return currentRareNonInheritedData.breakBefore
  }

  func breakAfter() -> BreakBetween {
    return currentRareNonInheritedData.breakAfter
  }

  func hangingPunctuation() -> HangingPunctuation {
    return currentRareInheritedData.hangingPunctuation
  }

  func outlineOffset() -> Float32 { return wk_interop.RenderStyle_outlineOffset(p!) }

  func usedContain() -> Containment {
    return Containment(rawValue: wk_interop.RenderStyle_usedContain(p!))
  }

  func containsLayout() -> Bool { return usedContain().contains(.Layout) }

  func containsSize() -> Bool { return usedContain().contains(.Size) }

  func containsInlineSize() -> Bool { return usedContain().contains(.InlineSize) }

  func containsSizeOrInlineSize() -> Bool {
    return usedContain().contains(.Size) || usedContain().contains(.InlineSize)
  }

  func containsStyle() -> Bool { return usedContain().contains(.Style) }

  func containsPaint() -> Bool {
    return wk_interop.RenderStyle_containsPaint(p!)
  }

  func containsLayoutOrPaint() -> Bool {
    return wk_interop.RenderStyle_containsLayoutOrPaint(p!)
  }

  func containerType() -> ContainerType {
    return currentRareNonInheritedData.containerType
  }

  func contentVisibility() -> ContentVisibility {
    return currentRareNonInheritedData.contentVisibility
  }

  // usedContentVisibility will return ContentVisibility::Hidden in a content-visibility: hidden subtree (overriding
  // content-visibility: auto at all times), ContentVisibility::Auto in a content-visibility: auto subtree (when the
  // content is not user relevant and thus skipped), and ContentVisibility::Visible otherwise.
  func usedContentVisibility() -> ContentVisibility {
    return currentRareInheritedData.usedContentVisibility
  }

  // Returns true for skipped content roots and skipped content itself.
  func hasSkippedContent() -> Bool { return wk_interop.RenderStyle_hasSkippedContent(p!) }

  func containIntrinsicWidthType() -> ContainIntrinsicSizeType {
    return currentRareNonInheritedData.containIntrinsicWidthType
  }

  func containIntrinsicHeightType() -> ContainIntrinsicSizeType {
    return currentRareNonInheritedData.containIntrinsicHeightType
  }

  func containIntrinsicWidthHasAuto() -> Bool {
    return wk_interop.RenderStyle_containIntrinsicWidthHasAuto(p!)
  }

  func containIntrinsicHeightHasAuto() -> Bool {
    return wk_interop.RenderStyle_containIntrinsicHeightHasAuto(p!)
  }

  func containIntrinsicLogicalWidthHasAuto() -> Bool {
    return wk_interop.RenderStyle_containIntrinsicLogicalWidthHasAuto(p!)
  }

  func containIntrinsicLogicalHeightHasAuto() -> Bool {
    return wk_interop.RenderStyle_containIntrinsicLogicalHeightHasAuto(p!)
  }

  func containIntrinsicWidth() -> Length? {
    guard let raw = wk_interop.RenderStyle_containIntrinsicWidth(p!) else { return nil }
    return Length(adopting: raw)
  }

  func containIntrinsicHeight() -> Length? {
    guard let raw = wk_interop.RenderStyle_containIntrinsicHeight(p!) else { return nil }
    return Length(adopting: raw)
  }

  func hasAutoLengthContainIntrinsicSize() -> Bool {
    return wk_interop.RenderStyle_hasAutoLengthContainIntrinsicSize(p!)
  }

  func order() -> Int32 {
    return currentMiscData.order
  }

  func flexGrow() -> Float32 { return wk_interop.RenderStyle_flexGrow(p!) }

  func flexShrink() -> Float32 { return wk_interop.RenderStyle_flexShrink(p!) }

  func flexBasis() -> Length {
    return Length(p: wk_interop.RenderStyle_flexBasis(p!))
  }

  func alignContent() -> StyleContentAlignmentData {
    let raw = wk_interop.RenderStyle_alignContent(p)
    return StyleContentAlignmentData(
      position: ContentPosition(rawValue: raw.position)!,
      distribution: ContentDistribution(rawValue: raw.distribution)!,
      overflow: OverflowAlignment(rawValue: raw.overflow)!)
  }

  // TODO(asuhan): don't create a new instance every time this is called
  func counterDirectives() -> CounterDirectiveMap {
    return CounterDirectiveMap(p: wk_interop.RenderStyle_counterDirectives(p))
  }

  // TODO(asuhan): don't create a new instance every time this is called
  func alignItems() -> StyleSelfAlignmentData {
    return convertStyleSelfAlignmentData(wk_interop.RenderStyle_alignItems(p))
  }

  // TODO(asuhan): don't create a new instance every time this is called
  func alignSelf() -> StyleSelfAlignmentData {
    return convertStyleSelfAlignmentData(wk_interop.RenderStyle_alignSelf(p))
  }

  func flexDirection() -> FlexDirection {
    return FlexDirection(rawValue: wk_interop.RenderStyle_flexDirection(p!))!
  }

  func isRowFlexDirection() -> Bool { return wk_interop.RenderStyle_isRowFlexDirection(p!) }

  func isColumnFlexDirection() -> Bool { return wk_interop.RenderStyle_isColumnFlexDirection(p!) }

  func flexWrap() -> FlexWrap { return FlexWrap(rawValue: wk_interop.RenderStyle_flexWrap(p!))! }

  func justifyContent() -> StyleContentAlignmentData {
    let raw = wk_interop.RenderStyle_justifyContent(p)
    return StyleContentAlignmentData(
      position: ContentPosition(rawValue: raw.position)!,
      distribution: ContentDistribution(rawValue: raw.distribution)!,
      overflow: OverflowAlignment(rawValue: raw.overflow)!)
  }

  // TODO(asuhan): don't create a new instance every time this is called
  func justifyItems() -> StyleSelfAlignmentData {
    return convertStyleSelfAlignmentData(wk_interop.RenderStyle_justifyItems(p))
  }

  // TODO(asuhan): don't create a new instance every time this is called
  func justifySelf() -> StyleSelfAlignmentData {
    return convertStyleSelfAlignmentData(wk_interop.RenderStyle_justifySelf(p))
  }

  func namedGridColumnLines() -> NamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func namedGridRowLines() -> NamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func orderedNamedGridColumnLines() -> OrderedNamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func orderedNamedGridRowLines() -> OrderedNamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func autoRepeatNamedGridColumnLines() -> NamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func autoRepeatNamedGridRowLines() -> NamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func autoRepeatOrderedNamedGridColumnLines() -> OrderedNamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func autoRepeatOrderedNamedGridRowLines() -> OrderedNamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func implicitNamedGridColumnLines() -> NamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func implicitNamedGridRowLines() -> NamedGridLinesMap {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func masonryAutoFlow() -> MasonryAutoFlow {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func gridSubgridRows() -> Bool { return wk_interop.RenderStyle_gridSubgridRows(p!) }

  func gridSubgridColumns() -> Bool { return wk_interop.RenderStyle_gridSubgridColumns(p!) }

  func gridMasonryRows() -> Bool { return wk_interop.RenderStyle_gridMasonryRows(p!) }

  func gridMasonryColumns() -> Bool { return wk_interop.RenderStyle_gridMasonryColumns(p!) }

  func gridItemColumnStart() -> GridPosition {
    return convertGridPosition(wk_interop.RenderStyle_gridItemColumnStart(p!))
  }

  func gridItemColumnEnd() -> GridPosition {
    return convertGridPosition(wk_interop.RenderStyle_gridItemColumnEnd(p!))
  }

  func gridItemRowStart() -> GridPosition {
    return convertGridPosition(wk_interop.RenderStyle_gridItemRowStart(p!))
  }

  func gridItemRowEnd() -> GridPosition {
    return convertGridPosition(wk_interop.RenderStyle_gridItemRowEnd(p!))
  }

  func boxShadow() -> ShadowData? {
    return convertShadowData(wk_interop.RenderStyle_boxShadow(p!))
  }

  func boxShadowExtent() -> LayoutBoxExtent {
    return convertLayoutBoxExtentRaw(wk_interop.RenderStyle_boxShadowExtent(p!))
  }

  func boxShadowInsetExtent() -> LayoutBoxExtent {
    return convertLayoutBoxExtentRaw(wk_interop.RenderStyle_boxShadowInsetExtent(p!))
  }

  func boxDecorationBreak() -> BoxDecorationBreak { return currentBoxData.boxDecorationBreak }

  func boxReflect() -> StyleReflection? {
    let raw = wk_interop.RenderStyle_boxReflect(p!)
    return raw != nil ? StyleReflection(raw!) : nil
  }

  func boxSizing() -> BoxSizing { return currentBoxData.boxSizing }

  func marqueeBehavior() -> MarqueeBehavior {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func marqueeDirection() -> MarqueeDirection {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func userModify() -> UserModify {
    return currentRareInheritedData.userModify
  }

  func userDrag() -> UserDrag {
    return currentMiscData.userDrag
  }

  func usedUserSelect() -> UserSelect {
    if effectiveInert() {
      return .None
    }

    let value = userSelect()
    if userModify() != .ReadOnly && userDrag() != .Element {
      return value == .None ? .Text : value
    }

    return value
  }

  func userSelect() -> UserSelect {
    return currentRareInheritedData.userSelect
  }

  func textOverflow() -> TextOverflow {
    return currentMiscData.textOverflow
  }

  func wordBreak() -> WordBreak {
    return currentRareInheritedData.wordBreak
  }

  func overflowWrap() -> OverflowWrap {
    return currentRareInheritedData.overflowWrap
  }

  func wordSpacing() -> Float32 {
    return fontCascade().wordSpacing()
  }

  func nbspMode() -> NBSPMode {
    return currentRareInheritedData.nbspMode
  }

  func lineBreak() -> LineBreak {
    return currentRareInheritedData.lineBreak
  }

  func hyphenationLimitLines() -> Int16 {
    return currentRareInheritedData.hyphenationLimitLines
  }

  func hyphens() -> Hyphens {
    return currentRareInheritedData.hyphens
  }

  func hyphenationLimitBefore() -> Int16 {
    return currentRareInheritedData.hyphenationLimitBefore
  }

  func hyphenationLimitAfter() -> Int16 {
    return currentRareInheritedData.hyphenationLimitAfter
  }

  func computedLocale() -> AtomStringWrapper {
    return AtomStringWrapper(p: wk_interop.RenderStyle_computedLocale(p!))
  }

  func resize() -> Resize {
    return currentMiscData.resize
  }

  func hasInlineColumnAxis() -> Bool { return wk_interop.RenderStyle_hasInlineColumnAxis(p!) }

  func columnProgression() -> ColumnProgression {
    return ColumnProgression(rawValue: wk_interop.RenderStyle_columnProgression(p!))!
  }

  func columnWidth() -> Float32 { return wk_interop.RenderStyle_columnWidth(p!) }

  func hasAutoColumnWidth() -> Bool { return wk_interop.RenderStyle_hasAutoColumnWidth(p!) }

  func hasAutoColumnCount() -> Bool { return wk_interop.RenderStyle_hasAutoColumnCount(p!) }

  func specifiesColumns() -> Bool { return wk_interop.RenderStyle_specifiesColumns(p!) }

  func columnFill() -> ColumnFill {
    return ColumnFill(rawValue: wk_interop.RenderStyle_columnFill(p!))!
  }

  func columnGap() -> GapLength {
    return RenderStyleWrapper.convertGapLength(wk_interop.RenderStyle_columnGap(p!))
  }

  func rowGap() -> GapLength {
    return RenderStyleWrapper.convertGapLength(wk_interop.RenderStyle_rowGap(p!))
  }

  private static func convertGapLength(_ gapRaw: GapLengthRaw) -> GapLength {
    return gapRaw.isNormal
      ? RenderStyleWrapper.normalGap
      : GapLength(length: Length(p: gapRaw.length))
  }

  func transform() -> TransformOperations {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func hasTransform() -> Bool { return wk_interop.RenderStyle_hasTransform(p!) }

  func transformOriginX() -> Length {
    return Length(p: wk_interop.RenderStyle_transformOriginX(p!))
  }

  func transformOriginY() -> Length {
    return Length(p: wk_interop.RenderStyle_transformOriginY(p!))
  }

  func transformOriginZ() -> Float32 { return wk_interop.RenderStyle_transformOriginZ(p!) }

  func transformBox() -> TransformBox {
    return TransformBox(rawValue: wk_interop.RenderStyle_transformBox(p!))!
  }

  func rotate() -> RotateTransformOperation? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func scale() -> ScaleTransformOperation? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func translate() -> TranslateTransformOperation? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func affectsTransform() -> Bool { return wk_interop.RenderStyle_affectsTransform(p!) }

  func textEmphasisMarkString() -> AtomStringWrapper {
    return AtomStringWrapper(p: wk_interop.RenderStyle_textEmphasisMarkString(p!))
  }

  func rubyPosition() -> RubyPosition {
    return currentRareInheritedData.rubyPosition
  }

  func isInterCharacterRubyPosition() -> Bool {
    return wk_interop.RenderStyle_isInterCharacterRubyPosition(p!)
  }

  func rubyAlign() -> RubyAlign {
    return currentRareInheritedData.rubyAlign
  }

  func rubyOverhang() -> RubyOverhang {
    return currentRareInheritedData.rubyOverhang
  }

  func textOrientation() -> TextOrientation {
    return currentRareInheritedData.textOrientation
  }

  func objectFit() -> ObjectFit {
    return currentMiscData.objectFit
  }

  func objectPosition() -> LengthPoint {
    let position = wk_interop.RenderStyle_objectPosition(p!)
    return LengthPoint(x: Length(p: position.x), y: Length(p: position.y))
  }

  // Return true if any transform related property (currently transform, translate, scale, rotate, transformStyle3D or perspective)
  // indicates that we are transforming. The usedTransformStyle3D is not used here because in many cases (such as for deciding
  // whether or not to establish a containing block), the computed value is what matters.
  func hasTransformRelatedProperty() -> Bool {
    return wk_interop.RenderStyle_hasTransformRelatedProperty(p!)
  }

  struct TransformOperationOption: OptionSet {
    let rawValue: UInt8

    static let TransformOrigin = TransformOperationOption(rawValue: 1 << 0)
    static let Translate = TransformOperationOption(rawValue: 1 << 1)
    static let Rotate = TransformOperationOption(rawValue: 1 << 2)
    static let Scale = TransformOperationOption(rawValue: 1 << 3)
    static let Offset = TransformOperationOption(rawValue: 1 << 4)
  }

  static let allTransformOperations: TransformOperationOption = [
    .TransformOrigin, .Translate, .Rotate, .Scale, .Offset,
  ]

  static let individualTransformOperations: TransformOperationOption = [
    .Translate, .Rotate, .Scale, .Offset,
  ]

  func computePerspectiveOrigin(boundingBox: FloatRectWrapper) -> FloatPoint {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func applyPerspective(_ transform: TransformationMatrix, _ originTranslate: FloatPoint3D) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func computeTransformOrigin(_ boundingBox: FloatRectWrapper) -> FloatPoint3D {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func applyTransformOrigin(_ transform: TransformationMatrix, _ originTranslate: FloatPoint3D) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func unapplyTransformOrigin(_ transform: TransformationMatrix, _ originTranslate: FloatPoint3D) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // applyTransform calls applyTransformOrigin(), then applyCSSTransform(), followed by unapplyTransformOrigin().
  func applyTransform(
    _ transform: inout TransformationMatrix, _ transformData: TransformOperationData,
    _ options: TransformOperationOption
  ) {
    assert(transformData.motionPathData == nil)
    RenderStyle_applyTransform(
      p!, transform.interop(),
      TransformOperationDataRaw(
        boundingBox: toFloatRectRaw(transformData.boundingBox),
        isSVGRenderer: transformData.isSVGRenderer),
      options.rawValue)
  }

  func hasPositionedMask() -> Bool { return wk_interop.RenderStyle_hasPositionedMask(p!) }

  func hasMask() -> Bool { return wk_interop.RenderStyle_hasMask(p!) }

  func backfaceVisibility() -> BackfaceVisibility {
    return currentRareNonInheritedData.backfaceVisibility
  }

  func perspective() -> Float32 {
    return currentRareNonInheritedData.perspective
  }

  func usedPerspective() -> Float32 { return wk_interop.RenderStyle_usedPerspective(p!) }

  func hasPerspective() -> Bool { return wk_interop.RenderStyle_hasPerspective(p!) }

  func perspectiveOriginX() -> Length { return currentRareNonInheritedData.perspectiveOriginX }

  func perspectiveOriginY() -> Length { return currentRareNonInheritedData.perspectiveOriginY }

  func lineBoxContain() -> LineBoxContain {
    return currentRareInheritedData.lineBoxContain
  }

  func lineClamp() -> LineClampValue {
    let raw = wk_interop.RenderStyle_lineClamp(p!)
    return LineClampValue(value: raw.value, type: raw.isPercentage ? .Percentage : .LineCount)
  }

  func blockEllipsis() -> BlockEllipsis {
    let blockEllipsisRaw = wk_interop.RenderStyle_blockEllipsis(p!)
    let type = BlockEllipsis.Type_(rawValue: blockEllipsisRaw.type)!
    return BlockEllipsis(type: type, string: AtomStringWrapper(p: blockEllipsisRaw.string))
  }

  func maxLines() -> UInt64 {
    return currentRareNonInheritedData.maxLines
  }

  func overflowContinue() -> OverflowContinue {
    return currentRareNonInheritedData.overflowContinue
  }

  func initialLetterDrop() -> Int32 {
    return wk_interop.RenderStyle_initialLetterDrop(p!)
  }

  func initialLetterHeight() -> Int32 {
    return wk_interop.RenderStyle_initialLetterHeight(p!)
  }

  func eventListenerRegionTypes() -> EventListenerRegionType {
    return currentRareInheritedData.eventListenerRegionTypes
  }

  func effectiveInert() -> Bool {
    return currentRareInheritedData.effectiveInert
  }

  func scrollMargin() -> LengthBox { return currentRareNonInheritedData.scrollMargin }

  func scrollPadding() -> LengthBox { return currentRareNonInheritedData.scrollPadding }

  func hasSnapPosition() -> Bool { return wk_interop.RenderStyle_hasSnapPosition(p!) }

  func scrollSnapAlign() -> ScrollSnapAlign {
    let raw = wk_interop.RenderStyle_scrollSnapAlign(p!)
    return ScrollSnapAlign(
      blockAlign: ScrollSnapAxisAlignType(rawValue: raw.blockAlign)!,
      inlineAlign: ScrollSnapAxisAlignType(rawValue: raw.inlineAlign)!)
  }

  func scrollSnapStop() -> ScrollSnapStop {
    return currentRareNonInheritedData.scrollSnapStop
  }

  func scrollbarGutter() -> ScrollbarGutter {
    let raw = wk_interop.RenderStyle_scrollbarGutter(p!)
    return ScrollbarGutter(isAuto: raw.isAuto, bothEdges: raw.bothEdges)
  }

  func scrollbarWidth() -> ScrollbarWidth {
    return currentRareNonInheritedData.scrollbarWidth
  }

  func textSecurity() -> TextSecurity {
    return currentRareInheritedData.textSecurity
  }

  func writingMode() -> WritingMode {
    return currentInheritedFlags.writingMode
  }

  func isHorizontalWritingMode() -> Bool {
    return wk_interop.RenderStyle_isHorizontalWritingMode(p!)
  }

  func isVerticalWritingMode() -> Bool {
    return wk_interop.RenderStyle_isVerticalWritingMode(p!)
  }

  func isFlippedLinesWritingMode() -> Bool {
    return wk_interop.RenderStyle_isFlippedLinesWritingMode(p!)
  }

  func isFlippedBlocksWritingMode() -> Bool {
    return wk_interop.RenderStyle_isFlippedBlocksWritingMode(p!)
  }

  func blockFlowDirection() -> FlowDirection {
    return FlowDirection(rawValue: wk_interop.RenderStyle_blockFlowDirection(p!))!
  }

  func typographicMode() -> TypographicMode {
    return wk_interop.RenderStyle_typographicMode(p!) ? .Vertical : .Horizontal
  }

  func imageOrientation() -> ImageOrientation {
    return ImageOrientation(
      orientation: ImageOrientation.Orientation(
        rawValue: wk_interop.RenderStyle_imageOrientation(p!))!)
  }

  func imageRendering() -> ImageRendering {
    return currentRareInheritedData.imageRendering
  }

  func filter() -> FilterOperations { return FilterOperations(wk_interop.RenderStyle_filter(p!)) }

  func hasFilter() -> Bool { return wk_interop.RenderStyle_hasFilter(p!) }

  func hasReferenceFilterOnly() -> Bool { return wk_interop.RenderStyle_hasReferenceFilterOnly(p!) }

  func appleColorFilter() -> FilterOperations {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func hasAppleColorFilter() -> Bool { return wk_interop.RenderStyle_hasAppleColorFilter(p!) }

  func hasBackdropFilter() -> Bool { return wk_interop.RenderStyle_hasBackdropFilter(p!) }

  func isInSubtreeWithBlendMode() -> Bool {
    return currentRareInheritedData.isInSubtreeWithBlendMode
  }

  func blendMode() -> BlendMode {
    return currentRareNonInheritedData.effectiveBlendMode
  }

  func hasBlendMode() -> Bool { return wk_interop.RenderStyle_hasBlendMode(p!) }

  func isolation() -> Isolation {
    return currentRareNonInheritedData.isolation
  }

  func hasIsolation() -> Bool { return isolation() != .Auto }

  func shouldPlaceVerticalScrollbarOnLeft() -> Bool {
    return (!isLeftToRightDirection() && isHorizontalWritingMode())
      || blockFlowDirection() == .RightToLeft
  }

  func usesStandardScrollbarStyle() -> Bool {
    return wk_interop.RenderStyle_usesStandardScrollbarStyle(p!)
  }

  func usesLegacyScrollbarStyle() -> Bool {
    return hasPseudoStyle(pseudo: .WebKitScrollbar) && !usesStandardScrollbarStyle()
  }

  func viewTransitionName() -> Style.ScopedName? {
    let raw = wk_interop.RenderStyle_viewTransitionName(p!)
    if !raw.is_valid {
      return nil
    }
    return Style.ScopedName(
      name: AtomStringWrapper(p: raw.name, true),
      scopeOrdinal: Style.ScopeOrdinal(rawValue: raw.scopeOrdinal)!, isIdentifier: raw.isIdentifier)
  }

  func setDisplay(value: DisplayType) {
    wk_interop.RenderStyle_setDisplay(p!, value.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setPosition(v: PositionType) {
    wk_interop.RenderStyle_setPosition(p!, v.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setWidth(length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setWidth(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setHeight(length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setHeight(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setLogicalWidth(_ width: Length) {
    width.withCxxLength { wk_interop.RenderStyle_setLogicalWidth(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setLogicalHeight(_ height: Length) {
    height.withCxxLength { wk_interop.RenderStyle_setLogicalHeight(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setMinWidth(_ length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setMinWidth(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setMinHeight(_ length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setMinHeight(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setLogicalMinWidth(_ width: Length) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setBackgroundColor(_ value: StyleColorWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setTextIndent(_ length: Length) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setTextAlign(_ v: TextAlignMode) {
    wk_interop.RenderStyle_setTextAlign(p!, v.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setDirection(_ v: TextDirection) {
    wk_interop.RenderStyle_setDirection(p!, v == .RTL)
    RenderStyleWrapper.copiesMayChange()
  }

  func setMaskBorder(image: NinePieceImage) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setMarginTop(_ length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setMarginTop(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setMarginBottom(_ length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setMarginBottom(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setMarginLeft(_ length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setMarginLeft(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setMarginRight(_ length: Length) {
    length.withCxxLength { wk_interop.RenderStyle_setMarginRight(p!, $0) }
    RenderStyleWrapper.copiesMayChange()
  }

  func setMarginStart(_ margin: Length) {
    if isHorizontalWritingMode() {
      if isLeftToRightDirection() {
        setMarginLeft(margin)
      } else {
        setMarginRight(margin)
      }
    } else {
      if isLeftToRightDirection() {
        setMarginTop(margin)
      } else {
        setMarginBottom(margin)
      }
    }
  }

  func setMarginEnd(_ margin: Length) {
    if isHorizontalWritingMode() {
      if isLeftToRightDirection() {
        setMarginRight(margin)
      } else {
        setMarginLeft(margin)
      }
    } else {
      if isLeftToRightDirection() {
        setMarginBottom(margin)
      } else {
        setMarginTop(margin)
      }
    }
  }

  func setMarginBefore(_ margin: Length) {
    if isHorizontalWritingMode() {
      if isFlippedBlocksWritingMode() {
        setMarginBottom(margin)
      } else {
        setMarginTop(margin)
      }
    } else {
      if isFlippedBlocksWritingMode() {
        setMarginRight(margin)
      } else {
        setMarginLeft(margin)
      }
    }
  }

  func setMarginAfter(_ margin: Length) {
    if isHorizontalWritingMode() {
      if isFlippedBlocksWritingMode() {
        setMarginTop(margin)
      } else {
        setMarginBottom(margin)
      }
    } else {
      if isFlippedBlocksWritingMode() {
        setMarginLeft(margin)
      } else {
        setMarginRight(margin)
      }
    }
  }

  func setPaddingBox(_ box: LengthBox) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func printColorAdjust() -> PrintColorAdjust {
    return currentInheritedFlags.printColorAdjust
  }

  func usedZIndex() -> Int32 { return currentBoxData.usedZIndex }

  func hasAutoUsedZIndex() -> Bool { return currentBoxData.hasAutoUsedZIndex }

  func setUsedZIndex(index: Int32) {
    wk_interop.RenderStyle_setUsedZIndex(p!, index)
    RenderStyleWrapper.copiesMayChange()
  }

  func setFlexGrow(_ grow: Float32) {
    wk_interop.RenderStyle_setFlexGrow(p!, grow)
    RenderStyleWrapper.copiesMayChange()
  }

  func setFlexShrink(_ shrink: Float32) {
    wk_interop.RenderStyle_setFlexShrink(p!, shrink)
    RenderStyleWrapper.copiesMayChange()
  }

  func setAlignContent(_ data: StyleContentAlignmentData) {
    wk_interop.RenderStyle_setAlignContent(
      p!,
      StyleContentAlignmentDataRaw(
        position: data.position.rawValue, distribution: data.distribution.rawValue,
        overflow: data.overflow.rawValue))
    RenderStyleWrapper.copiesMayChange()
  }

  func setAlignItems(_ data: StyleSelfAlignmentData) {
    wk_interop.RenderStyle_setAlignItems(
      p!,
      StyleSelfAlignmentDataRaw(
        position: data.position.rawValue, overflow: data.overflow.rawValue,
        isLegacy: data.positionType == .Legacy))
    RenderStyleWrapper.copiesMayChange()
  }

  func setAlignSelfPosition(_ position: ItemPosition) {
    wk_interop.RenderStyle_setAlignSelfPosition(p!, position.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setFlexDirection(_ direction: FlexDirection) {
    wk_interop.RenderStyle_setFlexDirection(p!, direction.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setFlexWrap(_ wrap: FlexWrap) {
    wk_interop.RenderStyle_setFlexWrap(p!, wrap.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setJustifyContent(_ data: StyleContentAlignmentData) {
    wk_interop.RenderStyle_setJustifyContent(
      p!,
      StyleContentAlignmentDataRaw(
        position: data.position.rawValue, distribution: data.distribution.rawValue,
        overflow: data.overflow.rawValue))
    RenderStyleWrapper.copiesMayChange()
  }

  func setColumnSpan(_ span: ColumnSpan) {
    wk_interop.RenderStyle_setColumnSpan(p!, span == .All)
    RenderStyleWrapper.copiesMayChange()
  }

  func inheritColumnPropertiesFrom(_ parent: RenderStyleWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setTransform(operations: TransformOperations) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setTransformOriginX(length: Length) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setTransformOriginY(length: Length) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func setLineBoxContain(c: LineBoxContain) {
    wk_interop.RenderStyle_setLineBoxContain(p!, c.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  static func paintTypesForPaintOrder(order: PaintOrder) -> ArraySlice<PaintType> {
    switch order {
    case .Normal, .Fill:
      return RenderStyleWrapper.fill[...]
    case .FillMarkers:
      return RenderStyleWrapper.fillMarkers[...]
    case .Stroke:
      return RenderStyleWrapper.stroke[...]
    case .StrokeMarkers:
      return RenderStyleWrapper.strokeMarkers[...]
    case .Markers:
      return RenderStyleWrapper.markers[...]
    case .MarkersStroke:
      return RenderStyleWrapper.markersStroke[...]
    }
  }

  // TODO(asuhan): use fixed size arrays
  private static let fill: [PaintType] = [.Fill, .Stroke, .Markers]
  private static let fillMarkers: [PaintType] = [.Fill, .Markers, .Stroke]
  private static let stroke: [PaintType] = [.Stroke, .Fill, .Markers]
  private static let strokeMarkers: [PaintType] = [.Stroke, .Markers, .Fill]
  private static let markers: [PaintType] = [.Markers, .Fill, .Stroke]
  private static let markersStroke: [PaintType] = [.Markers, .Stroke, .Fill]

  func computedStrokeWidth(viewportSize: IntSize) -> Float32 {
    return wk_interop.RenderStyle_computedStrokeWidth(p!, viewportSize.width, viewportSize.height)
  }

  private func hasExplicitlySetStrokeWidth() -> Bool {
    return wk_interop.RenderStyle_hasExplicitlySetStrokeWidth(p!)
  }

  func hasPositiveStrokeWidth() -> Bool {
    if !hasExplicitlySetStrokeWidth() {
      return textStrokeWidth() > 0
    }

    return strokeWidth().isPositive()
  }

  private func strokeColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkStrokeColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func usedStrokeColorProperty() -> CSSPropertyID {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func shapeOutside() -> ShapeValue? {
    let raw = wk_interop.RenderStyle_shapeOutside(p!)
    return raw != nil ? ShapeValue(raw!) : nil
  }

  func protectedShapeOutside() -> ShapeValue? {
    return shapeOutside()  // TODO(asuhan): just remove this wrapper, not needed in Swift
  }

  func shapeMargin() -> Length { return currentRareNonInheritedData.shapeMargin }

  static func initialShapeMargin() -> Length {
    return Length(adopting: wk_interop.RenderStyle_initialShapeMargin())
  }

  func shapeImageThreshold() -> Float32 {
    return currentRareNonInheritedData.shapeImageThreshold
  }

  static func initialShapeImageThreshold() -> Float32 { return 0 }

  func clipPath() -> PathOperation? {
    let clipPathRaw = wk_interop.RenderStyle_clipPath(p!)
    if !clipPathRaw.is_valid {
      return nil
    }
    let type = PathOperation.Type_(rawValue: clipPathRaw.type)!
    let referenceBox = CSSBoxType(rawValue: clipPathRaw.referenceBox)!
    // TODO(asuhan): use the right concrete type for returned PathOperation
    return PathOperation(type, referenceBox)
  }

  func contentData() -> ContentData? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func hyphenString() -> AtomStringWrapper {
    return AtomStringWrapper(p: wk_interop.RenderStyle_hyphenString(p!))
  }

  func isDisplayInlineType() -> Bool {
    return wk_interop.RenderStyle_isDisplayInlineType(p!)
  }

  func isOriginalDisplayInlineType() -> Bool {
    return wk_interop.RenderStyle_isOriginalDisplayInlineType(p!)
  }

  func isDisplayFlexibleBoxIncludingDeprecatedOrGridBox() -> Bool {
    return wk_interop.RenderStyle_isDisplayFlexibleBoxIncludingDeprecatedOrGridBox(p!)
  }

  func isDisplayBlockLevel() -> Bool {
    return wk_interop.RenderStyle_isDisplayBlockLevel(p!)
  }

  func isOriginalDisplayBlockType() -> Bool {
    return wk_interop.RenderStyle_isOriginalDisplayBlockType(p!)
  }

  func isDisplayTableOrTablePart() -> Bool {
    return wk_interop.RenderStyle_isDisplayTableOrTablePart(p!)
  }

  func isOriginalDisplayListItemType() -> Bool {
    return wk_interop.RenderStyle_isOriginalDisplayListItemType(p!)
  }

  func visitedDependentColor(colorProperty: CSSPropertyID, paintBehavior: PaintBehavior = [])
    -> ColorWrapper
  {
    let unvisitedColor = colorResolvingCurrentColor(colorProperty, false)
    if insideLink() != .InsideVisited {
      return unvisitedColor
    }

    if paintBehavior.contains(.DontShowVisitedLinks) {
      return unvisitedColor
    }

    if isInSubtreeWithBlendMode() {
      return unvisitedColor
    }

    let visitedColor = colorResolvingCurrentColor(colorProperty, true)

    // FIXME: Technically someone could explicitly specify the color transparent, but for now we'll just
    // assume that if the background color is transparent that it wasn't set. Note that it's weird that
    // we're returning unvisited info for a visited link, but given our restriction that the alpha values
    // have to match, it makes more sense to return the unvisited background color if specified than it
    // does to return black. This behavior matches what Firefox 4 does as well.
    if colorProperty == .CSSPropertyBackgroundColor && visitedColor == ColorWrapper.transparentBlack
    {
      return unvisitedColor
    }

    // Take the alpha from the unvisited color, but get the RGB values from the visited color.
    return visitedColor.colorWithAlpha(unvisitedColor.alphaAsFloat())
  }

  func visitedDependentColorWithColorFilter(
    colorProperty: CSSPropertyID, paintBehavior: PaintBehavior = []
  ) -> ColorWrapper {
    let c = wk_interop.RenderStyle_visitedDependentColorWithColorFilter(
      p!, colorProperty.rawValue, paintBehavior.rawValue)
    return ColorWrapper(SRGBA(red: c.red, green: c.green, blue: c.blue, alpha: c.alpha))
  }

  func colorByApplyingColorFilter(color: ColorWrapper) -> ColorWrapper {
    let srgba = color.toSRGBA()
    let c = wk_interop.RenderStyle_colorByApplyingColorFilter(
      p!, SRGBARaw(red: srgba.red, green: srgba.green, blue: srgba.blue, alpha: srgba.alpha))
    return ColorWrapper(SRGBA(red: c.red, green: c.green, blue: c.blue, alpha: c.alpha))
  }

  func colorWithColorFilter(color: StyleColorWrapper) -> ColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  static func initialDisplay() -> DisplayType { return .Inline }

  static func initialTextAlign() -> TextAlignMode {
    return .Start
  }

  static func initialTextIndent() -> Length {
    return zeroLength()
  }

  static func zeroLength() -> Length {
    return Length(type: .Fixed)
  }

  static func initialZoom() -> Float32 { return 1 }

  static func initialBoxDecorationBreak() -> BoxDecorationBreak {
    return .Slice
  }

  static func initialHyphenationLimitBefore() -> Int16 {
    return -1
  }

  static func initialHyphenationLimitAfter() -> Int16 {
    return -1
  }

  static func initialHyphenationLimitLines() -> Int16 {
    return -1
  }

  static func initialLineBoxContain() -> LineBoxContain {
    return [.Block, .Inline, .Replaced]
  }

  func letterSpacing() -> Float32 {
    return wk_interop.RenderStyle_letterSpacing(p!)
  }

  func getBoxShadowHorizontalExtent(left: inout LayoutUnit, right: inout LayoutUnit) {
    left = LayoutUnit.fromRawValue(
      value: wk_interop.RenderStyle_getBoxShadowHorizontalExtentLeft(p!))
    right = LayoutUnit.fromRawValue(
      value: wk_interop.RenderStyle_getBoxShadowHorizontalExtentRight(p!))
  }

  func getBoxShadowVerticalExtent(top: inout LayoutUnit, bottom: inout LayoutUnit) {
    top = LayoutUnit.fromRawValue(value: wk_interop.RenderStyle_getBoxShadowVerticalExtentTop(p!))
    bottom = LayoutUnit.fromRawValue(
      value: wk_interop.RenderStyle_getBoxShadowVerticalExtentBottom(p!))
  }

  func lineAlign() -> LineAlign {
    return currentRareInheritedData.lineAlign
  }

  func lineSnap() -> LineSnap {
    return currentRareInheritedData.lineSnap
  }

  func pointerEvents() -> PointerEvents {
    return currentInheritedFlags.pointerEvents
  }

  func usedPointerEvents() -> PointerEvents {
    return PointerEvents(rawValue: wk_interop.RenderStyle_usedPointerEvents(p!))!
  }

  func usedTransformStyle3D() -> TransformStyle3D {
    return TransformStyle3D(rawValue: wk_interop.RenderStyle_usedTransformStyle3D(p!))!
  }

  func preserves3D() -> Bool { return wk_interop.RenderStyle_preserves3D(p!) }

  func setUnicodeBidi(v: UnicodeBidi) {
    wk_interop.RenderStyle_setUnicodeBidi(p!, v.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setTextWrapMode(v: TextWrapMode) {
    wk_interop.RenderStyle_setTextWrapMode(p!, v == .NoWrap)
    RenderStyleWrapper.copiesMayChange()
  }

  func setWhiteSpaceCollapse(_ v: WhiteSpaceCollapse) {
    wk_interop.RenderStyle_setWhiteSpaceCollapse(p!, v.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  func setTextTransform(_ v: TextTransform) {
    wk_interop.RenderStyle_setTextTransform(p!, v.rawValue)
    RenderStyleWrapper.copiesMayChange()
  }

  @discardableResult
  func setFontDescription(description: FontCascadeDescriptionWrapper) -> Bool {
    let changed = wk_interop.RenderStyle_setFontDescription(p!, description.p)
    RenderStyleWrapper.copiesMayChange()
    return changed
  }

  func capStyle() -> LineCap {
    return currentRareInheritedData.capStyle
  }

  func paintOrder() -> PaintOrder {
    return currentRareInheritedData.paintOrder
  }

  func joinStyle() -> LineJoin {
    return currentRareInheritedData.joinStyle
  }

  private func strokeWidth() -> Length { return currentRareInheritedData.strokeWidth }

  func hasVisibleStroke() -> Bool { return wk_interop.RenderStyle_hasVisibleStroke(p!) }

  func computedStrokeColor() -> ColorWrapper {
    let c = wk_interop.RenderStyle_computedStrokeColor(p!)
    return ColorWrapper(SRGBA(red: c.red, green: c.green, blue: c.blue, alpha: c.alpha))
  }

  func strokeMiterLimit() -> Float32 {
    return currentRareInheritedData.miterLimit
  }

  func svgStyle() -> SVGRenderStyle {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func fillPaintColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func hasExplicitlySetColor() -> Bool {
    return currentInheritedFlags.hasExplicitlySetColor
  }

  private func strokePaintColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func quotes() -> QuotesData? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func willChange() -> WillChangeData? {
    let raw = wk_interop.RenderStyle_willChange(p!)
    return raw != nil ? WillChangeData(raw!) : nil
  }

  func diff(_ other: RenderStyleWrapper) -> (
    StyleDifference, StyleDifferenceContextSensitiveProperty
  ) {
    var changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty()

    if changeRequiresLayout(other, &changedContextSensitiveProperties) {
      return (.Layout, changedContextSensitiveProperties)
    }

    if changeRequiresPositionedLayoutOnly(other, &changedContextSensitiveProperties) {
      return (.LayoutPositionedMovementOnly, changedContextSensitiveProperties)
    }

    if changeRequiresLayerRepaint(other, &changedContextSensitiveProperties) {
      return (.RepaintLayer, changedContextSensitiveProperties)
    }

    if changeRequiresRepaint(other, &changedContextSensitiveProperties) {
      return (.Repaint, changedContextSensitiveProperties)
    }

    if changeRequiresRepaintIfText(other, &changedContextSensitiveProperties) {
      return (.RepaintIfText, changedContextSensitiveProperties)
    }

    // FIXME: RecompositeLayer should also behave as a priority bit (e.g when the style change requires layout, we know that
    // the content also needs repaint and it will eventually get repainted,
    // but a repaint type of change (e.g. color change) does not necessarily trigger recomposition).
    if changeRequiresRecompositeLayer(other, &changedContextSensitiveProperties) {
      return (.RecompositeLayer, changedContextSensitiveProperties)
    }

    // Cursors are not checked, since they will be set appropriately in response to mouse events,
    // so they don't need to cause any repaint or layout.

    // Animations don't need to be checked either.  We always set the new style on the RenderObject, so we will get a chance to fire off
    // the resulting transition properly.
    return (.Equal, changedContextSensitiveProperties)
  }

  func diffRequiresLayerRepaint(_ style: RenderStyleWrapper, isComposited: Bool) -> Bool {
    var changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty()

    if changeRequiresRepaint(style, &changedContextSensitiveProperties) {
      return true
    }

    if isComposited && changeRequiresLayerRepaint(style, &changedContextSensitiveProperties) {
      return changedContextSensitiveProperties.contains(.ClipRect)
    }

    return false
  }

  private func unresolvedColorForProperty(
    _ colorProperty: CSSPropertyID, _ visitedLink: Bool = false
  ) -> StyleColorWrapper {
    switch colorProperty {
    case .CSSPropertyAccentColor:
      return accentColor()
    case .CSSPropertyColor:
      return StyleColorWrapper(visitedLink ? visitedLinkColor() : color())
    case .CSSPropertyBackgroundColor:
      return visitedLink ? visitedLinkBackgroundColor() : backgroundColor()
    case .CSSPropertyBorderBottomColor:
      return visitedLink ? visitedLinkBorderBottomColor() : borderBottomColor()
    case .CSSPropertyBorderLeftColor:
      return visitedLink ? visitedLinkBorderLeftColor() : borderLeftColor()
    case .CSSPropertyBorderRightColor:
      return visitedLink ? visitedLinkBorderRightColor() : borderRightColor()
    case .CSSPropertyBorderTopColor:
      return visitedLink ? visitedLinkBorderTopColor() : borderTopColor()
    case .CSSPropertyFill:
      return fillPaintColor()
    case .CSSPropertyFloodColor:
      return floodColor()
    case .CSSPropertyLightingColor:
      return lightingColor()
    case .CSSPropertyOutlineColor:
      return visitedLink ? visitedLinkOutlineColor() : outlineColor()
    case .CSSPropertyStopColor:
      return stopColor()
    case .CSSPropertyStroke:
      return strokePaintColor()
    case .CSSPropertyStrokeColor:
      return visitedLink ? visitedLinkStrokeColor() : strokeColor()
    case .CSSPropertyBorderBlockEndColor, .CSSPropertyBorderBlockStartColor,
      .CSSPropertyBorderInlineEndColor, .CSSPropertyBorderInlineStartColor:
      return unresolvedColorForProperty(
        CSSProperty.resolveDirectionAwareProperty(
          id: colorProperty, direction: direction(), writingMode: writingMode()))
    case .CSSPropertyColumnRuleColor:
      return visitedLink ? visitedLinkColumnRuleColor() : columnRuleColor()
    case .CSSPropertyTextEmphasisColor:
      return visitedLink ? visitedLinkTextEmphasisColor() : textEmphasisColor()
    case .CSSPropertyWebkitTextFillColor:
      return visitedLink ? visitedLinkTextFillColor() : textFillColor()
    case .CSSPropertyWebkitTextStrokeColor:
      return visitedLink ? visitedLinkTextStrokeColor() : textStrokeColor()
    case .CSSPropertyTextDecorationColor:
      return visitedLink ? visitedLinkTextDecorationColor() : textDecorationColor()
    case .CSSPropertyCaretColor:
      return visitedLink ? visitedLinkCaretColor() : caretColor()
    default:
      fatalError("Not reached")
    }
  }

  private func colorResolvingCurrentColor(_ colorProperty: CSSPropertyID, _ visitedLink: Bool)
    -> ColorWrapper
  {
    let result = unresolvedColorForProperty(colorProperty, visitedLink)

    if result.isCurrentColor() {
      if colorProperty == .CSSPropertyTextDecorationColor {
        if hasPositiveStrokeWidth() {
          // Prefer stroke color if possible but not if it's fully transparent.
          let strokeColor = colorResolvingCurrentColor(usedStrokeColorProperty(), visitedLink)
          if strokeColor.isVisible() {
            return strokeColor
          }
        }

        return colorResolvingCurrentColor(.CSSPropertyWebkitTextFillColor, visitedLink)
      }

      return visitedLink ? visitedLinkColor() : color()
    }

    return colorResolvingCurrentColor(color: result, visitedLink: visitedLink)
  }

  // Resolves the currentColor keyword, but must not be used for the "color" property which has a different semantic.
  func colorResolvingCurrentColor(color: StyleColorWrapper, visitedLink: Bool = false)
    -> ColorWrapper
  {
    let c = wk_interop.RenderStyle_colorResolvingCurrentColor(p!, color.interop(), visitedLink)
    return ColorWrapper(SRGBA(red: c.red, green: c.green, blue: c.blue, alpha: c.alpha))
  }

  static func initialObjectPosition() -> LengthPoint {
    let raw = wk_interop.RenderStyle_initialObjectPosition()
    return LengthPoint(
      x: Length(adopting: raw.x), y: Length(adopting: raw.y))
  }

  static func initialMinSize() -> Length {
    return Length(adopting: wk_interop.RenderStyle_initialMinSize())
  }

  static func initialMaxSize() -> Length {
    return Length(adopting: wk_interop.RenderStyle_initialMaxSize())
  }

  private func borderLeftColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func borderRightColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func borderTopColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func borderBottomColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func backgroundColor() -> StyleColorWrapper {
    return StyleColorWrapper(wk_interop.RenderStyle_backgroundColor(p!)!)
  }

  func color() -> ColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func columnRuleColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func outlineColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func textEmphasisColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func textFillColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func textStrokeColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func caretColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func visitedLinkColor() -> ColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkBackgroundColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkBorderLeftColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkBorderRightColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkBorderBottomColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkBorderTopColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkOutlineColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkColumnRuleColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func textDecorationColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkTextDecorationColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkTextEmphasisColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkTextFillColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkTextStrokeColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func visitedLinkCaretColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func stopColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func floodColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func lightingColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func accentColor() -> StyleColorWrapper {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func offsetPath() -> PathOperation? {
    if wk_interop.RenderStyle_offsetPath(p!) == nil {
      return nil
    }
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func offsetDistance() -> Length { return currentRareNonInheritedData.offsetDistance }

  func offsetPosition() -> LengthPoint {
    let position = wk_interop.RenderStyle_offsetPosition(p!)
    return LengthPoint(x: Length(p: position.x), y: Length(p: position.y))
  }

  func offsetAnchor() -> LengthPoint {
    let anchor = wk_interop.RenderStyle_offsetAnchor(p!)
    return LengthPoint(x: Length(p: anchor.x), y: Length(p: anchor.y))
  }

  func offsetRotate() -> OffsetRotation {
    let offsetRotation = wk_interop.RenderStyle_offsetRotate(p!)
    return OffsetRotation(angle: offsetRotation.angle, hasAuto: offsetRotation.hasAuto)
  }

  func blockStepSize() -> Length? {
    guard let raw = wk_interop.RenderStyle_blockStepSize(p!) else { return nil }
    return Length(adopting: raw)
  }

  func scrollAnchoringSuppressionStyleDidChange(_ other: RenderStyleWrapper?) -> Bool {
    assert(other == nil || other!.p != nil)
    return wk_interop.RenderStyle_scrollAnchoringSuppressionStyleDidChange(p!, other?.p)
  }

  func outOfFlowPositionStyleDidChange(_ other: RenderStyleWrapper?) -> Bool {
    assert(other == nil || other!.p != nil)
    return wk_interop.RenderStyle_outOfFlowPositionStyleDidChange(p!, other?.p)
  }

  struct NonInheritedFlags {
    var effectiveDisplay: DisplayType = .Inline
    var overflowX: Overflow = .Visible
    var overflowY: Overflow = .Visible
    var clear: Clear = .None
    var position: PositionType = .Static
    var unicodeBidi: UnicodeBidi = .Normal
    var floating: Float = .None
    var usesViewportUnits = false
    var usesContainerUnits = false
    var isUnique = false  // Style cannot be shared.
    var textDecorationLine: TextDecorationLine = []
    var hasExplicitlyInheritedProperties = false  // Explicitly inherits a non-inherited property.
    var disallowsFastPathInheritance = false
    var emptyState = false
    var firstChildState = false
    var lastChildState = false
    var isLink = false
    var pseudoElementType: PseudoId = .None
  }

  struct InheritedFlags {
    var writingMode: WritingMode = .HorizontalTb
    var direction: TextDirection = .LTR
    var whiteSpaceCollapse: WhiteSpaceCollapse = .Collapse
    var textWrapMode: TextWrapMode = .Wrap
    var textAlign: TextAlignMode = .Start
    var textWrapStyle: TextWrapStyle = .Auto
    var textTransform: TextTransform = []
    var textDecorationLines: TextDecorationLine = []
    var pointerEvents: PointerEvents = .Auto
    var visibility: Visibility = .Visible
    var cursor: CursorType = .Auto
    var cursorVisibility: CursorVisibility = .Auto
    var listStylePosition: ListStylePosition = .Outside
    var emptyCells: EmptyCell = .Show
    var borderCollapse: BorderCollapse = .Separate
    var captionSide: CaptionSide = .Top
    var boxDirection: BoxDirection = .Normal
    var rtlOrdering: Order = .Logical
    var hasExplicitlySetColor = false
    var printColorAdjust: PrintColorAdjust = .Economy
    var insideLink: InsideLink = .NotInside
    var insideDefaultButton = false
  }

  func changeRequiresLayout(
    _ other: RenderStyleWrapper,
    _ changedContextSensitiveProperties: inout StyleDifferenceContextSensitiveProperty
  ) -> Bool {
    let r = wk_interop.RenderStyle_changeRequiresLayout(p!, other.p!)
    changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty(rawValue: r.diff)
    return r.requires_layout
  }

  func changeRequiresPositionedLayoutOnly(
    _ other: RenderStyleWrapper,
    _ changedContextSensitiveProperties: inout StyleDifferenceContextSensitiveProperty
  ) -> Bool {
    let r = wk_interop.RenderStyle_changeRequiresPositionedLayoutOnly(p!, other.p!)
    changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty(rawValue: r.diff)
    return r.requires_layout
  }

  func changeRequiresLayerRepaint(
    _ other: RenderStyleWrapper,
    _ changedContextSensitiveProperties: inout StyleDifferenceContextSensitiveProperty
  ) -> Bool {
    let r = wk_interop.RenderStyle_changeRequiresLayerRepaint(p!, other.p!)
    changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty(rawValue: r.diff)
    return r.requires_layout
  }

  func changeRequiresRepaint(
    _ other: RenderStyleWrapper,
    _ changedContextSensitiveProperties: inout StyleDifferenceContextSensitiveProperty
  ) -> Bool {
    let r = wk_interop.RenderStyle_changeRequiresRepaint(p!, other.p!)
    changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty(rawValue: r.diff)
    return r.requires_layout
  }

  func changeRequiresRepaintIfText(
    _ other: RenderStyleWrapper,
    _ changedContextSensitiveProperties: inout StyleDifferenceContextSensitiveProperty
  ) -> Bool {
    let r = wk_interop.RenderStyle_changeRequiresRepaintIfText(p!, other.p!)
    changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty(rawValue: r.diff)
    return r.requires_layout
  }

  func changeRequiresRecompositeLayer(
    _ other: RenderStyleWrapper,
    _ changedContextSensitiveProperties: inout StyleDifferenceContextSensitiveProperty
  ) -> Bool {
    let r = wk_interop.RenderStyle_changeRequiresRecompositeLayer(p!, other.p!)
    changedContextSensitiveProperties = StyleDifferenceContextSensitiveProperty(rawValue: r.diff)
    return r.requires_layout
  }

  var nonInheritedData = StyleNonInheritedData()
  var nonInheritedFlags = NonInheritedFlags()

  var rareInheritedData = StyleRareInheritedData()
  var inheritedData = StyleInheritedData()
  var inheritedFlags = InheritedFlags()

  var m_svgStyle = SVGRenderStyle()

  // NB(asuhan): cache normal gap to avoid re-allocating empty Length objects, until we use native render style
  private static let normalGap = GapLength()
}

func collapsedBorderStyle(style: BorderStyle) -> BorderStyle {
  if style == .Outset {
    return .Groove
  }
  if style == .Inset {
    return .Ridge
  }
  return style
}

func pseudoElementRendererIsNeeded(style: RenderStyleWrapper?) -> Bool {
  return style != nil && style!.display() != .None && style!.contentData() != nil
}

func isNonVisibleOverflow(_ overflow: Overflow) -> Bool {
  return overflow == .Hidden || overflow == .Scroll || overflow == .Clip
}

func isVisibleToHitTesting(_ style: RenderStyleWrapper, _ request: HitTestRequestWrapper) -> Bool {
  return (request.userTriggered() ? style.usedVisibility() : style.visibility()) == .Visible
}

// The grid track sizes below are copied out of the C++ style: the style can replace them while
// a render grid still holds what it read (see fontCascade()).
private func convertGridLength(_ raw: GridLengthRaw) -> GridLength {
  if raw.isFlex {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }
  return GridLength(length: Length(p: raw.length!))
}

private func convertGridTrackSizes(_ vector: UnsafeRawPointer) -> [GridTrackSize] {
  let count = wk_interop.GridTrackSizeVector_size(vector)
  var result: [GridTrackSize] = []
  result.reserveCapacity(Int(count))
  for index in 0..<count {
    let raw = wk_interop.GridTrackSizeVector_at(vector, index)
    switch raw.type {
    case 1:
      result.append(
        GridTrackSize(
          minTrackBreadth: convertGridLength(raw.minTrackBreadth),
          maxTrackBreadth: convertGridLength(raw.maxTrackBreadth)))
    case 2:
      result.append(
        GridTrackSize(
          length: convertGridLength(raw.fitContentTrackBreadth),
          trackSizeType: .FitContentTrackSizing))
    default:
      result.append(GridTrackSize(length: convertGridLength(raw.minTrackBreadth)))
    }
  }
  return result
}

private func convertGridPosition(_ raw: GridPositionRaw) -> GridPosition {
  let types: [GridPositionType] = [
    .AutoPosition, .ExplicitPosition, .SpanPosition, .NamedGridAreaPosition,
  ]
  return GridPosition(type: types[Int(raw.type)], integerPosition: raw.integerPosition)
}
