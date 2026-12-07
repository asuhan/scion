/*
 * Copyright (C) 2008-2022 Apple Inc. All Rights Reserved.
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
 * PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL APPLE INC. OR
 * CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 * EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO,
 * PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
 * PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY
 * OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

// TODO(asuhan): check StyleAppearance is consistent with C++ version

// Must follow CSSValueKeywords.in order
enum StyleAppearance: UInt8 {
  case None
  case Auto
  case Base
  case Checkbox
  case Radio
  case PushButton
  case SquareButton
  case Button
  case DefaultButton
  case Listbox
  case Menulist
  case MenulistButton
  case Meter
  case ProgressBar
  case SliderHorizontal
  case SliderVertical
  case SearchField
  case TextArea
  case TextField
  case ColorWell
  // Internal-only Values
  case InnerSpinButton
  case ListButton  // ENABLE(DATALIST_ELEMENT), on in the GTK port.
  case SearchFieldDecoration
  case SearchFieldResultsDecoration
  case SearchFieldResultsButton
  case SearchFieldCancelButton
  case SliderThumbHorizontal
  case SliderThumbVertical
  case Switch
  case SwitchThumb
  case SwitchTrack
}
