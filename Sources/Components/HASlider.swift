#if !os(watchOS)
import SwiftUI

/// A thin slider: a 4-point track filled up to a round thumb in the primary colour. The SwiftUI
/// counterpart of the frontend's `ha-slider`, which a number's row, a media player's position
/// and its volume all use.
///
/// The value belongs to the caller. While the thumb is dragged the slider shows where the finger
/// is and says so through `onInput`; it reports the value to keep through `onChange` once, on
/// release, as the frontend's `change` event does.
///
/// In the system's look (``HAComponentStyle``) it is the system's slider, reporting the same way.
public struct HASlider: View {
    @Environment(\.haComponentStyle) private var style
    private let value: Double
    private let scale: HASliderScale
    private let isDisabled: Bool
    private let label: String
    private let onInput: ((Double) -> Void)?
    private let onChange: (Double) -> Void

    @State private var dragged: Double?

    /// `--track-size: 4px`, and the thumb the frontend's theme gives it.
    private static let trackHeight: CGFloat = 4
    private static let thumbSize: CGFloat = 18
    /// "Expand slider touch target to 32px".
    private static let touchHeight: CGFloat = 32

    /// - Parameters:
    ///   - label: What the slider sets, for assistive technologies.
    ///   - onInput: Called with every value the thumb passes while it is dragged.
    ///   - onChange: Called with the value the thumb is released at.
    public init(
        value: Double,
        scale: HASliderScale = HASliderScale(),
        isDisabled: Bool = false,
        label: String,
        onInput: ((Double) -> Void)? = nil,
        onChange: @escaping (Double) -> Void
    ) {
        self.value = value
        self.scale = scale
        self.isDisabled = isDisabled
        self.label = label
        self.onInput = onInput
        self.onChange = onChange
    }

    private var shown: Double {
        scale.bounded(dragged ?? value)
    }

    private var fraction: Double {
        scale.max > scale.min ? (shown - scale.min) / (scale.max - scale.min) : 0
    }

    private func value(at x: CGFloat, width: CGFloat) -> Double {
        let travel = Swift.max(width - Self.thumbSize, 1)
        let fraction = Swift.min(Swift.max((x - Self.thumbSize / 2) / travel, 0), 1)
        return scale.stepped(scale.min + fraction * (scale.max - scale.min))
    }

    public var body: some View {
        Group {
            if style.isPlatform {
                platformSlider
            } else {
                frontendSlider
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(label))
        .accessibilityValue(Text(shown.formatted()))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onChange(scale.bounded(value + scale.step))
            case .decrement: onChange(scale.bounded(value - scale.step))
            @unknown default: break
            }
        }
    }

    /// Without the system's own steps, which draws a mark for each: the values it passes are
    /// rounded to them here.
    private var platformSlider: some View {
        Slider(
            value: Binding(get: { shown }, set: { drag(to: scale.stepped($0)) }),
            in: scale.min ... Swift.max(scale.max, scale.min + scale.step)
        ) { isEditing in
            if !isEditing, let released = dragged {
                dragged = nil
                onChange(released)
            }
        }
        .tint(.haPrimary)
        .disabled(isDisabled)
    }

    private func drag(to new: Double) {
        guard new != dragged else { return }
        if let haptic = HASliderHaptics.haptic(from: dragged ?? value, to: new, scale: scale) {
            HADesignSystemEnvironment.current.playHaptic(haptic)
        }
        dragged = new
        onInput?(new)
    }

    private var frontendSlider: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.haDisabled)
                    .frame(height: Self.trackHeight)
                Capsule()
                    .fill(isDisabled ? Color.haDisabledText : Color.haPrimary)
                    .frame(
                        width: Self.thumbSize / 2 + (proxy.size.width - Self.thumbSize) * fraction,
                        height: Self.trackHeight
                    )
                Circle()
                    .fill(isDisabled ? Color.haDisabledText : Color.haPrimary)
                    .frame(width: Self.thumbSize, height: Self.thumbSize)
                    .offset(x: (proxy.size.width - Self.thumbSize) * fraction)
            }
            .frame(height: Self.touchHeight)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        self.drag(to: value(at: drag.location.x, width: proxy.size.width))
                    }
                    .onEnded { drag in
                        dragged = nil
                        onChange(value(at: drag.location.x, width: proxy.size.width))
                    },
                including: isDisabled ? .none : .all
            )
        }
        .frame(height: Self.touchHeight)
        // In its layout the slider is as tall as its track, as in the frontend, which takes the
        // touch target's height back with negative margins: the thumb overhangs.
        .padding(.vertical, -(Self.touchHeight - Self.trackHeight) / 2)
    }
}

#Preview("Platform") {
    Form {
        HASlider(value: 40, label: "Volume") { _ in }
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.three) {
        HASlider(value: 40, label: "Volume") { _ in }
        HASlider(value: 0.25, scale: HASliderScale(min: 0, max: 1, step: 0.01), label: "Position") { _ in }
        HASlider(value: 70, isDisabled: true, label: "Unavailable") { _ in }
    }
    .padding()
}

extension HASlider: FrontendComponent {
    public static var frontendComponentName: String { "ha-slider" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
