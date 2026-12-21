#if !os(watchOS)
import SwiftUI

/// A pill-shaped progress bar, either showing a known fraction or waiting on work of unknown length.
/// The SwiftUI counterpart of the frontend's `progress/ha-progress-bar`.
///
/// Distinct from ``HABar``, which is `ha-bar`: that one is a *reading* — how full a tank is — with a
/// squarer radius and no indeterminate form. This one reports progress.
public struct HAProgressBar: View {
    @Environment(\.haProgressBarFixedPhase) private var fixedPhase
    private let value: Double?
    private let tint: Color
    private let height: CGFloat
    private let label: String?

    private enum Constants {
        /// `--ha-progress-bar-animation-duration`.
        static let sweepDuration: TimeInterval = 2.5
        /// The part of a sweep the indicator moves for; it waits out of sight for the rest
        /// (`75%, 100%` of `wa-progress-indeterminate`).
        static let movingShare = 0.75
        /// `inline-size: 50%` of the indeterminate indicator.
        static let indicatorShare = 0.5
    }

    /// - Parameters:
    ///   - value: The fraction complete, `0...1`. Pass `nil` when the length is unknown; the bar
    ///     then sweeps an indicator half its width across the track, as the frontend's
    ///     `indeterminate` does. ``EnvironmentValues/haProgressBarFixedPhase`` holds it still.
    ///   - height: `--ha-progress-bar-track-height`.
    ///   - label: What is in progress, for VoiceOver: the frontend's `label`. Without one the bar
    ///     is read as "Progress".
    public init(value: Double? = nil, tint: Color = .haPrimary, height: CGFloat = 12, label: String? = nil) {
        self.value = value
        self.tint = tint
        self.height = height
        self.label = label
    }

    /// Where the leading edge of the indeterminate indicator is, in widths of the track, at a point
    /// `0...1` of its sweep: from just out of sight before the track (`-50%`) to just past its end
    /// (`100%`), eased in and out, then out of sight until the next sweep.
    static func indeterminateOffset(phase: Double) -> Double {
        let moved = Swift.min(Swift.max(phase, 0) / Constants.movingShare, 1)
        // `cubic-bezier(0.37, 0, 0.63, 1)` is the sine ease in and out.
        let eased = (1 - cos(.pi * moved)) / 2
        return -Constants.indicatorShare + (1 + Constants.indicatorShare) * eased
    }

    public var body: some View {
        if let value {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.haDisabled.opacity(0.2))
                    Capsule()
                        .fill(tint)
                        .frame(width: proxy.size.width * Swift.min(Swift.max(value, 0), 1))
                }
            }
            .frame(height: height)
            .accessibilityElement()
            .accessibilityLabel(Text(accessibilityLabel))
            .accessibilityValue(
                Text(Swift.min(Swift.max(value, 0), 1), format: .percent.precision(.fractionLength(0)))
            )
        } else {
            Group {
                if let fixedPhase {
                    indeterminate(phase: fixedPhase)
                } else {
                    TimelineView(.animation) { timeline in
                        indeterminate(phase: Self.phase(at: timeline.date))
                    }
                }
            }
            .frame(height: height)
            .accessibilityElement()
            .accessibilityLabel(Text(accessibilityLabel))
            .accessibilityAddTraits(.updatesFrequently)
        }
    }

    private var accessibilityLabel: String {
        label ?? HADesignSystemEnvironment.current.strings.progress
    }

    private static func phase(at date: Date) -> Double {
        date.timeIntervalSinceReferenceDate
            .truncatingRemainder(dividingBy: Constants.sweepDuration) / Constants.sweepDuration
    }

    /// The frontend's indicator is a plain block the track's rounded ends cut.
    private func indeterminate(phase: Double) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.haDisabled.opacity(0.2))
                Rectangle()
                    .fill(tint)
                    .frame(width: proxy.size.width * Constants.indicatorShare)
                    .offset(x: proxy.size.width * Self.indeterminateOffset(phase: phase))
            }
            .clipShape(Capsule())
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAProgressBar(value: 0)
        HAProgressBar(value: 0.35)
        HAProgressBar(value: 1)
        HAProgressBar(value: 1.4)
        HAProgressBar(value: 0.6, tint: .haSuccessColor)
        HAProgressBar()
        HAProgressBar()
            .environment(\.haProgressBarFixedPhase, 0.3)
    }
    .padding()
}

extension HAProgressBar: FrontendComponent {
    public static var frontendComponentName: String { "ha-progress-bar" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
