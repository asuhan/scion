/*
 * Copyright (C) 1997 Martin Jones (mjones@kde.org)
 *           (C) 1997 Torben Weis (weis@kde.org)
 *           (C) 1998 Waldo Bastian (bastian@kde.org)
 *           (C) 1999 Lars Knoll (knoll@kde.org)
 *           (C) 1999 Antti Koivisto (koivisto@kde.org)
 * Copyright (C) 2003, 2004, 2005, 2006, 2009 Apple Inc. All rights reserved.
 * Copyright (C) 2008 Nokia Corporation and/or its subsidiary(-ies)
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
 */

final class RenderTableColWrapper: RenderBoxWrapper {
  override func renderName() -> String { return "RenderTableCol" }

  init(element: ElementWrapper, style: RenderStyleWrapper) {
    super.init(.TableCol, element, style)
    // init RenderObject attributes
    setInline(true)  // our object is not Inline
    updateFromElement()
    assert(isRenderTableCol())
  }

  init(document: Document, style: RenderStyleWrapper) {
    super.init(.TableCol, document, style)
    setInline(true)
    assert(isRenderTableCol())
  }

  // TODO(asuhan): remove
  func setWk(_ wk: UnsafeMutableRawPointer) { self.wk = wk }

  override func imageChanged(_ image: UnsafeRawPointer?, _ rect: IntRect? = nil) {
    assert(isNativeImpl())
    // FIXME: Repaint only the rect the image paints in.
    if parent() == nil {
      return
    }
    repaint()
  }

  override func getWk() -> UnsafeMutableRawPointer { return wk! }

  private var wk: UnsafeMutableRawPointer? = nil

  func clearPreferredLogicalWidthsDirtyBits() {
    setPreferredLogicalWidthsDirty(shouldBeDirty: false)

    for child: RenderObjectWrapper in childrenOfType(parent: self) {
      child.setPreferredLogicalWidthsDirty(shouldBeDirty: false)
    }
  }

  func isTableColumnGroupWithColumnChildren() -> Bool {
    assert(isNativeImpl())
    return firstChild() != nil
  }

  func isTableColumn() -> Bool {
    assert(isNativeImpl())
    return style().display() == .TableColumn
  }

  func isTableColumnGroup() -> Bool {
    assert(isNativeImpl())
    return style().display() == .TableColumnGroup
  }

  func enclosingColumnGroup() -> RenderTableColWrapper? {
    guard let parentColumnGroup = parent() as? RenderTableColWrapper else { return nil }

    assert(parentColumnGroup.isTableColumnGroup())
    assert(isTableColumn())
    return parentColumnGroup
  }

  func enclosingColumnGroupIfAdjacentBefore() -> RenderTableColWrapper? {
    assert(isNativeImpl())
    if previousSibling() != nil {
      return nil
    }
    return enclosingColumnGroup()
  }

  func enclosingColumnGroupIfAdjacentAfter() -> RenderTableColWrapper? {
    assert(isNativeImpl())
    if nextSibling() != nil {
      return nil
    }
    return enclosingColumnGroup()
  }

  // Returns the next column or column-group.
  func nextColumn() -> RenderTableColWrapper? {
    // If |this| is a column-group, the next column is the colgroup's first child column.
    if let firstChild = firstChild() {
      return firstChild as! RenderTableColWrapper?
    }

    // Otherwise it's the next column along.
    var next = nextSibling()

    // Failing that, the child is the last column in a column-group, so the next column is the next column/column-group after its column-group.
    if next == nil && parent() is RenderTableColWrapper {
      next = parent()!.nextSibling()
    }

    while next != nil {
      if let column = next as? RenderTableColWrapper {
        return column
      }
      next = next!.nextSibling()
    }

    return nil
  }

  func borderAdjoiningCellStartBorder() -> BorderValue {
    assert(isNativeImpl())
    return style().borderStart(styleForFlow: table()!.style())
  }

  func borderAdjoiningCellEndBorder() -> BorderValue {
    assert(isNativeImpl())
    return style().borderEnd(styleForFlow: table()!.style())
  }

  func borderAdjoiningCellBefore(cell: RenderTableCellWrapper) -> BorderValue {
    assert(isNativeImpl())
    assert(
      CPtrToInt(table()!.colElement(col: cell.col() + cell.colSpan())?.id()) == CPtrToInt(id()))
    return style().borderStart(styleForFlow: table()!.style())
  }

  func borderAdjoiningCellAfter(cell: RenderTableCellWrapper) -> BorderValue {
    assert(isNativeImpl())
    assert(CPtrToInt(table()!.colElement(col: cell.col() - 1)?.id()) == CPtrToInt(id()))
    return style().borderEnd(styleForFlow: table()!.style())
  }

  override final func offsetLeft() -> LayoutUnit {
    assert(isNativeImpl())
    return table()!.offsetLeftForColumn(self)
  }

  override final func offsetTop() -> LayoutUnit {
    assert(isNativeImpl())
    return table()!.offsetTopForColumn(self)
  }

  override final func offsetWidth() -> LayoutUnit {
    assert(isNativeImpl())
    return table()!.offsetWidthForColumn(self)
  }

  override final func offsetHeight() -> LayoutUnit {
    assert(isNativeImpl())
    return table()!.offsetHeightForColumn(self)
  }

  override func computePreferredLogicalWidths() { fatalError("Not reached") }

  override final func insertedIntoTree() {
    assert(isNativeImpl())
    super.insertedIntoTree()
    table()!.addColumn()
  }

  override func willBeRemovedFromTree() {
    assert(isNativeImpl())
    // We only need to invalidate the column cache when only individual columns are being removed (as opposed to when the entire table is being collapsed).
    table()?.invalidateColumns()
  }

  override final func isChildAllowed(_ child: RenderObjectWrapper, _ style: RenderStyleWrapper)
    -> Bool
  {
    assert(isNativeImpl())
    // We cannot use isTableColumn here as style() may return 0.
    return style.display() == .TableColumn && child.isRenderTableCol()
  }

  override func canHaveChildren() -> Bool {
    assert(isNativeImpl())
    // Cols cannot have children. This is actually necessary to fix a bug
    // with libraries.uc.edu, which makes a <p> be a table-column.
    return isTableColumnGroup()
  }

  override func requiresLayer() -> Bool {
    assert(isNativeImpl())
    return false
  }

  override func clippedOverflowRect(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ context: VisibleRectContext
  ) -> LayoutRectWrapper {
    // For now, just repaint the whole table.
    // FIXME: Find a better way to do this, e.g., need to repaint all the cells that we
    // might have propagated a background color or borders into.
    // FIXME: check for repaintContainer each time here?

    guard let parentTable = table() else { return LayoutRectWrapper() }

    return parentTable.clippedOverflowRect(repaintContainer, context)
  }

  override func rectsForRepaintingAfterLayout(
    _ repaintContainer: RenderLayerModelObjectWrapper?, _ repaintOutlineBounds: RepaintOutlineBounds
  ) -> RepaintRects {
    assert(isNativeImpl())
    // Ignore RepaintOutlineBounds because it doesn't make sense to use the table's outline bounds to repaint a column.
    return RepaintRects(
      rect: clippedOverflowRect(repaintContainer, RenderObjectWrapper.visibleRectContextForRepaint))
  }

  override func styleDidChange(diff: StyleDifference, oldStyle: RenderStyleWrapper?) {
    super.styleDidChange(diff: diff, oldStyle: oldStyle)
    guard let table = table() else {
      return
    }
    // If border was changed, notify table.
    guard let oldStyle = oldStyle else {
      return
    }
    if !oldStyle.borderIsEquivalentForPainting(style()) {
      table.invalidateCollapsedBorders()
      return
    }
    if oldStyle.width() != style().width() {
      table.recalcSectionsIfNeeded()
      for section: RenderTableSectionWrapper in childrenOfType(parent: table) {
        let nEffCols = table.numEffCols()
        for j in 0..<nEffCols {
          let rowCount = section.numRows()
          for i in 0..<rowCount {
            if let cell = section.primaryCellAt(row: i, col: j) {
              cell.setPreferredLogicalWidthsDirty(shouldBeDirty: true)
            }
          }
        }
      }
    }
  }

  override func paint(paintInfo: inout PaintInfoWrapper, paintOffset: LayoutPointWrapper) {}

  func updateFromElement() {
    assert(isNativeImpl())
    let element = self.element()!
    let oldSpan = span
    if element.hasColTagName() || element.hasColgroupTagName() {
      span = HTMLTableColElementWrapper(p: element.p).span()
    } else {
      span = 1
    }
    if span != oldSpan && parent() != nil {
      if hasInitializedStyle {
        setNeedsLayoutAndPrefWidthsRecalc()
      }
      table()?.invalidateColumns()
    }
  }

  private func table() -> RenderTableWrapper? {
    var table = parent()
    if table != nil && !(table is RenderTableWrapper) {
      table = table!.parent()
    }
    return table as? RenderTableWrapper
  }

  private(set) var span: UInt32 = 1
}
