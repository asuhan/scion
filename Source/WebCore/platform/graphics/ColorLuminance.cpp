/*
 * Copyright (C) 2021 Apple Inc. All rights reserved.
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

#include "config.h"
#include "ColorLuminance.h"

#include "Color.h"

struct SRGBARaw {
    uint8_t red;
    uint8_t green;
    uint8_t blue;
    uint8_t alpha;
};

extern "C" WEBCORE_EXPORT double SRGBA_relativeLuminance(SRGBARaw srgba)
{
    WebCore::Color color({ srgba.red, srgba.green, srgba.blue, srgba.alpha });
    return WebCore::relativeLuminance(color);
}

extern "C" WEBCORE_EXPORT SRGBARaw SRGBA_colorWithAlphaMultipliedBy(SRGBARaw srgba, float amount)
{
    WebCore::Color color({ srgba.red, srgba.green, srgba.blue, srgba.alpha });
    auto [r, g, b, a] = color.colorWithAlphaMultipliedBy(amount).toColorTypeLossy<WebCore::SRGBA<uint8_t>>().resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT SRGBARaw SRGBA_lightened(SRGBARaw srgba)
{
    WebCore::Color color({ srgba.red, srgba.green, srgba.blue, srgba.alpha });
    const auto lightened = color.lightened();
    auto [r, g, b, a] = lightened.asInline().resolved();
    return { r, g, b, a };
}

extern "C" WEBCORE_EXPORT SRGBARaw SRGBA_darkened(SRGBARaw srgba)
{
    WebCore::Color color({ srgba.red, srgba.green, srgba.blue, srgba.alpha });
    const auto darkened = color.darkened();
    auto [r, g, b, a] = darkened.asInline().resolved();
    return { r, g, b, a };
}

namespace WebCore {

double relativeLuminance(const Color& color)
{
    return color.callOnUnderlyingType([&] (const auto& underlyingColor) {
        return relativeLuminance(underlyingColor);
    });
}

double contrastRatio(const Color& colorA, const Color& colorB)
{
    return colorA.callOnUnderlyingType([&] (const auto& underlyingColorA) {
        return colorB.callOnUnderlyingType([&] (const auto& underlyingColorB) {
            return contrastRatio(underlyingColorA, underlyingColorB);
        });
    });
}

}
