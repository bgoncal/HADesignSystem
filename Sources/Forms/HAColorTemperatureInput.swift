#if !os(watchOS)
import SwiftUI

/// A colour temperature of a form, on a slider drawn in the colours it goes through, from warm to
/// cold, with the value written beside it. The SwiftUI counterpart of the frontend's
/// `ha-selector-color_temp`, an `ha-labeled-slider` over that gradient.
///
/// The slider moves through kelvin or through mireds, whichever the field is in; the gradient is
/// the same light either way, so mireds, which grow as the light warms, run it backwards.
///
/// In the system's look (``HAComponentStyle``) the same slider stands in a row, in the system's text.
public struct HAColorTemperatureInput: View {
    @Environment(\.haComponentStyle) private var style
    @Binding private var value: Double?
    private let label: String
    private let helper: String?
    private let minimum: Double
    private let maximum: Double
    private let unit: String
    private let isMired: Bool
    private let isDisabled: Bool

    /// - Parameters:
    ///   - isMired: The value is in mireds rather than kelvin.
    ///   - unit: How the value's unit is written after it: "K", "mired".
    public init(
        label: String,
        value: Binding<Double?>,
        helper: String? = nil,
        minimum: Double = HAColorTemperature.defaultMinKelvin,
        maximum: Double = HAColorTemperature.defaultMaxKelvin,
        isMired: Bool = false,
        unit: String = "K",
        isDisabled: Bool = false
    ) {
        _value = value
        self.label = label
        self.helper = helper
        self.minimum = minimum
        self.maximum = maximum
        self.isMired = isMired
        self.unit = unit
        self.isDisabled = isDisabled
    }

    private var gradient: Gradient {
        let kelvinBounds = isMired
            ? (1_000_000 / max(maximum, 1), 1_000_000 / max(minimum, 1))
            : (minimum, maximum)
        let gradient = HAColorTemperature.gradient(minKelvin: kelvinBounds.0, maxKelvin: kelvinBounds.1)
        return isMired ? Gradient(stops: gradient.stops.reversed().map { .init(
            color: $0.color,
            location: 1 - $0.location
        ) }) : gradient
    }

    private var slider: Binding<Double> {
        Binding(
            get: { min(max(value ?? (minimum + maximum) / 2, minimum), maximum) },
            set: { value = $0.rounded() }
        )
    }

    public var body: some View {
        if style.isPlatform {
            platformField
        } else {
            frontendField
        }
    }

    private var platformField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HAPlatformFieldBox {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    HAPlatformLabeledValue(label: label) { _ in
                        Text(verbatim: valueText)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    track
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
        .disabled(isDisabled)
    }

    private var valueText: String {
        value.map { "\(Int($0.rounded())) \(unit)" } ?? ""
    }

    /// The slider over the colours it goes through. It has no `step`, which the system draws a mark
    /// for each of: the binding rounds what it is dragged to.
    private var track: some View {
        ZStack {
            Capsule()
                .fill(LinearGradient(gradient: gradient, startPoint: .leading, endPoint: .trailing))
                .frame(height: 8)
            Slider(value: slider, in: minimum ... max(maximum, minimum + 1))
                .tint(.clear)
                .accessibilityLabel(label)
                .accessibilityValue(valueText)
        }
    }

    private var frontendField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HStack {
                Text(label)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
                Spacer(minLength: DesignSystem.Spaces.one)
                if let value {
                    Text("\(Int(value.rounded())) \(unit)")
                        .haFont(.system(size: 14))
                        .haTextStyle(.secondary)
                        .monospacedDigit()
                }
            }
            track
                .disabled(isDisabled)
                .opacity(isDisabled ? 0.5 : 1)
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }
}

#Preview("Platform") {
    Form {
        HAColorTemperatureInput(label: "Color temperature", value: .constant(4000))
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAColorTemperatureInput(label: "Color temperature", value: .constant(4000))
        HAColorTemperatureInput(
            label: "Color temperature",
            value: .constant(250),
            minimum: 153,
            maximum: 500,
            isMired: true,
            unit: "mired"
        )
    }
    .padding()
}

extension HAColorTemperatureInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-selector-color_temp" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
