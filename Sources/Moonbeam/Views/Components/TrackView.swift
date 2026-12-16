import SwiftUI

/// An isolated view for rendering the slider background track.
internal struct TrackView: View {
    let provider: any ColorSliderProvider
    let dimensions: ColorSliderDimensions
    let axis: Axis
    @Environment(\.controlSize) private var controlSize

    var body: some View {
        let length = dimensions.sanitizedLength ?? 0
        let thickness = dimensions.resolvedTrackThickness(for: controlSize)
        let size = CGSize(
            width: axis == .horizontal ? length : thickness,
            height: axis == .horizontal ? thickness : length
        )

        Group {
            switch provider.track {
            case .discrete(let colors):
                discreteTrackView(colors: colors, length: length)
            case .shader(let shaderGenerator):
                Rectangle()
                    .fill(Color.white) // Pixels for Metal to paint on.
                    .colorEffect(shaderGenerator(size, axis))
                    .flipsForRightToLeftLayoutDirection(true)
            }
        }
        .frame(width: size.width, height: size.height)
    }

    @ViewBuilder
    private func discreteTrackView(colors: [Color], length: CGFloat) -> some View {
        if colors.isEmpty {
            Color.clear
        } else {
            let spacing = ColorSliderLayout.discreteSegmentGeometry(
                trackLength: length,
                discreteColorCount: colors.count,
                segmentSpacing: dimensions.sanitizedSegmentSpacing
            ).spacing
            let segmentRadius = dimensions.sanitizedSegmentCornerRadius

            if spacing == 0 && segmentRadius == nil {
                let isHorizontal = axis == .horizontal
                let step = 1.0 / Double(colors.count)

                let stops: [Gradient.Stop] = colors.enumerated().flatMap { index, color in
                    [
                        Gradient.Stop(color: color, location: step * Double(index)),
                        Gradient.Stop(color: color, location: step * Double(index + 1))
                    ]
                }

                LinearGradient(
                    stops: stops,
                    startPoint: isHorizontal ? .leading : .bottom,
                    endPoint: isHorizontal ? .trailing : .top
                )
            } else {
                let cornerRadius = segmentRadius ?? 0
                if axis == .horizontal {
                    HStack(spacing: spacing) {
                        ForEach(colors.indices, id: \.self) { index in
                            discreteSegment(color: colors[index], cornerRadius: cornerRadius)
                        }
                    }
                } else {
                    VStack(spacing: spacing) {
                        ForEach(colors.indices.reversed(), id: \.self) { index in
                            discreteSegment(color: colors[index], cornerRadius: cornerRadius)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func discreteSegment(color: Color, cornerRadius: CGFloat) -> some View {
        if cornerRadius > 0 {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(color)
        } else {
            Rectangle()
                .fill(color)
        }
    }
}
