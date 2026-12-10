import SwiftUI

/// An isolated view for rendering the slider background track.
internal struct TrackView: View {
    let colorProvider: any ColorSliderProvider
    let dimensions: ColorSliderDimensions
    let axis: Axis
    @Environment(\.controlSize) private var controlSize

    var body: some View {
        let length = max(dimensions.length ?? 0, 0)
        let thickness = max(dimensions.thickness ?? ColorSliderDefaults.trackThickness(for: controlSize), 0)
        let size = CGSize(
            width: axis == .horizontal ? length : thickness,
            height: axis == .horizontal ? thickness : length
        )

        Group {
            switch colorProvider.colorTrack {
            case .discrete(let colors):
                hardEdgeTrackView(colors: colors)
            case .shader(let shaderGenerator):
                Rectangle()
                    .fill(Color.white) // Pixels for Metal to paint on.
                    .colorEffect(shaderGenerator(size, axis == .vertical))
                    .flipsForRightToLeftLayoutDirection(true)
            }
        }
        .frame(width: size.width, height: size.height)
    }

    @ViewBuilder
    private func hardEdgeTrackView(colors: [Color]) -> some View {
        if colors.isEmpty {
            Color.clear
        } else {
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
        }
    }
}
