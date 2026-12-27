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

  class TextBox: Box {
    override init(_ path: PathVariant) { super.init(path) }

    func hasHyphen() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.hasHyphen()
      case .legacy(let path):
        return path.hasHyphen()
      }
    }

    func originalText() -> StringWrapperView {
      switch m_pathVariant {
      case .modern(let path):
        return path.originalText()
      case .legacy(let path):
        return path.originalText()
      }
    }

    func start() -> UInt32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.start()
      case .legacy(let path):
        return path.start()
      }
    }

    func end() -> UInt32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.end()
      case .legacy(let path):
        return path.end()
      }
    }

    func length() -> UInt32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.length()
      case .legacy(let path):
        return path.length()
      }
    }

    func selectableRange() -> TextBoxSelectableRange {
      switch m_pathVariant {
      case .modern(let path):
        return path.selectableRange()
      case .legacy(let path):
        return path.selectableRange()
      }
    }

    func fontCascade() -> FontCascadeWrapper {
      if let renderer = renderer() as? RenderCombineTextWrapper, renderer.isCombined() {
        return renderer.textCombineFont()
      }

      return style().fontCascade()
    }

    func textRun(mode: TextRunMode = .Painting) -> TextRunWrapper {
      switch m_pathVariant {
      case .modern(let path):
        return path.textRun()
      case .legacy(let path):
        return path.textRun()
      }
    }

    override func renderer() -> RenderTextWrapper { return super.renderer() as! RenderTextWrapper }

    // FIXME: Remove. For intermediate porting steps only.
    func legacyInlineBoxForTextBox() -> LegacyInlineTextBox? {
      return super.legacyInlineBox() as! LegacyInlineTextBox?
    }

    // This returns the next text box generated for the same RenderText/Layout::InlineTextBox.
    func nextTextBox() -> TextBoxIterator {
      return TextBoxIterator(self).traverseNextTextBox() as! TextBoxIterator
    }

    override func deepCopy() -> TextBox {
      switch m_pathVariant {
      case .modern(let path):
        return TextBox(.modern(path.deepCopy() as! BoxModernPath))
      case .legacy(let path):
        return TextBox(.legacy(path.deepCopy() as! BoxLegacyPath))
      }
    }
  }

  class TextBoxIteratorImpl: LeafBoxIterator {
    override init() { super.init() }

    override init(_ box: Box) { super.init(box) }

    // Upstream downcasts leaf iterators to text ones, here only the box knows that it is text.
    convenience init(textBox: Box) {
      assert(textBox.isText())
      switch textBox.m_pathVariant {
      case .modern(let path):
        self.init(pathVariant: path.deepCopy())
      case .legacy(let path):
        self.init(pathVariant: path.deepCopy())
      }
    }

    init(pathVariant: BoxPath) {
      if let modernPath = pathVariant as? BoxModernPath {
        super.init(.modern(modernPath), kind: .Text)
      } else {
        super.init(.legacy(pathVariant as! BoxLegacyPath), kind: .Text)
      }
    }

    @discardableResult
    static prefix func ++ (this: TextBoxIteratorImpl) -> TextBoxIteratorImpl {
      return this.traverseNextTextBox()
    }

    override func get() -> TextBox { return m_box as! TextBox }

    func next() -> TextBox? {
      if atEnd() { return nil }
      let value = get().deepCopy()
      ++self
      return value
    }

    // This traverses to the next text box generated for the same RenderText/Layout::InlineTextBox.
    @discardableResult
    func traverseNextTextBox() -> TextBoxIteratorImpl {
      switch m_box.m_pathVariant {
      case .modern(let path):
        path.traverseNextTextBox()
      case .legacy(let path):
        path.traverseNextTextBox()
      }
      return self
    }
  }

  class TextBoxIterator: TextBoxIteratorImpl, IteratorProtocol {}

  static func firstTextBoxFor(_ text: RenderTextWrapper) -> TextBoxIterator {
    if let lineLayout = LayoutIntegration.LineLayout.containing(renderer: text) {
      return lineLayout.textBoxesFor(text)
    }

    return TextBoxIterator(pathVariant: BoxLegacyPath(text.firstLegacyTextBox()))
  }

  static func textBoxFor(_ content: LayoutIntegration.InlineContent, _ boxIndex: UInt64)
    -> TextBoxIterator
  {
    assert(content.displayContent.boxes[Int(boxIndex)].isTextOrSoftLineBreak())
    return TextBoxIterator(pathVariant: BoxModernPath(inlineContent: content, startIndex: boxIndex))
  }

  static func textBoxesFor(_ text: RenderTextWrapper) -> BoxRangeTextBoxIterator {
    return BoxRangeTextBoxIterator(firstTextBoxFor(text))
  }
}
