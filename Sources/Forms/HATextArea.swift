#if !os(watchOS)
import SwiftUI

/// Text over several lines, in the box the frontend's forms give a field: the label over it once
/// there is something to read, the box growing with what is written. The SwiftUI counterpart of
/// `ha-textarea`, which the frontend's text selector draws when it is `multiline`.
///
/// In the system's look (``HAComponentStyle``) it is a field of the system that grows, under its label.
public struct HATextArea: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.haComponentStyle) private var style

    @FocusState private var isFocused: Bool
    @Binding private var text: String
    private let label: String
    private let placeholder: String?
    private let isRequired: Bool
    private let isDisabled: Bool

    public init(
        label: String,
        text: Binding<String>,
        placeholder: String? = nil,
        isRequired: Bool = false,
        isDisabled: Bool = false
    ) {
        self.label = label
        _text = text
        self.placeholder = placeholder
        self.isRequired = isRequired
        self.isDisabled = isDisabled
    }

    /// How tall the box is for a text: three lines at least, then a line more for each line of it.
    static func height(of text: String) -> CGFloat {
        let lines = max(3, text.components(separatedBy: "\n").count)
        return HAFormFieldMetrics.labelTop + 13 + DesignSystem.Spaces.half + CGFloat(lines) * 17
            + DesignSystem.Spaces.oneAndHalf
    }

    private var isLabelRaised: Bool {
        isFocused || !text.isEmpty || placeholder != nil
    }

    public var body: some View {
        Group {
            if style.isPlatform {
                platformField
            } else {
                frontendField
            }
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }

    private var platformField: some View {
        HAPlatformFieldBox {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HAPlatformLabel(text: isRequired ? "\(label)*" : label)
                TextField(placeholder ?? "", text: $text, axis: .vertical)
                    .lineLimit(3...)
                    .focused($isFocused)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityLabel(label)
            }
        }
    }

    private var frontendField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            Text(isRequired ? "\(label)*" : label)
                .haFont(.system(
                    size: isLabelRaised ? HAFormFieldMetrics.labelFontSize : HAFormFieldMetrics.valueFontSize
                ))
                .foregroundStyle(HAFormLabelStyle(isActive: isFocused))
                .lineLimit(1)
            ZStack(alignment: .topLeading) {
                // What is written, drawn as text while the field is not being typed in, and what
                // sizes the box: three lines at least, as the frontend's `rows="3"`.
                Text(text.isEmpty ? "\n\n" : (text.hasSuffix("\n") ? text + " " : text))
                    .haTextStyle(.primary)
                    .frame(maxWidth: .infinity, minHeight: 54, alignment: .topLeading)
                    .opacity(isFocused || text.isEmpty ? 0 : 1)
                    .accessibilityHidden(true)
                TextField(isLabelRaised ? (placeholder ?? "") : "", text: $text, axis: .vertical)
                    .focused($isFocused)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .opacity(isFocused || text.isEmpty ? 1 : 0.02)
            }
            .haFont(.system(size: HAFormFieldMetrics.valueFontSize))
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.top, HAFormFieldMetrics.labelTop)
        .padding(.bottom, DesignSystem.Spaces.oneAndHalf)
        // As tall as its lines, three at least: what the box would grow to by itself only once it
        // is on screen, which a picture of it taken before is not.
        .frame(maxWidth: .infinity, minHeight: Self.height(of: text), alignment: .topLeading)
        .background(Color.haFormBackground)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isFocused ? Color.haPrimary : Color.haBorderNeutralLoud)
                .frame(height: isFocused ? 2 : 1)
        }
        .clipShape(TopRoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.half)))
        .animation(.easeOut(duration: 0.15), value: isLabelRaised)
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = true
        }
    }
}

#Preview("Platform") {
    Form {
        HATextArea(label: "Description", text: .constant("The front door was left open."))
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HATextArea(label: "Description", text: .constant(""))
        HATextArea(
            label: "Message",
            text: .constant("The front door was left open.\nClose it before leaving."),
            isRequired: true
        )
    }
    .padding()
}

extension HATextArea: FrontendComponent {
    public static var frontendComponentName: String { "ha-textarea" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
