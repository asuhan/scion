/*
 * Copyright (C) 2006-2023 Apple Inc.
 * Copyright (C) 2014 Google Inc.
 * Copyright (C) 2012 Nokia Corporation and/or its subsidiary(-ies)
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

enum HitTestProgress {
  case Stop
  case Continue
}

struct HitTestResultWrapper {
  init(_ other: HitTestLocationWrapper) {
    hitTestLocation = other
    m_innerNode = nil
    m_innerNonSharedNode = nil
    localPoint = LayoutPointWrapper()
  }

  mutating func setInnerNode(_ node: NodeWrapper) { m_innerNode = node }

  func innerNonSharedNode() -> NodeWrapper? { return m_innerNonSharedNode }

  func innerNode() -> NodeWrapper? { return m_innerNode }

  mutating func setInnerNonSharedNode(_ node: NodeWrapper?) { m_innerNonSharedNode = node }

  func setURLElement(_ n: ElementWrapper?) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func URLElement() -> ElementWrapper? {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  func innerTextIfTruncated(_ dir: inout TextDirection) -> StringWrapper {
    var truncatedNode = m_innerNode
    while let node = truncatedNode {
      truncatedNode = node.parentInComposedTree()
      if !wk_interop.Node_isElementNode(node.p) {
        continue
      }
      let element = createElementWrapper(node.p)

      if let block = element.renderer() as? RenderBlockFlowWrapper {
        if block.style().textOverflow() == .Ellipsis {
          let lineBox = InlineIterator.firstLineBoxFor(flow: block)
          while lineBox.bool() {
            if lineBox.get().hasEllipsis() {
              dir = block.style().direction()
              return element.innerText()
            }
            lineBox.traverseNext()
          }
        }
        break
      }
    }

    dir = .LTR
    return StringWrapper()
  }

  func scrollbar() -> Scrollbar? { return m_scrollbar }

  mutating func setScrollbar(_ scrollbar: Scrollbar) { m_scrollbar = scrollbar }

  func isOverWidget() -> Bool { return m_isOverWidget }

  mutating func setIsOverWidget(_ isOverWidget: Bool) { m_isOverWidget = isOverWidget }

  // Forwarded from HitTestLocation
  func isRectBasedTest() -> Bool { return hitTestLocation.isRectBasedTest() }

  mutating func setLocalPoint(_ p: LayoutPointWrapper) { localPoint = p }

  func addNodeToListBasedTestResult(
    node: NodeWrapper?, request: HitTestRequestWrapper, locationInContainer: HitTestLocationWrapper,
    rect: FloatRectWrapper
  ) -> HitTestProgress {
    return addNodeToListBasedTestResultCommon(node, request, locationInContainer, rect)
  }

  func addNodeToListBasedTestResult(
    node: NodeWrapper?, request: HitTestRequestWrapper, locationInContainer: HitTestLocationWrapper,
    rect: LayoutRectWrapper = LayoutRectWrapper()
  ) -> HitTestProgress {
    return addNodeToListBasedTestResultCommon(node, request, locationInContainer, rect)
  }

  func append(_ other: HitTestResultWrapper, _ request: HitTestRequestWrapper) {
    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  private func addNodeToListBasedTestResultCommon<RectType>(
    _ node: NodeWrapper?, _ request: HitTestRequestWrapper,
    _ locationInContainer: HitTestLocationWrapper, _ rect: RectType
  ) -> HitTestProgress {
    // If it is not a list-based hit test, this method has to be no-op.
    if !request.resultIsElementList() {
      assert(!isRectBasedTest())
      return .Stop
    }

    // TODO(asuhan): implement this
    fatalError("Not implemented")
  }

  // Only used for conversion for interop.
  init(
    _ hitTestLocation: HitTestLocationWrapper, _ innerNode: NodeWrapper?,
    _ innerNonSharedNode: NodeWrapper?, _ localPoint: LayoutPointWrapper
  ) {
    self.hitTestLocation = hitTestLocation
    self.m_innerNode = innerNode
    self.m_innerNonSharedNode = innerNonSharedNode
    self.localPoint = localPoint
  }

  let hitTestLocation: HitTestLocationWrapper

  private var m_innerNode: NodeWrapper?
  private var m_innerNonSharedNode: NodeWrapper?
  private var m_scrollbar: Scrollbar? = nil
  // Returns true if we are over a widget (and not in the border/padding area of a RenderWidget for example).
  private var m_isOverWidget = false
  // A point in the local coordinate space of m_innerNonSharedNode's renderer. Allows us to efficiently
  // determine where inside the renderer we hit on subsequent operations.
  var localPoint: LayoutPointWrapper
}
