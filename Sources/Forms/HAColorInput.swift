#if !os(watchOS)
import SwiftUI

/// A colour of a form, as red, green and blue: a swatch of it in the field's box, which opens the
/// system's colour picker. The SwiftUI counterpart of the frontend's `ha-selector-color_rgb`, whose
/// colour input opens the browser's own picker.
///
/// In the system's look (``HAComponentStyle``) it is the system's colour picker with its label.
public struct HAColorInput: View {
    @Environment(\.haComponentStyle) private var style
    @Binding private var value: [Int]?
    private let label: String
    private let helper: String?
    private let isDisabled: Bool

    /// - Parameter value: The colour as `[red, green, blue]`, each from 0 to 255.
    public init(label: String, value: Binding<[Int]?>, helper: String? = nil, isDisabled: Bool = false) {
        self.label = label
        _value = value
        self.helper = helper
        self.isDisabled = isDisabled
    }

    /// The colour of a red, green and blue triple, black when it is not one.
    public static func color(of rgb: [Int]?) -> Color {
        guard let rgb, rgb.count == 3 else {
            return .black
        }
        return Color(red: Double(rgb[0]) / 255, green: Double(rgb[1]) / 255, blue: Double(rgb[2]) / 255)
    }

    /// The red, green and blue of a colour, each from 0 to 255.
    public static func rgb(of color: Color) -> [Int] {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: nil)
        return [red, green, blue].map { Swift.min(Swift.max(Int(($0 * 255).rounded()), 0), 255) }
    }

    /// How the colour is written: `#RRGGBB`.
    public static func hex(of rgb: [Int]) -> String {
        "#" + rgb.map { String(format: "%02X", $0) }.joined()
    }

    private var color: Binding<Color> {
        Binding(
            get: { Self.color(of: value) },
            set: { value = Self.rgb(of: $0) }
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
                ColorPicker(selection: color, supportsOpacity: false) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                        if let value {
                            Text(Self.hex(of: value))
                                .font(.footnote.monospaced())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
        .disabled(isDisabled)
    }

    private var frontendField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HAFormFieldBox {
                HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .haFont(.system(size: HAFormFieldMetrics.labelFontSize))
                            .foregroundStyle(HAFormLabelStyle())
                        Text(value.map(Self.hex(of:)) ?? "")
                            .haFont(.system(size: HAFormFieldMetrics.valueFontSize, design: .monospaced))
                            .haTextStyle(.primary)
                    }
                    Spacer(minLength: .zero)
                    ColorPicker(label, selection: color, supportsOpacity: false)
                        .labelsHidden()
                }
            }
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
        HAColorInput(label: "Color", value: .constant([255, 160, 0]))
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAColorInput(label: "Color", value: .constant([255, 160, 0]))
        HAColorInput(label: "Accent", value: .constant(nil), helper: "Used for the badge.")
    }
    .padding()
}

extension HAColorInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-selector-color_rgb" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
