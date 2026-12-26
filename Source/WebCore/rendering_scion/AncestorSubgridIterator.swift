/*
 * Copyright (C) 2023 Apple Inc. All rights reserved.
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

final class AncestorSubgridIterator: Sequence, IteratorProtocol {
  init() {}

  init(firstAncestorSubgrid: RenderGridWrapper, direction: GridTrackSizingDirection) {
    assert(firstAncestorSubgrid.isSubgrid(direction: direction))
    m_firstAncestorSubgrid = firstAncestorSubgrid
    m_nextAncestorSubgrid = firstAncestorSubgrid
    m_direction = direction
  }

  func next() -> RenderGridWrapper? {
    guard let current = m_nextAncestorSubgrid else { return nil }
    let nextAncestor: RenderGridWrapper? = RenderTraversal.findAncestorOfType(current)
    m_nextAncestorSubgrid =
      nextAncestor != nil
        && nextAncestor!.isSubgrid(
          direction: GridLayoutFunctions.flowAwareDirectionForGridItem(
            grid: nextAncestor!, gridItem: m_firstAncestorSubgrid!, direction: m_direction!))
      ? nextAncestor : nil
    return current
  }

  private var m_firstAncestorSubgrid: RenderGridWrapper? = nil
  private var m_nextAncestorSubgrid: RenderGridWrapper? = nil
  private var m_direction: GridTrackSizingDirection? = nil
}

func ancestorSubgridsOfGridItem(gridItem: RenderBoxWrapper, direction: GridTrackSizingDirection)
  -> AncestorSubgridIterator
{
  assert(gridItem.parent()!.isRenderGrid())
  if let gridItemParent = gridItem.parent() as? RenderGridWrapper,
    gridItemParent.isSubgrid(direction: direction)
  {
    return AncestorSubgridIterator(firstAncestorSubgrid: gridItemParent, direction: direction)
  }
  return AncestorSubgridIterator()
}
