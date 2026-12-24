#if !os(watchOS)
import SwiftUI

/// A number of a form: typed in a box with its unit after it, or set on a slider with the box
/// beside it to type it exactly. The SwiftUI counterpart of the frontend's `ha-selector-number`.
///
/// The slider needs both ends: without them the number is typed, whatever the mode asks, as the
/// frontend does.
///
/// In the system's look (``HAComponentStyle``) the number is typed on the label's line, over the slider.
public struct HANumberInput: View {
    @Environment(\.haComponentStyle) private var style
    @Binding private var value: Double?
    @ScaledMetric private var typedWidth: CGFloat = 72
    @State private var text: String
    private let label: String
    private let helper: String?
    private let mode: HANumberInputMode
    private let minimum: Double?
    private let maximum: Double?
    private let step: Double?
    private let unit: String?
    private let placeholder: Double?
    private let isRequired: Bool
    private let isDisabled: Bool

    /// - Parameters:
    ///   - step: How far apart the values the slider stops at are; `nil` for any number (`"any"`),
    ///     which the slider moves through in a hundredth of its range.
    ///   - placeholder: What the slider shows while there is no value yet.
    public init(
        label: String,
        value: Binding<Double?>,
        helper: String? = nil,
        mode: HANumberInputMode = .slider,
        minimum: Double? = nil,
        maximum: Double? = nil,
        step: Double? = 1,
        unit: String? = nil,
        placeholder: Double? = nil,
        isRequired: Bool = false,
        isDisabled: Bool = false
    ) {
        _value = value
        _text = State(initialValue: value.wrappedValue.map(Self.text(of:)) ?? "")
        self.label = label
        self.helper = helper
        self.mode = mode
        self.minimum = minimum
        self.maximum = maximum
        self.step = step
        self.unit = unit
        self.placeholder = placeholder
        self.isRequired = isRequired
        self.isDisabled = isDisabled
    }

    /// Whether the number is typed rather than slid: the frontend's `isBox`.
    public var isBox: Bool {
        mode == .box || minimum == nil || maximum == nil
    }

    /// The step the slider moves by: the step asked for, or for any number the largest of 1, 0.1,
    /// 0.01… that cuts the range in at least a hundred.
    public static func sliderStep(minimum: Double, maximum: Double, step: Double?) -> Double {
        if let step, step > 0 {
            return step
        }
        var sliderStep = 1.0
        let hundredth = (maximum - minimum) / 100
        while sliderStep > hundredth, hundredth > 0 {
            sliderStep /= 10
        }
        return sliderStep
    }

    /// How a number is written in the box: without a decimal point when it is whole.
    public static func text(of number: Double) -> String {
        if number.rounded() == number, abs(number) < 1e15 {
            return String(Int(number))
        }
        return String(number)
    }

    private var textBinding: Binding<String> {
        Binding(
            get: { text },
            set: { newText in
                text = newText
                let trimmed = newText.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
                if trimmed.isEmpty {
                    value = nil
                } else if let number = Double(trimmed) {
                    value = number
                }
            }
        )
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            if isBox {
                HAInput(
                    label: label,
                    text: textBinding,
                    suffix: unit,
                    placeholder: placeholder.map(Self.text(of:)),
                    isRequired: isRequired,
                    type: .number,
                    isDisabled: isDisabled
                )
            } else if let minimum, let maximum, style.isPlatform {
                HAPlatformFieldBox {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                        HStack(spacing: DesignSystem.Spaces.half) {
                            Text(isRequired ? "\(label)*" : label)
                            Spacer(minLength: DesignSystem.Spaces.one)
                            TextField(placeholder.map(Self.text(of:)) ?? "", text: textBinding)
                                .keyboardType(HAInputType.number.keyboardType)
                                .multilineTextAlignment(.trailing)
                                .frame(width: typedWidth)
                                .disabled(isDisabled)
                                .accessibilityLabel(label)
                            if let unit {
                                Text(unit)
                            }
                        }
                        .foregroundStyle(isDisabled ? .secondary : .primary)
                        slider(minimum: minimum, maximum: maximum)
                    }
                }
            } else if let minimum, let maximum {
                Text(isRequired ? "\(label)*" : label)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
                HStack(spacing: DesignSystem.Spaces.two) {
                    slider(minimum: minimum, maximum: maximum)
                    HAInput(label: "", text: textBinding, suffix: unit, type: .number, isDisabled: isDisabled)
                        .frame(width: unit == nil ? 80 : 110)
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
        .onChange(of: value) { newValue in
            // A value set from outside (a reset, a default) shows in the box too, unless it is the
            // one already typed.
            let typed = Double(text.replacingOccurrences(of: ",", with: "."))
            if typed != newValue {
                text = newValue.map(Self.text(of:)) ?? ""
            }
        }
    }

    private func slider(minimum: Double, maximum: Double) -> some View {
        HASlider(
            value: value ?? placeholder ?? minimum,
            scale: HASliderScale(
                min: minimum,
                max: maximum,
                step: Self.sliderStep(minimum: minimum, maximum: maximum, step: step)
            ),
            isDisabled: isDisabled,
            label: label,
            onChange: { newValue in
                value = newValue
                text = Self.text(of: newValue)
            }
        )
    }
}

#Preview("Platform") {
    Form {
        HANumberInput(label: "Port", value: .constant(8123), mode: .box)
        HANumberInput(label: "Brightness", value: .constant(40), minimum: 0, maximum: 100, unit: "%")
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HANumberInput(label: "Port", value: .constant(8123), mode: .box)
        HANumberInput(label: "Brightness", value: .constant(40), minimum: 0, maximum: 100, unit: "%")
        HANumberInput(
            label: "Scan interval",
            value: .constant(nil),
            helper: "How often to poll the device.",
            mode: .box,
            unit: "s",
            isRequired: true
        )
    }
    .padding()
}

extension HANumberInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-selector-number" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
