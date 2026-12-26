/*
 * Copyright (C) 2020 Apple Inc. All rights reserved.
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

class InlineIterator {
  struct LineBox {
    enum PathVariant {
      case modern(LineBoxIteratorModernPath)
      case legacy(LineBoxIteratorLegacyPath)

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

    init(path: PathVariant) { m_pathVariant = path }

    func deepCopy() -> LineBox {
      switch m_pathVariant {
      case .modern(let path):
        return LineBox(path: .modern(path.deepCopy()))
      case .legacy(let path):
        return LineBox(path: .legacy(path.deepCopy()))
      }
    }

    func logicalTop() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.logicalTop()
      case .legacy(let path):
        return path.logicalTop()
      }
    }

    func logicalBottom() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.logicalBottom()
      case .legacy(let path):
        return path.logicalBottom()
      }
    }

    func logicalHeight() -> Float32 { return logicalBottom() - logicalTop() }

    func contentLogicalTop() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.contentLogicalTop()
      case .legacy(let path):
        return path.contentLogicalTop()
      }
    }

    func contentLogicalBottom() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.contentLogicalBottom()
      case .legacy(let path):
        return path.contentLogicalBottom()
      }
    }

    func contentLogicalLeft() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.contentLogicalLeft()
      case .legacy(let path):
        return path.contentLogicalLeft()
      }
    }

    func contentLogicalRight() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.contentLogicalRight()
      case .legacy(let path):
        return path.contentLogicalRight()
      }
    }

    func contentLogicalWidth() -> Float32 { return contentLogicalRight() - contentLogicalLeft() }

    func contentLogicalHeight() -> Float32 { return contentLogicalBottom() - contentLogicalTop() }

    func contentLogicalTopAdjustedForPrecedingLineBox() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.contentLogicalTopAdjustedForPrecedingLineBox()
      case .legacy(let path):
        return path.contentLogicalTopAdjustedForPrecedingLineBox()
      }
    }

    func contentLogicalBottomAdjustedForFollowingLineBox() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.contentLogicalBottomAdjustedForFollowingLineBox()
      case .legacy(let path):
        return path.contentLogicalBottomAdjustedForFollowingLineBox()
      }
    }

    func inkOverflowLogicalTop() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.inkOverflowLogicalTop()
      case .legacy(let path):
        return path.inkOverflowLogicalTop()
      }
    }

    func inkOverflowLogicalBottom() -> Float32 {
      switch m_pathVariant {
      case .modern(let path):
        return path.inkOverflowLogicalBottom()
      case .legacy(let path):
        return path.inkOverflowLogicalBottom()
      }
    }

    func isHorizontal() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.isHorizontal()
      case .legacy(let path):
        return path.isHorizontal()
      }
    }

    func style() -> RenderStyleWrapper {
      return isFirst() ? formattingContextRoot().firstLineStyle() : formattingContextRoot().style()
    }

    func hasEllipsis() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.hasEllipsis()
      case .legacy(let path):
        return path.hasEllipsis()
      }
    }

    enum AdjustedForSelection {
      case No
      case Yes
    }

    func ellipsisVisualRect(adjustedForSelection: AdjustedForSelection = .No) -> FloatRectWrapper {
      assert(hasEllipsis())

      var visualRect: FloatRectWrapper
      switch m_pathVariant {
      case .modern(let path):
        visualRect = path.ellipsisVisualRectIgnoringBlockDirection()
      case .legacy(let path):
        visualRect = path.ellipsisVisualRectIgnoringBlockDirection()
      }

      // FIXME: Add pixel snapping here.
      if adjustedForSelection == .No {
        formattingContextRoot().flipForWritingMode(rect: &visualRect)
        return visualRect
      }
      let selectionTop = formattingContextRoot().adjustEnclosingTopForPrecedingBlock(
        top: LayoutUnit(value: contentLogicalTopAdjustedForPrecedingLineBox()))
      let selectionBottom = contentLogicalBottomAdjustedForFollowingLineBox()

      visualRect.setY(y: selectionTop.toFloat())
      visualRect.setHeight(height: selectionBottom - selectionTop.toFloat())
      formattingContextRoot().flipForWritingMode(rect: &visualRect)
      return visualRect
    }

    func ellipsisText() -> TextRunWrapper {
      assert(hasEllipsis())

      switch m_pathVariant {
      case .modern(let path):
        return path.ellipsisText()
      case .legacy(let path):
        return path.ellipsisText()
      }
    }

    func ellipsisSelectionState() -> RenderObjectWrapper.HighlightState {
      let lastLeafBox = self.lastLeafBox()
      if !lastLeafBox.bool() {
        return .None
      }

      let leafBox = lastLeafBox.get()
      guard let text = (leafBox.isText() ? InlineIterator.TextBox(leafBox.m_pathVariant) : nil),
        text.selectionState() != .None
      else {
        return .None
      }

      let selectionRange = text.selectableRange()
      guard let truncation = selectionRange.truncation else {
        return .None
      }

      let (selectionStart, selectionEnd) = formattingContextRoot().view().selection()
        .rangeForTextBox(renderer: text.renderer(), textBoxRange: selectionRange)
      return selectionStart <= truncation && selectionEnd >= truncation ? .Inside : .None
    }

    func formattingContextRoot() -> RenderBlockFlowWrapper {
      switch m_pathVariant {
      case .modern(let path):
        return path.formattingContextRoot()
      case .legacy(let path):
        return path.formattingContextRoot()
      }
    }

    func containingFragment() -> RenderFragmentContainerWrapper? {
      // TODO(asuhan): implement this
      fatalError("Not implemented")
    }

    func isFirst() -> Bool { return !previous().bool() }

    func isFirstAfterPageBreak() -> Bool {
      switch m_pathVariant {
      case .modern(let path):
        return path.isFirstAfterPageBreak()
      case .legacy(let path):
        return path.isFirstAfterPageBreak()
      }
    }

    func firstLeafBox() -> LeafBoxIterator {
      switch m_pathVariant {
      case .modern(let path):
        return LeafBoxIterator(.modern(path.firstLeafBox()), kind: .Default)
      case .legacy(let path):
        return LeafBoxIterator(.legacy(path.firstLeafBox()), kind: .Default)
      }
    }

    func lastLeafBox() -> LeafBoxIterator {
      switch m_pathVariant {
      case .modern(let path):
        return LeafBoxIterator(.modern(path.lastLeafBox()), kind: .Default)
      case .legacy(let path):
        return LeafBoxIterator(.legacy(path.lastLeafBox()), kind: .Default)
      }
    }

    func next() -> LineBoxIterator {
      return LineBoxIterator(self).traverseNext()
    }

    func previous() -> LineBoxIterator {
      return LineBoxIterator(self).traversePrevious()
    }

    func lineIndex() -> UInt64 {
      switch m_pathVariant {
      case .modern(let path):
        return path.lineIndex()
      case .legacy(let path):
        return path.lineIndex()
      }
    }

    let m_pathVariant: PathVariant
  }

  class LineBoxIterator: IteratorProtocol, Equatable {
    static func == (this: LineBoxIterator, other: LineBoxIterator) -> Bool {
      return this.m_lineBox.m_pathVariant == other.m_lineBox.m_pathVariant
    }

    init() { m_lineBox = LineBox(path: .legacy(LineBoxIteratorLegacyPath(nil))) }

    init(_ pathVariant: LineBox.PathVariant) { m_lineBox = LineBox(path: pathVariant) }

    // As BoxIterator does: the path is a class, so an iterator built from a line box must not
    // move the line box it came from, as next() and previous() otherwise would.
    init(_ lineBox: LineBox) { m_lineBox = lineBox.deepCopy() }

    @discardableResult
    func traverseNext() -> LineBoxIterator {
      switch m_lineBox.m_pathVariant {
      case .modern(let path):
        path.traverseNext()
      case .legacy(let path):
        path.traverseNext()
      }
      return self
    }

    func traversePrevious() -> LineBoxIterator {
      switch m_lineBox.m_pathVariant {
      case .modern(let path):
        path.traversePrevious()
      case .legacy(let path):
        path.traversePrevious()
      }
      return self
    }

    func next() -> LineBox? {
      let current = get()
      traverseNext()
      return current
    }

    func bool() -> Bool { return !atEnd() }

    func get() -> LineBox { return m_lineBox }

    private func atEnd() -> Bool {
      switch m_lineBox.m_pathVariant {
      case .modern(let path):
        path.atEnd()
      case .legacy(let path):
        path.atEnd()
      }
    }

    private let m_lineBox: LineBox
  }

  static func firstLineBoxFor(flow: RenderBlockFlowWrapper) -> LineBoxIterator {
    if let lineLayout = flow.inlineLayout() {
      return lineLayout.firstLineBox()
    }

    return LineBoxIterator(.legacy(LineBoxIteratorLegacyPath(flow.legacyRootBox())))
  }

  static func lastLineBoxFor(flow: RenderBlockFlowWrapper) -> LineBoxIterator {
    if let lineLayout = flow.inlineLayout() {
      return lineLayout.lastLineBox()
    }

    return LineBoxIterator(.legacy(LineBoxIteratorLegacyPath(flow.legacyRootBox())))
  }

  static func lineBoxFor(inlineContent: LayoutIntegration.InlineContent, lineIndex: UInt64)
    -> LineBoxIterator
  {
    return LineBoxIterator(
      .modern(LineBoxIteratorModernPath(inlineContent: inlineContent, lineIndex: lineIndex)))
  }

  static func closestBoxForHorizontalPosition(
    _ lineBox: LineBox, _ horizontalPosition: Float32, _ editableOnly: Bool = false
  ) -> LeafBoxIterator {
    let isEditable = { (box: LeafBoxIterator) in
      return box.bool() && (box.get().renderer().node()?.hasEditableStyle() ?? false)
    }

    var firstBox = lineBox.firstLeafBox()
    var lastBox = lineBox.lastLeafBox()

    if firstBox != lastBox {
      if firstBox.get().isLineBreak() {
        firstBox = firstBox.get().nextOnLineIgnoringLineBreak()
      } else if lastBox.get().isLineBreak() {
        lastBox = lastBox.get().previousOnLineIgnoringLineBreak()
      }
    }

    if firstBox == lastBox && (!editableOnly || isEditable(firstBox)) {
      return firstBox
    }

    if firstBox.bool() && horizontalPosition <= firstBox.get().logicalLeftIgnoringInlineDirection()
      && !firstBox.get().renderer().isRenderListMarker() && (!editableOnly || isEditable(firstBox))
    {
      return firstBox
    }

    if lastBox.bool() && horizontalPosition >= lastBox.get().logicalRightIgnoringInlineDirection()
      && !lastBox.get().renderer().isRenderListMarker() && (!editableOnly || isEditable(lastBox))
    {
      return lastBox
    }

    var closestBox = lastBox
    var box = firstBox
    while box.bool() {
      if !box.get().renderer().isRenderListMarker() && (!editableOnly || isEditable(box)) {
        if horizontalPosition < box.get().logicalRightIgnoringInlineDirection() {
          return box
        }
        closestBox = LeafBoxIterator(box.get())
      }
      box = box.traverseNextOnLineIgnoringLineBreak()
    }

    return closestBox
  }

  static func previousLineBoxContentBottomOrBorderAndPadding(_ lineBox: LineBox) -> Float32 {
    return lineBox.isFirst()
      ? lineBox.formattingContextRoot().borderAndPaddingBefore().toFloat()
      : lineBox.contentLogicalTopAdjustedForPrecedingLineBox()
  }

  static func contentStartInBlockDirection(_ lineBox: LineBox) -> Float32 {
    if !lineBox.formattingContextRoot().style().isFlippedBlocksWritingMode() {
      return max(
        lineBox.contentLogicalTop(), previousLineBoxContentBottomOrBorderAndPadding(lineBox))
    }
    return min(
      lineBox.contentLogicalBottom(), lineBox.contentLogicalBottomAdjustedForFollowingLineBox())
  }
}
