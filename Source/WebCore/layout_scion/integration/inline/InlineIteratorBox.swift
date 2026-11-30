/*
 * Copyright (C) 2019-2021 Apple Inc. All rights reserved.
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

extension InlineIterator {

  class Box {
    enum PathVariant {
      case modern(BoxModernPath)
      case legacy(BoxLegacyPath)

      static func == (this: PathVariant, other: PathVariant) -> Bool {
        switch this {
        case .modern(let thisPath):
          switch other {
          case .modern(let otherPath):
            return thisPath == otherPath
          case .legacy:
            // std::variant's operator== is false for different alternatives.
            return false
          }
        case .legacy(let thisPath):
          switch other {
          case .modern:
            return false
          case .legacy(let otherPath):
            return thisPath == otherPath
          }
        }
      }
    }

    enum Kind {
      case Default
      case Inline
      case Text
    }

    init(_ path: PathVariant) {
      switch path {
      case .modern(let path):
        m_pathVariant = .modern(path.deepCopy() as! BoxModernPath)
      case .legacy(let path):
        m_pathVariant = .legacy(path.deepCopy() as! BoxLegacyPath)
      }
    }

    func isText() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.isText()
      case .legacy(let path):
        return path.isText()
      }
    }

    func isSVGText() -> Bool {
      return isText() && renderer().isRenderSVGInlineText()
    }

    func isRootInlineBox() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.isRootInlineBox()
      case .legacy(let path):
        return path.isRootInlineBox()
      }
    }

    func isLineBreak() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.isLineBreak()
      case .legacy(let path):
        return path.isLineBreak()
      }
    }

    func visualRect() -> FloatRectWrapper {
      var rect = visualRectIgnoringBlockDirection()
      formattingContextRoot().flipForWritingMode(rect: &rect)
      return rect
    }

    func visualRectIgnoringBlockDirection() -> FloatRectWrapper {
      switch m_pathVariant {
      case .modern(let path):
        return path.visualRectIgnoringBlockDirection()
      case .legacy(let path):
        return path.visualRectIgnoringBlockDirection()
      }
    }

    // Visual in inline direction, logical for writing mode.
    private func logicalRectIgnoringInlineDirection() -> FloatRectWrapper {
      let rect = visualRectIgnoringBlockDirection()
      return isHorizontal() ? rect : rect.transposedRect()
    }

    func logicalTop() -> Float32 { return logicalRectIgnoringInlineDirection().y() }

    func logicalBottom() -> Float32 { return logicalRectIgnoringInlineDirection().maxY() }

    func logicalHeight() -> Float32 { return logicalRectIgnoringInlineDirection().height() }

    func logicalWidth() -> Float32 { return logicalRectIgnoringInlineDirection().width() }

    // Return visual left/right coords in inline direction (they are still considered logical values as there's no flip for writing mode).
    func logicalLeftIgnoringInlineDirection() -> Float32 {
      return logicalRectIgnoringInlineDirection().x()
    }

    func logicalRightIgnoringInlineDirection() -> Float32 {
      return logicalRectIgnoringInlineDirection().maxX()
    }

    func isHorizontal() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.isHorizontal()
      case .legacy(let path):
        return path.isHorizontal()
      }
    }

    func minimumCaretOffset() -> UInt32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.minimumCaretOffset()
      case .legacy(let path):
        return path.minimumCaretOffset()
      }
    }

    func maximumCaretOffset() -> UInt32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.maximumCaretOffset()
      case .legacy(let path):
        return path.maximumCaretOffset()
      }
    }

    func leftmostCaretOffset() -> UInt32 {
      return isLeftToRightDirection() ? minimumCaretOffset() : maximumCaretOffset()
    }

    func rightmostCaretOffset() -> UInt32 {
      return isLeftToRightDirection() ? maximumCaretOffset() : minimumCaretOffset()
    }

    func bidiLevel() -> UInt8 {
      switch m_pathVariant {
      case .modern(let path):
        return path.bidiLevel()
      case .legacy(let path):
        return path.bidiLevel()
      }
    }

    func direction() -> TextDirection { return bidiLevel() % 2 != 0 ? .RTL : .LTR }

    func isLeftToRightDirection() -> Bool { return direction() == .LTR }

    func hasRenderer() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.hasRenderer()
      case .legacy(let path):
        return path.hasRenderer()
      }
    }

    func renderer() -> RenderObjectWrapper {
      switch m_pathVariant {
      case .modern(let path):
        return path.renderer()
      case .legacy(let path):
        return path.renderer()
      }
    }

    private func formattingContextRoot() -> RenderBlockFlowWrapper {
      switch m_pathVariant {
      case .modern(let path):
        return path.formattingContextRoot()
      case .legacy(let path):
        return path.formattingContextRoot()
      }
    }

    func style() -> RenderStyleWrapper {
      switch m_pathVariant {
      case .modern(let path):
        return path.style()
      case .legacy(let path):
        return path.style()
      }
    }

    // FIXME: Remove. For intermediate porting steps only.
    func legacyInlineBox() -> LegacyInlineBox? {
      switch m_pathVariant {
      case .modern:
        return nil
      case .legacy(let path):
        return path.legacyInlineBox()
      }
    }

    func nextOnLine() -> LeafBoxIterator { return LeafBoxIterator(self).traverseNextOnLine() }

    func previousOnLine() -> LeafBoxIterator {
      return LeafBoxIterator(self).traversePreviousOnLine()
    }

    func nextOnLineIgnoringLineBreak() -> LeafBoxIterator {
      return LeafBoxIterator(self).traverseNextOnLineIgnoringLineBreak()
    }

    func previousOnLineIgnoringLineBreak() -> LeafBoxIterator {
      return LeafBoxIterator(self).traversePreviousOnLineIgnoringLineBreak()
    }

    func parentInlineBox() -> InlineBoxIterator {
      switch m_pathVariant {
      case .modern(let path):
        return InlineBoxIterator(pathVariant: .modern(path.parentInlineBox()))
      case .legacy(let path):
        return InlineBoxIterator(pathVariant: .legacy(path.parentInlineBox()))
      }
    }

    func lineBox() -> LineBoxIterator {
      switch m_pathVariant {
      case .modern(let path):
        return LineBoxIterator(
          .modern(
            LineBoxIteratorModernPath(
              inlineContent: path.inlineContent(), lineIndex: UInt64(path.box().lineIndex))))
      case .legacy(let path):
        return LineBoxIterator(.legacy(LineBoxIteratorLegacyPath(path.rootInlineBox())))
      }
    }

    func modernPath() -> BoxModernPath {
      guard case .modern(let path) = m_pathVariant else { fatalError("Expected modern path") }
      return path
    }

    func deepCopy() -> Box { return Box(m_pathVariant) }

    let m_pathVariant: PathVariant
  }

  class BoxIterator: Equatable {
    init() { m_box = Box(.legacy(BoxLegacyPath(nil))) }

    init(_ pathVariant: Box.PathVariant, kind: Box.Kind) {
      switch kind {
      case .Default:
        m_box = Box(pathVariant)
      case .Inline:
        m_box = InlineBox(pathVariant)
      case .Text:
        m_box = TextBox(pathVariant)
      }
    }

    init(_ run: Box) { m_box = run.deepCopy() }

    func bool() -> Bool { return !atEnd() }

    static func == (this: BoxIterator, other: BoxIterator) -> Bool {
      if this.atEnd() && other.atEnd() {
        return true
      }
      return this.m_box.m_pathVariant == other.m_box.m_pathVariant
    }

    func get() -> Box { return m_box }

    func atEnd() -> Bool {
      switch m_box.m_pathVariant {
      case .modern(let path):
        return path.atEnd()
      case .legacy(let path):
        return path.atEnd()
      }
    }

    let m_box: Box
  }

  class LeafBoxIterator: BoxIterator {
    @discardableResult
    func traverseNextOnLine() -> LeafBoxIterator {
      switch m_box.m_pathVariant {
      case .modern(let path):
        path.traverseNextOnLine()
      case .legacy(let path):
        path.traverseNextOnLine()
      }
      return self
    }

    @discardableResult
    func traversePreviousOnLine() -> LeafBoxIterator {
      switch m_box.m_pathVariant {
      case .modern(let path):
        path.traversePreviousOnLine()
      case .legacy(let path):
        path.traversePreviousOnLine()
      }
      return self
    }

    @discardableResult
    func traverseNextOnLineIgnoringLineBreak() -> LeafBoxIterator {
      repeat {
        traverseNextOnLine()
      } while !atEnd() && m_box.isLineBreak()
      return self
    }

    @discardableResult
    func traversePreviousOnLineIgnoringLineBreak() -> LeafBoxIterator {
      repeat {
        traversePreviousOnLine()
      } while !atEnd() && m_box.isLineBreak()
      return self
    }
  }

  class BoxRangeTextBoxIterator: Sequence {
    init(_ begin: TextBoxIterator) {
      self.begin = begin
    }

    func makeIterator() -> TextBoxIterator { return begin }

    private let begin: TextBoxIterator
  }

  class BoxRangeSVGTextBoxIterator: Sequence {
    init(_ begin: SVGTextBoxIterator) {
      self.begin = begin
    }

    func makeIterator() -> SVGTextBoxIterator { return begin }

    private let begin: SVGTextBoxIterator
  }

  static func boxFor(_ renderer: RenderLineBreakWrapper) -> LeafBoxIterator {
    if let lineLayout = LayoutIntegration.LineLayout.containing(renderer: renderer) {
      return lineLayout.boxFor(renderer)
    }
    return LeafBoxIterator()
  }

  static func boxFor(_ renderer: RenderBoxWrapper) -> LeafBoxIterator {
    if let lineLayout = LayoutIntegration.LineLayout.containing(renderer: renderer) {
      return lineLayout.boxFor(renderer)
    }
    return LeafBoxIterator()
  }

  static func boxFor(_ content: LayoutIntegration.InlineContent, _ boxIndex: UInt64)
    -> LeafBoxIterator
  {
    return LeafBoxIterator(
      .modern(BoxModernPath(inlineContent: content, startIndex: boxIndex)), kind: .Default)
  }

}

// Generated by Tools/Scripts/scion-translate.
extension InlineIterator.Box {
  func selectionState() -> RenderObjectWrapper.HighlightState {
    if !hasRenderer() {
      return .None
    }
    if let text = (self.isText() ? InlineIterator.TextBox(self.m_pathVariant) : nil) {
      let renderer = text.renderer()
      return renderer.view().selection().highlightStateForTextBox(
        renderer: renderer, textBoxRange: text.selectableRange())
    }
    return self.renderer().selectionState()
  }

}
