#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
#include "../../MoonbeamShared/include/MoonbeamShared.h"
using namespace metal;

// MARK: - HSB to RGB

constant float4 hsbConversionConstants = float4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);

float3 convertHSBtoRGB(float hue, float saturation, float brightness) {
    float3 rgbValues = abs(fract(hue + hsbConversionConstants.xyz) * 6.0 - hsbConversionConstants.www);
    return brightness * mix(hsbConversionConstants.xxx,
        clamp(rgbValues - hsbConversionConstants.xxx, 0.0, 1.0), saturation);
}

// MARK: - Gamma transfer functions

constant float sRGBGammaThreshold = 0.0031308;
constant float sRGBLinearThreshold = 0.04045;
constant float sRGBGammaScale = 12.92;
constant float sRGBGammaOffset = 0.055;
constant float sRGBGammaPower = 2.4;
constant float sRGBGammaHighScale = 1.055;

float3 linearToSRGB(float3 c) {
    float3 absC = abs(c);
    float3 linear_low = sRGBGammaScale * absC;
    float3 linear_high = sRGBGammaHighScale
        * pow(max(absC, sRGBGammaThreshold), 1.0 / sRGBGammaPower)
        - sRGBGammaOffset;
    return sign(c) * select(linear_high, linear_low, absC <= sRGBGammaThreshold);
}

float3 sRGBToLinear(float3 c) {
    float3 absC = abs(c);
    float3 srgb_low = absC / sRGBGammaScale;
    float3 srgb_high = pow((absC + sRGBGammaOffset) / sRGBGammaHighScale, sRGBGammaPower);
    return sign(c) * select(srgb_high, srgb_low, absC <= sRGBLinearThreshold);
}

constant float3x3 linearSRGBToDisplayP3Matrix = float3x3(
    float3(0.8224619687, 0.0331941989, 0.0170826307),
    float3(0.1775380313, 0.9668058011, 0.0723974407),
    float3(0.0, 0.0, 0.9105199286)
);

constant float3x3 linearDisplayP3ToSRGBMatrix = float3x3(
    float3(1.2249401763, -0.0420569547, -0.0196375545),
    float3(-0.2249401763, 1.0420569547, -0.0786360456),
    float3(0.0, 0.0, 1.0982736001)
);

// Matrices to convert LMS constants to/from Oklab and RGB.
//
// Taken from "A perceptual color space for image processing" by Björn Ottosson
// (2020):
// https://bottosson.github.io/posts/oklab/
constant float3x3 oklabLMSMatrix = float3x3(
    float3(1.0, 1.0, 1.0),
    float3(0.3963377774, -0.1055613458, -0.0894841775),
    float3(0.2158037573, -0.0638541728, -1.2914855480)
);

constant float3x3 oklabRGBMatrix = float3x3(
    float3(4.0767416621, -1.2684380046, -0.0041960863),
    float3(-3.3077115913, 2.6097574011, -0.7034186147),
    float3(0.2309699292, -0.3413193965, 1.7076147010)
);

// MARK: - Oklab and Oklch to RGB

constant float maxOklchChroma = 0.4;
constant int gamutSearchIterations = 16;

float3 convertOklabToLinearRGB(float L, float a, float b) {
    float3 lms_ = oklabLMSMatrix * float3(L, a, b);

    float l = sign(lms_.x) * pow(abs(lms_.x), 3.0);
    float m = sign(lms_.y) * pow(abs(lms_.y), 3.0);
    float s = sign(lms_.z) * pow(abs(lms_.z), 3.0);

    return oklabRGBMatrix * float3(l, m, s);
}

bool isLinearRGBInGamut(float3 lin, uint gamutFlag) {
    if (gamutFlag == ColorGamutDisplayP3) {
        float3 linearP3 = linearSRGBToDisplayP3Matrix * lin;
        return all(linearP3 >= 0.0) && all(linearP3 <= 1.0);
    }
    return all(lin >= 0.0) && all(lin <= 1.0);
}

float3 clampLinearToGamut(float3 lin, uint gamutFlag) {
    if (gamutFlag == ColorGamutDisplayP3) {
        float3 linearP3 = clamp(linearSRGBToDisplayP3Matrix * lin, 0.0, 1.0);
        return linearDisplayP3ToSRGBMatrix * linearP3;
    }
    return clamp(lin, 0.0, 1.0);
}

// Matrix to convert Oklab constants to RGB.
//
// Taken from "A perceptual color space for image processing" by Björn Ottosson
// (2020):
// https://bottosson.github.io/posts/oklab/
float3 convertOklabtoRGB(float L, float a, float b, uint gamutFlag) {
    float3 lin = convertOklabToLinearRGB(L, a, b);
    return linearToSRGB(clampLinearToGamut(lin, gamutFlag));
}

// Matrix to convert Oklch constants to RGB.
//
// Taken from "A perceptual color space for image processing" by Björn Ottosson
// (2020):
// https://bottosson.github.io/posts/oklab/
float3 convertOklchtoRGB(float L, float C, float h, uint gamutFlag) {
    if (L <= 0.0) return float3(0.0);
    if (L >= 1.0) return float3(1.0);

    float hueAngle = h * 2.0 * M_PI_F;
    float cosH = cos(hueAngle);
    float sinH = sin(hueAngle);

    float clampedC = max(C, 0.0);
    float3 lin = convertOklabToLinearRGB(L, clampedC * cosH, clampedC * sinH);

    if (!isLinearRGBInGamut(lin, gamutFlag)) {
        float low = 0.0;
        float high = min(clampedC, maxOklchChroma);
        lin = float3(pow(L, 3.0));

        for (int i = 0; i < gamutSearchIterations; i++) {
            float mid = 0.5 * (low + high);
            float3 candidate = convertOklabToLinearRGB(L, mid * cosH, mid * sinH);
            if (isLinearRGBInGamut(candidate, gamutFlag)) {
                low = mid;
                lin = candidate;
            } else {
                high = mid;
            }
        }
    }

    return linearToSRGB(clampLinearToGamut(lin, gamutFlag));
}

float3 resolveColor(uint colorSpace, uint gamutFlag, float h, float s_c, float b_l) {
    if (colorSpace == ColorSpaceOklch) {
        return convertOklchtoRGB(b_l, s_c, h, gamutFlag);
    }

    float3 rgb = convertHSBtoRGB(h, s_c, b_l);
    if (gamutFlag == ColorGamutDisplayP3) {
        float3 linearP3 = sRGBToLinear(rgb);
        return linearToSRGB(linearDisplayP3ToSRGBMatrix * linearP3);
    }
    return rgb;
}

// Matrices to convert RGB to LMS and Oklab constants.
//
// Taken from "A perceptual color space for image processing" by Björn Ottosson
// (2020):
// https://bottosson.github.io/posts/oklab/
constant float3x3 rgbToLMSMatrix = float3x3(
    float3(0.4122214708, 0.2119034982, 0.0883024619),
    float3(0.5363325363, 0.6806995451, 0.2817188376),
    float3(0.0514459929, 0.1073969566, 0.6299787005)
);

constant float3x3 lmsToOklabMatrix = float3x3(
    float3(0.2104542553, 1.9779984951, 0.0259040371),
    float3(0.7936177850, -2.4285922050, 0.7827717662),
    float3(-0.0040720468, 0.4505937099, -0.8086757660)
);

// MARK: - RGB to Oklab

// Matrix to convert RGB to Oklab.
//
// Taken from "A perceptual color space for image processing" by Björn Ottosson
// (2020):
// https://bottosson.github.io/posts/oklab/
float3 convertRGBtoOklab(float3 c) {
    float3 lin = sRGBToLinear(c);

    float3 lms = rgbToLMSMatrix * lin;
    lms = sign(lms) * pow(abs(lms), 1.0/3.0);

    return lmsToOklabMatrix * lms;
}

// MARK: - Spectrum bends

constant float hueComparisonTolerance = 0.0001f;

float calculateBend(
    float currentHue,
    float defaultValue,
    device const ShaderBend* bendsData,
    uint totalBends,
    float spectrumStartHue,
    float spectrumEndHue,
    uint colorSpaceFlag
) {
    bool isReversedSpectrum = spectrumStartHue > spectrumEndHue;

    for (uint bendIndex = 0; bendIndex < totalBends; bendIndex++) {
        float bendType = bendsData[bendIndex].data0.x;
        float bendStartHue = bendsData[bendIndex].data0.y;
        float bendEndHue = bendsData[bendIndex].data0.z;
        float target = bendsData[bendIndex].data0.w;
        float hueSpan = bendsData[bendIndex].data1.x;

        float minBendHue = min(bendStartHue, bendEndHue);
        float maxBendHue = max(bendStartHue, bendEndHue);

        if (currentHue >= minBendHue && currentHue <= maxBendHue) {
            float valueDifference = defaultValue - target;
            float entryHue = isReversedSpectrum ? maxBendHue : minBendHue;
            float hueOffset = abs(currentHue - entryHue);
            float normalizedPosition = clamp((hueSpan != 0.0f) ? (hueOffset / hueSpan) : 0.0f, 0.0f, 1.0f);

            if (bendType == float(MoonbeamBendTypeOneWay)) { // One-way bend
                if (abs(entryHue - spectrumStartHue) < hueComparisonTolerance) {
                    float easeOut = normalizedPosition * (1.0f + normalizedPosition * (1.0f - normalizedPosition));
                    return target + (valueDifference * easeOut);
                } else {
                    float easeIn = normalizedPosition * normalizedPosition * (2.0f - normalizedPosition);
                    return defaultValue - (valueDifference * easeIn);
                }
            } else { // Two-way bend
                float u = clamp(1.0f - abs(normalizedPosition * 2.0f - 1.0f), 0.0f, 1.0f);
                float peakSlope = 0.0f;
                if (colorSpaceFlag == ColorSpaceHSB && valueDifference > hueComparisonTolerance) {
                    float idealSlope = (1.5f * hueSpan * target) / valueDifference;
                    peakSlope = clamp(idealSlope, 0.0f, 2.0f);
                }
                float hermiteProgress = u * u * ((3.0f - peakSlope) - (2.0f - peakSlope) * u);
                return defaultValue - (valueDifference * hermiteProgress);
            }
        }
    }
    return defaultValue;
}

// MARK: - Monochrome fade helper

inline float2 calculateMonochromeFade(
    float isWhiteSection,
    float fadeFactor,
    float baseSaturation,
    float baseBrightness,
    uint colorSpaceFlag,
    float spectrumStartHue,
    float spectrumEndHue,
    bool isReversedSpectrum,
    device const ShaderBend* saturationBendsData,
    uint saturationBendsCount,
    device const ShaderBend* brightnessBendsData,
    uint brightnessBendsCount,
    bool isStartBend
) {
    float finalSaturation = isWhiteSection == 1.0 ? fadeFactor * baseSaturation : baseSaturation;
    float finalBrightness = isWhiteSection == 1.0 ? baseBrightness : fadeFactor * baseBrightness;

    for (uint bendIndex = 0; bendIndex < saturationBendsCount; bendIndex++) {
        if (saturationBendsData[bendIndex].data0.x != float(MoonbeamBendTypeOneWay)) { continue; }
        float startHue = saturationBendsData[bendIndex].data0.y;
        float endHue = saturationBendsData[bendIndex].data0.z;
        float leadingEdge = isReversedSpectrum ? max(startHue, endHue) : min(startHue, endHue);
        float trailingEdge = isReversedSpectrum ? min(startHue, endHue) : max(startHue, endHue);
        bool matchesStart = abs(leadingEdge - spectrumStartHue) < hueComparisonTolerance;
        bool matchesEnd = !matchesStart && abs(trailingEdge - spectrumEndHue) < hueComparisonTolerance;
        if (isStartBend ? matchesStart : matchesEnd) {
            finalSaturation = isWhiteSection == 1.0
                ? fadeFactor * saturationBendsData[bendIndex].data0.w
                : saturationBendsData[bendIndex].data0.w;
        }
    }

    for (uint bendIndex = 0; bendIndex < brightnessBendsCount; bendIndex++) {
        if (brightnessBendsData[bendIndex].data0.x != float(MoonbeamBendTypeOneWay)) { continue; }
        float startHue = brightnessBendsData[bendIndex].data0.y;
        float endHue = brightnessBendsData[bendIndex].data0.z;
        float leadingEdge = isReversedSpectrum ? max(startHue, endHue) : min(startHue, endHue);
        float trailingEdge = isReversedSpectrum ? min(startHue, endHue) : max(startHue, endHue);
        bool matchesStart = abs(leadingEdge - spectrumStartHue) < hueComparisonTolerance;
        bool matchesEnd = !matchesStart && abs(trailingEdge - spectrumEndHue) < hueComparisonTolerance;
        if (isStartBend ? matchesStart : matchesEnd) {
            finalBrightness = isWhiteSection == 1.0
                ? brightnessBendsData[bendIndex].data0.w
                : fadeFactor * brightnessBendsData[bendIndex].data0.w;
        }
    }

    if (isWhiteSection == 1.0 && colorSpaceFlag == ColorSpaceOklch) {
        finalBrightness = 1.0 - (fadeFactor * (1.0 - finalBrightness));
    }

    return float2(finalSaturation, finalBrightness);
}

// MARK: - Coordinate helper

inline float calculateNormalizedPosition(float2 position, float2 size, float isVertical) {
    float axisLength = isVertical > 0.5 ? size.y : size.x;
    if (axisLength <= 0.0) {
        return 0.0;
    }
    float normalized = isVertical > 0.5 ? (1.0 - (position.y / axisLength)) : (position.x / axisLength);
    return clamp(normalized, 0.0, 1.0);
}

// MARK: - Gradient shader

constant float achromaticChromaThreshold = 0.0001;

[[ stitchable ]]
half4 gradientShader(
    float2 position,
    half4 currentColor,
    float2 size,
    device const half4* colors,
    int colorsCount,
    float isVertical,
    float colorSpaceFlag,
    float distributesEvenly,
    float gamutFlag
) {
    if (colorsCount <= 0) {
        return half4(0.0);
    }

    float normalizedPosition = calculateNormalizedPosition(position, size, isVertical);

    if (distributesEvenly > 0.5f && colorsCount > 1) {
        float inset = 0.5f / float(colorsCount);
        normalizedPosition = clamp(normalizedPosition, inset, 1.0f - inset);
        normalizedPosition = (normalizedPosition - inset) / (1.0f - 2.0f * inset);
    }

    float localRatio = 0.0f;
    half4 startColor = colors[0];
    half4 endColor = colors[0];

    if (colorsCount >= 2) {
        float scaledPosition = normalizedPosition * float(colorsCount - 1);
        int index = min(int(scaledPosition), colorsCount - 2);
        localRatio = scaledPosition - float(index);
        startColor = colors[index];
        endColor = colors[index + 1];
    }

    uint colorSpace = uint(colorSpaceFlag);
    uint gamut = uint(gamutFlag);

    if (colorSpace == ColorSpaceRGB) {
        half4 blendedColor = mix(startColor, endColor, half(localRatio));
        if (gamut == ColorGamutSRGB) {
            float3 unpremultiplied = blendedColor.a > 0.0001h
                ? clamp(float3(blendedColor.rgb) / float(blendedColor.a), 0.0, 1.0)
                : float3(0.0);
            half outAlpha = blendedColor.a * currentColor.a;
            return half4(half3(unpremultiplied) * outAlpha, outAlpha);
        }
        return half4(blendedColor.rgb * currentColor.a, blendedColor.a * currentColor.a);
    }

    float3 unpremultipliedStart = startColor.a > 0.0001h
        ? float3(startColor.rgb) / float(startColor.a)
        : float3(0.0);
    float3 unpremultipliedEnd = endColor.a > 0.0001h
        ? float3(endColor.rgb) / float(endColor.a)
        : float3(0.0);

    float3 labStart = convertRGBtoOklab(unpremultipliedStart);
    float3 labEnd = convertRGBtoOklab(unpremultipliedEnd);
    half outAlpha = mix(startColor.a, endColor.a, half(localRatio)) * currentColor.a;

    if (colorSpace == ColorSpaceOklab) {
        float3 mixedLab = mix(labStart, labEnd, localRatio);
        float3 rgbOut = convertOklabtoRGB(mixedLab.x, mixedLab.y, mixedLab.z, gamut);
        return half4(half3(rgbOut) * outAlpha, outAlpha);
    } else {
        float cStart = sqrt(labStart.y * labStart.y + labStart.z * labStart.z);
        float hStart = atan2(labStart.z, labStart.y);
        if (hStart < 0.0) hStart += 2.0 * M_PI_F;

        float cEnd = sqrt(labEnd.y * labEnd.y + labEnd.z * labEnd.z);
        float hEnd = atan2(labEnd.z, labEnd.y);
        if (hEnd < 0.0) hEnd += 2.0 * M_PI_F;

        bool isStartAchromatic = cStart < achromaticChromaThreshold;
        bool isEndAchromatic = cEnd < achromaticChromaThreshold;

        if (isStartAchromatic && isEndAchromatic) {
            hStart = 0.0;
            hEnd = 0.0;
        } else if (isStartAchromatic) {
            hStart = hEnd;
        } else if (isEndAchromatic) {
            hEnd = hStart;
        } else {
            float hDelta = (hEnd - hStart) / (2.0 * M_PI_F);
            if (hDelta > 0.5) hStart += 2.0 * M_PI_F;
            else if (hDelta < -0.5) hStart -= 2.0 * M_PI_F;
        }

        float L = mix(labStart.x, labEnd.x, localRatio);
        float C = mix(cStart, cEnd, localRatio);
        float h = mix(hStart, hEnd, localRatio) / (2.0 * M_PI_F);

        float3 rgbOut = convertOklchtoRGB(L, C, h, gamut);
        return half4(half3(rgbOut) * outAlpha, outAlpha);
    }
}

// MARK: - Spectrum shader

inline uint safeElementCount(int byteLength, size_t elementSize) {
    if (byteLength <= 0 || elementSize == 0) {
        return 0u;
    }
    return uint(size_t(byteLength) / elementSize);
}

[[ stitchable ]]
half4 spectrumShader(
    float2 position,
    half4 currentColor,
    float2 size,
    float isVertical,
    device const SpectrumShaderData* data,
    int dataLength,
    device const ShaderMonochromeSection* startSectionsData,
    int startSectionsDataLength,
    device const ShaderMonochromeSection* endSectionsData,
    int endSectionsDataLength,
    device const ShaderBend* saturationBendsData,
    int saturationBendsDataLength,
    device const ShaderBend* brightnessBendsData,
    int brightnessBendsDataLength
) {
    if (data == nullptr || dataLength < int(sizeof(SpectrumShaderData))) {
        return half4(0.0);
    }

    float normalizedPosition = calculateNormalizedPosition(position, size, isVertical);

    float startSectionBoundary = data->startSectionBoundary;
    float hueSectionBoundary = data->hueSectionBoundary;
    float startHue = data->startHue;
    float endHue = data->endHue;
    float baseSaturation = data->baseSaturation;
    float baseBrightness = data->baseBrightness;
    uint colorSpaceFlag = data->colorSpaceFlag;
    uint gamutFlag = data->gamutFlag;

    uint maxStartSections = startSectionsData != nullptr
        ? safeElementCount(startSectionsDataLength, sizeof(ShaderMonochromeSection))
        : 0u;
    uint maxEndSections = endSectionsData != nullptr
        ? safeElementCount(endSectionsDataLength, sizeof(ShaderMonochromeSection))
        : 0u;
    uint maxSaturationBends = saturationBendsData != nullptr
        ? safeElementCount(saturationBendsDataLength, sizeof(ShaderBend))
        : 0u;
    uint maxBrightnessBends = brightnessBendsData != nullptr
        ? safeElementCount(brightnessBendsDataLength, sizeof(ShaderBend))
        : 0u;

    uint startSectionsCount = min(data->startSectionsCount, maxStartSections);
    uint endSectionsCount = min(data->endSectionsCount, maxEndSections);
    uint saturationBendsCount = min(data->saturationBendsCount, maxSaturationBends);
    uint brightnessBendsCount = min(data->brightnessBendsCount, maxBrightnessBends);

    bool isReversedSpectrum = startHue > endHue;

    if (normalizedPosition < startSectionBoundary) {
        float cumulativeStartPosition = 0.0;

        for (uint sectionIndex = 0; sectionIndex < startSectionsCount; sectionIndex++) {
            float isWhiteSection = startSectionsData[sectionIndex].isWhite;
            float sectionEndPosition = startSectionsData[sectionIndex].endPosition;
            bool isLastSection = (sectionIndex == startSectionsCount - 1);

            if (normalizedPosition < sectionEndPosition || isLastSection) {
                float distanceMoved = normalizedPosition - cumulativeStartPosition;
                float sectionWidth = sectionEndPosition - cumulativeStartPosition;
                float relativePositionInSection = sectionWidth > 0.0f
                    ? clamp(distanceMoved / sectionWidth, 0.0f, 1.0f)
                    : 0.0f;

                if (isLastSection) {
                    float rawFade = relativePositionInSection;
                    float easedFade = (startSectionsCount > 1)
                        ? smoothstep(0.0f, 1.0f, rawFade)
                        : rawFade * (1.0f + rawFade * (1.0f - rawFade));
                    float2 fade = calculateMonochromeFade(
                        isWhiteSection, easedFade, baseSaturation, baseBrightness,
                        colorSpaceFlag, startHue, endHue, isReversedSpectrum,
                        saturationBendsData, saturationBendsCount,
                        brightnessBendsData, brightnessBendsCount, true
                    );
                    return half4(
                        half3(resolveColor(colorSpaceFlag, gamutFlag, startHue, fade.x, fade.y))
                            * currentColor.a,
                        currentColor.a
                    );
                } else {
                    float isNextSectionWhite = startSectionsData[sectionIndex + 1].isWhite;
                    half startingBrightness = select(0.0h, 1.0h, isWhiteSection == 1.0f);
                    half endingBrightness = select(0.0h, 1.0h, isNextSectionWhite == 1.0f);
                    float brightnessDelta = endingBrightness - startingBrightness;
                    float smoothRel = smoothstep(0.0f, 1.0f, relativePositionInSection);
                    float interpolatedBrightness = startingBrightness + brightnessDelta * smoothRel;
                    return half4(
                        half3(resolveColor(colorSpaceFlag, gamutFlag, startHue, 0.0, interpolatedBrightness))
                            * currentColor.a,
                        currentColor.a
                    );
                }
            }
            cumulativeStartPosition = sectionEndPosition;
        }
    } else if (normalizedPosition <= hueSectionBoundary) {
        float hueSectionWidth = hueSectionBoundary - startSectionBoundary;
        float distanceFromStart = normalizedPosition - startSectionBoundary;

        float relativeHuePosition = (hueSectionBoundary > startSectionBoundary)
            ? (distanceFromStart / hueSectionWidth)
            : 0.0;
        float rawHue = startHue + relativeHuePosition * (endHue - startHue);
        float currentHue = clamp(rawHue, min(startHue, endHue), max(startHue, endHue));

        float calculatedSaturation = calculateBend(
            currentHue,
            baseSaturation,
            saturationBendsData,
            saturationBendsCount,
            startHue,
            endHue,
            colorSpaceFlag
        );
        float calculatedBrightness = calculateBend(
            currentHue,
            baseBrightness,
            brightnessBendsData,
            brightnessBendsCount,
            startHue,
            endHue,
            colorSpaceFlag
        );

        return half4(
            half3(resolveColor(colorSpaceFlag, gamutFlag, currentHue, calculatedSaturation, calculatedBrightness))
                * currentColor.a,
            currentColor.a
        );
    } else {
        float cumulativeEndPosition = hueSectionBoundary;

        for (uint sectionIndex = 0; sectionIndex < endSectionsCount; sectionIndex++) {
            float isWhiteSection = endSectionsData[sectionIndex].isWhite;
            float sectionEndPosition = endSectionsData[sectionIndex].endPosition;
            bool isLastSection = (sectionIndex == endSectionsCount - 1);

            if (normalizedPosition <= sectionEndPosition || isLastSection) {
                float distanceFromEnd = normalizedPosition - cumulativeEndPosition;
                float sectionWidth = sectionEndPosition - cumulativeEndPosition;
                float relativePositionInSection = sectionWidth > 0.0f
                    ? clamp(distanceFromEnd / sectionWidth, 0.0f, 1.0f)
                    : 0.0f;

                if (sectionIndex == 0) {
                    float rawFade = 1.0f - relativePositionInSection;
                    float easedFade = (endSectionsCount > 1)
                        ? smoothstep(0.0f, 1.0f, rawFade)
                        : rawFade * (1.0f + rawFade * (1.0f - rawFade));
                    float2 fade = calculateMonochromeFade(
                        isWhiteSection, easedFade, baseSaturation, baseBrightness,
                        colorSpaceFlag, startHue, endHue, isReversedSpectrum,
                        saturationBendsData, saturationBendsCount,
                        brightnessBendsData, brightnessBendsCount, false
                    );
                    return half4(
                        half3(resolveColor(colorSpaceFlag, gamutFlag, endHue, fade.x, fade.y))
                            * currentColor.a,
                        currentColor.a
                    );
                } else {
                    float isPreviousSectionWhite = endSectionsData[sectionIndex - 1].isWhite;
                    half startingBrightness = select(0.0h, 1.0h, isPreviousSectionWhite == 1.0f);
                    half endingBrightness = select(0.0h, 1.0h, isWhiteSection == 1.0f);
                    float brightnessDelta = endingBrightness - startingBrightness;
                    float smoothRel = smoothstep(0.0f, 1.0f, relativePositionInSection);
                    float interpolatedBrightness = startingBrightness + brightnessDelta * smoothRel;
                    return half4(
                        half3(resolveColor(colorSpaceFlag, gamutFlag, endHue, 0.0, interpolatedBrightness))
                            * currentColor.a,
                        currentColor.a
                    );
                }
            }
            cumulativeEndPosition = sectionEndPosition;
        }
    }
    return half4(0.0);
}
