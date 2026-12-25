/*
 * Copyright (C) 2000 Lars Knoll (knoll@kde.org)
 *           (C) 2000 Antti Koivisto (koivisto@kde.org)
 *           (C) 2000 Dirk Mueller (mueller@kde.org)
 * Copyright (C) 2003-2023 Apple Inc. All rights reserved.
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

class StyleRareInheritedData {
  func copy() -> StyleRareInheritedData {
    let c = StyleRareInheritedData()
    c.indent = indent
    c.nbspMode = nbspMode
    c.lineBreak = lineBreak
    c.lineSnap = lineSnap
    c.lineAlign = lineAlign
    c.hyphens = hyphens
    c.textEmphasisPosition = textEmphasisPosition
    c.textIndentLine = textIndentLine
    c.textIndentType = textIndentType
    c.textAlignLast = textAlignLast
    c.rubyPosition = rubyPosition
    c.rubyAlign = rubyAlign
    c.rubyOverhang = rubyOverhang
    c.tabSize = tabSize
    c.wordBreak = wordBreak
    c.overflowWrap = overflowWrap
    c.hyphenationLimitLines = hyphenationLimitLines
    c.textStrokeWidth = textStrokeWidth
    c.usedZoom = usedZoom
    c.miterLimit = miterLimit
    c.widows = widows
    c.orphans = orphans
    c.hasAutoWidows = hasAutoWidows
    c.hasAutoOrphans = hasAutoOrphans
    c.textSecurity = textSecurity
    c.userModify = userModify
    c.userSelect = userSelect
    c.textCombine = textCombine
    c.textEmphasisFill = textEmphasisFill
    c.textOrientation = textOrientation
    c.textUnderlinePosition = textUnderlinePosition
    c.lineBoxContain = lineBoxContain
    c.imageRendering = imageRendering
    c.textJustify = textJustify
    c.textDecorationSkipInk = textDecorationSkipInk
    c.textZoom = textZoom
    c.hangingPunctuation = hangingPunctuation
    c.paintOrder = paintOrder
    c.capStyle = capStyle
    c.joinStyle = joinStyle
    c.hasSetStrokeWidth = hasSetStrokeWidth
    c.hasSetStrokeColor = hasSetStrokeColor
    c.mathStyle = mathStyle
    c.hasAutoCaretColor = hasAutoCaretColor
    c.hasVisitedLinkAutoCaretColor = hasVisitedLinkAutoCaretColor
    c.hasAutoAccentColor = hasAutoAccentColor
    c.effectiveInert = effectiveInert
    c.isInSubtreeWithBlendMode = isInSubtreeWithBlendMode
    c.isInVisibilityAdjustmentSubtree = isInVisibilityAdjustmentSubtree
    c.usedContentVisibility = usedContentVisibility
    c.eventListenerRegionTypes = eventListenerRegionTypes
    c.hyphenationLimitBefore = hyphenationLimitBefore
    c.hyphenationLimitAfter = hyphenationLimitAfter
    c.strokeWidth = strokeWidth
    c.textStrokeColor = textStrokeColor
    c.textFillColor = textFillColor
    c.textEmphasisColor = textEmphasisColor
    c.visitedLinkTextStrokeColor = visitedLinkTextStrokeColor
    c.visitedLinkTextFillColor = visitedLinkTextFillColor
    c.visitedLinkTextEmphasisColor = visitedLinkTextEmphasisColor
    c.caretColor = caretColor
    c.visitedLinkCaretColor = visitedLinkCaretColor
    c.accentColor = accentColor
    c.strokeColor = strokeColor
    c.visitedLinkStrokeColor = visitedLinkStrokeColor
    return c
  }

  var indent = Length(type: .Fixed)
  var nbspMode: NBSPMode = .Normal
  var lineBreak: LineBreak = .Auto
  var lineSnap: LineSnap = .None
  var lineAlign: LineAlign = .None
  var hyphens: Hyphens = .Manual
  var textEmphasisPosition: TextEmphasisPosition = [.Over, .Right]
  var textIndentLine: TextIndentLine = .FirstLine
  var textIndentType: TextIndentType = .Normal
  var textAlignLast: TextAlignLast = .Auto
  var rubyPosition: RubyPosition = .Over
  var rubyAlign: RubyAlign = .SpaceAround
  var rubyOverhang: RubyOverhang = .Auto
  var tabSize: TabSizeWrapper = TabSizeWrapper(numOrLength: 0, isSpaces: .LengthValueType)
  var wordBreak: WordBreak = .Normal
  var overflowWrap: OverflowWrap = .Normal
  var hyphenationLimitLines: Int16 = -1

  // Fields RenderStyle copies from C++, in the C++ order.
  var textStrokeWidth: Float32 = 0.0
  var usedZoom: Float32 = 1.0
  var miterLimit: Float32 = defaultMiterLimit
  var widows: UInt16 = 2
  var orphans: UInt16 = 2
  var hasAutoWidows = true
  var hasAutoOrphans = true
  var textSecurity: TextSecurity = .None
  var userModify: UserModify = .ReadOnly
  var userSelect: UserSelect = .Text
  var textCombine: TextCombine = .None
  var textEmphasisFill: TextEmphasisFill = .Filled
  var textOrientation: TextOrientation = .Mixed
  var textUnderlinePosition: TextUnderlinePosition = []
  var lineBoxContain: LineBoxContain = [.Block, .Inline, .Replaced]
  var imageRendering: ImageRendering = .Auto
  var textJustify: TextJustify = .Auto
  var textDecorationSkipInk: TextDecorationSkipInk = .Auto
  var textZoom: TextZoom = .Normal
  var hangingPunctuation: HangingPunctuation = []
  var paintOrder: PaintOrder = .Normal
  var capStyle: LineCap = .Butt
  var joinStyle: LineJoin = .Miter
  var hasSetStrokeWidth = false
  var hasSetStrokeColor = false
  var mathStyle: MathStyle = .Normal
  var hasAutoCaretColor = true
  var hasVisitedLinkAutoCaretColor = true
  var hasAutoAccentColor = true
  var effectiveInert = false
  var isInSubtreeWithBlendMode = false
  var isInVisibilityAdjustmentSubtree = false
  var usedContentVisibility: ContentVisibility = .Visible
  var eventListenerRegionTypes: EventListenerRegionType = []
  var hyphenationLimitBefore: Int16 = -1
  var hyphenationLimitAfter: Int16 = -1
  var strokeWidth = Length(value: Int32(1), type: .Fixed)
  var textStrokeColor = StyleColorWrapper()
  var textFillColor = StyleColorWrapper()
  var textEmphasisColor = StyleColorWrapper()
  var visitedLinkTextStrokeColor = StyleColorWrapper()
  var visitedLinkTextFillColor = StyleColorWrapper()
  var visitedLinkTextEmphasisColor = StyleColorWrapper()
  var caretColor = StyleColorWrapper()
  var visitedLinkCaretColor = StyleColorWrapper()
  var accentColor = StyleColorWrapper()
  var strokeColor = StyleColorWrapper(ColorWrapper.transparentBlack)
  var visitedLinkStrokeColor = StyleColorWrapper()
}
