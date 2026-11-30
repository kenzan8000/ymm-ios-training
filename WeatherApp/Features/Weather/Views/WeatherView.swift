import SwiftUI

/// The weather screen. The image is half the screen width, and shrinks when the height is short.
/// The image and the two labels are centered vertically as one block. The buttons hang below the
/// block, so they do not move it.
struct WeatherView: View {
    /// The gap below the labels, as a share of the image side. 80pt on a 195pt image is about 0.4.
    private static let gapRatio: CGFloat = 0.4

    private let spacing = ScaledSpacing()
    /// Approximate heights of one line of text, scaled with Dynamic Type. Used only to decide
    /// how much the image has to shrink.
    @ScaledMetric(relativeTo: .title3) private var labelHeight: CGFloat = 28
    @ScaledMetric(relativeTo: .body) private var buttonHeight: CGFloat = 44

    var body: some View {
        GeometryReader { proxy in
            let side = imageSide(in: proxy.size)
            let gap = spacing.value(ratio: Self.gapRatio, of: side)
            WeatherSummaryView(side: side)
                .overlay(alignment: .bottom) {
                    WeatherActionBar(width: side)
                        // Put the top of the bar `gap` below the bottom of the block.
                        .alignmentGuide(.bottom) { $0[.top] - gap }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    /// Half the width, unless the block and the buttons would not fit in the height.
    /// The block is centered, so the space below the center must hold half the block,
    /// the gap and the buttons. The gap is linear in the side, so the side can be solved directly.
    private func imageSide(in size: CGSize) -> CGFloat {
        let gapPerSide = spacing.value(ratio: Self.gapRatio, of: 1)
        let fixedHeight = labelHeight + 2 * buttonHeight
        let sideFittingHeight = (size.height - fixedHeight) / (1 + 2 * gapPerSide)
        return max(0, min(size.width / 2, sideFittingHeight))
    }
}

#Preview("Default") {
    WeatherView()
}

#Preview("Large text") {
    WeatherView()
        .dynamicTypeSize(.accessibility3)
}

#Preview("Landscape", traits: .landscapeLeft) {
    WeatherView()
}
