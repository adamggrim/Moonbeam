import Foundation
import SwiftUI
import simd

import MoonbeamShared

// MARK: - Validation

/// Drops bend sections that overlap with another bend section.
///
/// - Parameters:
///   - bends: The user-provided array of `ColorSpectrum.BendSection` objects.
///   - name: A descriptive identifier (e.g., "HSB Saturation") for formatting
///     the telemetry error message.
/// - Returns: The sanitized array of bend sections.
internal func validateBends(
    _ bends: [ColorSpectrum.BendSection],
    name: String
) -> [ColorSpectrum.BendSection] {
    var validBends: [ColorSpectrum.BendSection] = []

    for bend in bends {
        guard bend.startHue.isFinite, bend.endHue.isFinite, bend.targetValue.isFinite else {
            MoonbeamTelemetry.reportNonFatalError(
                "Moonbeam: \(name) contains a bend section with non-finite values. Ignoring invalid bend."
            )
            continue
        }

        let minBend = min(bend.startHue, bend.endHue)
        let maxBend = max(bend.startHue, bend.endHue)

        let hasOverlap = validBends.contains { existing in
            max(existing.startHue, existing.endHue) > minBend && min(existing.startHue, existing.endHue) < maxBend
        }

        if !hasOverlap {
            validBends.append(bend)
        } else {
            MoonbeamTelemetry.reportNonFatalError(
                "Moonbeam: \(name) contains overlapping bend sections. Bend sections after the first will not appear."
            )
        }
    }
    return validBends
}

/// Validates monochrome sections to prevent shader errors.
internal func validateMonochromeSections(
    startSections: [ColorSpectrum.MonochromeSection],
    endSections: [ColorSpectrum.MonochromeSection],
    name: String
) -> (start: [ColorSpectrum.MonochromeSection], end: [ColorSpectrum.MonochromeSection]) {
    var validStart = startSections.filter { $0.fraction.isFinite && $0.fraction > 0.0 }
    var validEnd = endSections.filter { $0.fraction.isFinite && $0.fraction > 0.0 }

    let startSum = validStart.reduce(0) { $0 + $1.fraction }
    let endSum = validEnd.reduce(0) { $0 + $1.fraction }
    let totalFraction = startSum + endSum

    if totalFraction > 1.0 {
        MoonbeamTelemetry.reportNonFatalError(
            "Moonbeam: \(name) monochrome sections total fraction (\(totalFraction)) exceeds 1.0. Sections scaled to "
            + "fit."
        )
        let scale = 1.0 / totalFraction

        validStart = validStart.map { section in
            ColorSpectrum.MonochromeSection(color: section.color, fraction: section.fraction * scale)
        }

        validEnd = validEnd.map { section in
            ColorSpectrum.MonochromeSection(color: section.color, fraction: section.fraction * scale)
        }
    }

    return (validStart, validEnd)
}

// MARK: - Metal data bridging

/// Adds an initializer to the C-bridged `ShaderBend` struct to map Swift
/// `ColorSpectrum.BendSection` properties.
extension ShaderBend {
    init(bend: ColorSpectrum.BendSection) {
        self.init()
        let bendType: Float = switch bend.kind {
        case .oneWay: Float(BendTypeOneWay.rawValue)
        case .twoWay: Float(MoonbeamBendTypeTwoWay.rawValue)
        }
        self.data0 = simd_float4(
            bendType,
            Float(bend.startHue),
            Float(bend.endHue),
            Float(bend.targetValue)
        )
        self.data1 = simd_float4(Float(bend.hueCount), 0, 0, 0)
    }

    static let empty = ShaderBend(data0: .zero, data1: .zero)
}

extension ShaderMonochromeSection {
    static let empty = ShaderMonochromeSection(isWhite: 0, endPosition: 0)
}

internal func encodeMonochromeSections(
    _ sections: [ColorSpectrum.MonochromeSection],
    startingAt initialPosition: Double
) -> Data {
    guard !sections.isEmpty else {
        return [ShaderMonochromeSection.empty].withUnsafeBufferPointer { Data(buffer: $0) }
    }

    var cumulativePosition = initialPosition
    let mapped = sections.map { section -> ShaderMonochromeSection in
        cumulativePosition += section.fraction
        let colorVal: Float = section.color == .white
            ? Float(MonochromeSectionTypeWhite.rawValue)
            : Float(MonochromeSectionTypeBlack.rawValue)
        return ShaderMonochromeSection(
            isWhite: colorVal,
            endPosition: Float(cumulativePosition)
        )
    }
    return mapped.withUnsafeBufferPointer { Data(buffer: $0) }
}

internal func encodeSpectrumData(
    colorSpace: ColorSpectrum.ColorSpace,
    gamut: ColorSliderGamut,
    startSections: [ColorSpectrum.MonochromeSection],
    endSections: [ColorSpectrum.MonochromeSection],
    startHue: Double,
    endHue: Double,
    primaryValue: Double,
    secondaryValue: Double,
    primaryBendsCount: Int,
    secondaryBendsCount: Int
) -> Data {
    let startFraction = startSections.reduce(0) { $0 + $1.fraction }
    let endFraction = endSections.reduce(0) { $0 + $1.fraction }

    let shaderFlag = colorSpace == .oklch
        ? ColorSpaceOklch.rawValue
        : ColorSpaceHSB.rawValue

    var shaderData = SpectrumShaderData(
        startSectionBoundary: Float(startFraction),
        hueSectionBoundary: Float(1.0 - endFraction),
        minimumHue: Float(startHue),
        maximumHue: Float(endHue),
        baseSaturation: Float(primaryValue),
        baseBrightness: Float(secondaryValue),
        colorSpaceFlag: shaderFlag,
        gamutFlag: gamut.shaderFlag,
        startSectionsCount: UInt32(startSections.count),
        endSectionsCount: UInt32(endSections.count),
        saturationBendsCount: UInt32(primaryBendsCount),
        brightnessBendsCount: UInt32(secondaryBendsCount)
    )

    return withUnsafeBytes(of: &shaderData) { Data($0) }
}
