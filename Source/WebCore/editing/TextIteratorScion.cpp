/*
 * Copyright (C) 2004-2023 Apple Inc. All rights reserved.
 * Copyright (C) 2015-2018 Google Inc. All rights reserved.
 * Copyright (C) 2005 Alexey Proskuryakov.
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
 * THIS SOFTWARE IS PROVIDED BY APPLE INC. ``AS IS'' AND ANY
 * EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL APPLE INC. OR
 * CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 * EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO,
 * PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
 * PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY
 * OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#include "config.h"
#include "TextIteratorScion.h"

#include "ComposedTreeIterator.h"
#include "Document.h"
#include "Editing.h"
#include "ElementInlines.h"
#include "ElementRareData.h"
#include "FontCascade.h"
#include "HTMLAttachmentElement.h"
#include "HTMLBodyElement.h"
#include "HTMLElement.h"
#include "HTMLFrameOwnerElement.h"
#include "HTMLImageElement.h"
#include "HTMLInputElement.h"
#include "HTMLLegendElement.h"
#include "HTMLMeterElement.h"
#include "HTMLNames.h"
#include "HTMLParagraphElement.h"
#include "HTMLProgressElement.h"
#include "HTMLSlotElement.h"
#include "HTMLTextAreaElement.h"
#include "HTMLTextFormControlElement.h"
#include "ImageOverlay.h"
#include "LocalFrame.h"
#include "NodeTraversal.h"
#include "Range.h"
#include "RenderBoxInlines.h"
#include "RenderImage.h"
#include "RenderIterator.h"
#include "RenderTableCell.h"
#include "RenderTableRow.h"
#include "RenderTextControl.h"
#include "RenderTextFragment.h"
#include "ShadowRoot.h"
#include "TextBoundaries.h"
#include "TextControlInnerElements.h"
#include "TextPlaceholderElement.h"
#include "VisiblePosition.h"
#include "VisibleUnits.h"
#include <unicode/unorm2.h>
#include <wtf/Function.h>
#include <wtf/TZoneMallocInlines.h>
#include <wtf/text/CString.h>
#include <wtf/text/MakeString.h>
#include <wtf/text/StringBuilder.h>
#include <wtf/text/TextBreakIterator.h>
#include <wtf/unicode/CharacterNames.h>
#include <wtf/unicode/icu/ICUHelpers.h>

#if !UCONFIG_NO_COLLATION
#include <unicode/usearch.h>
#include <wtf/text/TextBreakIteratorInternalICU.h>
#endif

extern "C" void* TextBoxIterator_create();

extern "C" bool TextBoxIterator_bool(const void*);

extern "C" void* TextBoxIterator_get(const void*);

extern "C" bool TextBoxIterator_eq(const void*, const void*);

extern "C" uint32_t TextBoxIterator_start(const void*);

extern "C" uint32_t TextBoxIterator_end(const void*);

extern "C" bool TextBoxIterator_isOnSameLineAs(const void*, const void*);

extern "C" uint32_t TextBoxIterator_length(const void*);

extern "C" void* TextBoxIterator_nextTextBox(const void*);

extern "C" void* InlineIterator_firstTextBoxInLogicalOrderFor(const void*);

namespace WebCore {

TextBoxIteratorScion::TextBoxIteratorScion()
{
    m_handle = TextBoxIterator_create();
}

TextBoxIteratorScion::operator bool() const
{
    return TextBoxIterator_bool(m_handle);
}

bool TextBoxIteratorScion::operator==(const TextBoxIteratorScion& rhs) const
{
    return TextBoxIterator_eq(m_handle, rhs.m_handle);
}

unsigned TextBoxIteratorScion::start() const
{
    return TextBoxIterator_start(m_handle);
}

unsigned TextBoxIteratorScion::end() const
{
    return TextBoxIterator_end(m_handle);
}

bool TextBoxIteratorScion::isOnSameLineAs(const TextBoxIteratorScion& other) const
{
    return TextBoxIterator_isOnSameLineAs(m_handle, other.m_handle);
}

unsigned TextBoxIteratorScion::length() const
{
    return TextBoxIterator_length(m_handle);
}

TextBoxIteratorScion TextBoxIteratorScion::nextTextBox() const
{
    return TextBoxIteratorScion(TextBoxIterator_nextTextBox(m_handle));
}

namespace InlineIterator {

std::pair<TextBoxIteratorScion, TextLogicalOrderCacheScion> firstTextBoxInLogicalOrderForScion(const RenderText& text)
{
    assert(text.scion());
    auto handle = InlineIterator_firstTextBoxInLogicalOrderFor(text.scion());
    return { { handle }, {} };
}

TextBoxIteratorScion nextTextBoxInLogicalOrderScion(const TextBoxIteratorScion& textBox, TextLogicalOrderCacheScion&)
{
    // TODO(asuhan): call update text logical order cache if the text needs visual reordering.
    return textBox.nextTextBox();
}

}

}
