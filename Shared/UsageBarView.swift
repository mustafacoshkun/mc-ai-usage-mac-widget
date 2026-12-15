/* Horizontal bar whose filled part stays distinct from the track in every widget rendering mode. */

import SwiftUI
import WidgetKit

struct UsageBarView: View {
    let fraction: Double
    let level: UsageLevel
    var scale: WindowScale?

    private let barHeight: CGFloat = 6

    var body: some View {
        VStack(spacing: 2) {
            bar
            if let scale {
                unitNumbers(for: scale)
            }
        }
    }

    private var bar: some View {
        Capsule()
            .fill(.tertiary)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(level.color)
                        .frame(width: proxy.size.width * min(max(fraction, 0), 1))
                        .widgetAccentable()
                }
            }
            .overlay {
                if let scale {
                    unitLines(for: scale)
                }
            }
            .compositingGroup()
            .overlay {
                if let remaining = scale?.remainingFraction {
                    nowMarker(at: remaining)
                }
            }
            .frame(height: barHeight)
    }

    /// Lines are cut out of the bar so they stay visible on both the fill and the track.
    private func unitLines(for scale: WindowScale) -> some View {
        GeometryReader { proxy in
            ForEach(scale.innerUnits, id: \.self) { unit in
                Rectangle()
                    .frame(width: 1.5, height: barHeight)
                    .position(x: proxy.size.width * scale.fraction(ofUnit: unit), y: barHeight / 2)
            }
        }
        .blendMode(.destinationOut)
    }

    private func nowMarker(at remaining: Double) -> some View {
        GeometryReader { proxy in
            Capsule()
                .fill(.primary)
                .frame(width: 2.5, height: barHeight + 6)
                .position(x: proxy.size.width * remaining, y: barHeight / 2)
        }
    }

    private func unitNumbers(for scale: WindowScale) -> some View {
        GeometryReader { proxy in
            ForEach(scale.innerUnits, id: \.self) { unit in
                Text(unit, format: .number)
                    .font(.system(size: 8).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .fixedSize()
                    .position(x: proxy.size.width * scale.fraction(ofUnit: unit), y: proxy.size.height / 2)
            }
        }
        .frame(height: 9)
        .accessibilityHidden(true)
    }
}
