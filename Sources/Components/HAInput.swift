#if !os(watchOS)
import SwiftUI

/// A text field as the frontend's forms have it: a filled box with a line under it, and a label
/// that sits in the box until there is something to read, then moves up over it. The SwiftUI
/// counterpart of `ha-input` in its default, Material appearance.
///
/// In the system's look (``HAComponentStyle``) the label is the field's prompt until there is
/// something to read, and small over it from then on; a number sits at the end of its label's line.
public struct HAInput<Start: View, End: View>: View {
    @Environment(\.haComponentStyle) private var style
    @ScaledMetric private var platformHeight: CGFloat = 42
    @FocusState private var isFocused: Bool
    @State private var isRevealed = false
    @Binding private var text: String
    private let label: String
    private let prefix: String?
    private let suffix: String?
    private let placeholder: String?
    private let isRequired: Bool
    private let keepsCase: Bool
    private let type: HAInputType
    private let isDisabled: Bool
    private let start: Start
    private let end: End

    /// - Parameters:
    ///   - prefix: Text ahead of the value that is not part of it and cannot be edited: the
    ///     domain of an entity id.
    ///   - placeholder: What the box shows while it is empty and the label is up.
    ///   - isRequired: Marks the label with the frontend's asterisk.
    ///   - keepsCase: Leaves what is typed as it is typed, for ids and other names a machine
    ///     reads: no capitals, no corrections.
    ///   - start: What leads the box, usually an icon.
    ///   - end: What ends it, usually icon buttons that act on the value.
    ///   - type: What kind of text it takes: the keyboard, what may be filled in, and whether it is
    ///     hidden. A password gets a button that shows it, as the frontend's `password-toggle` does.
    ///   - suffix: Text after the value that is not part of it: a unit.
    public init(
        label: String,
        text: Binding<String>,
        prefix: String? = nil,
        suffix: String? = nil,
        placeholder: String? = nil,
        isRequired: Bool = false,
        keepsCase: Bool = false,
        type: HAInputType = .text,
        isDisabled: Bool = false,
        @ViewBuilder start: () -> Start,
        @ViewBuilder end: () -> End
    ) {
        self.label = label
        _text = text
        self.prefix = prefix
        self.suffix = suffix
        self.placeholder = placeholder
        self.isRequired = isRequired
        self.keepsCase = keepsCase || type.keepsCase
        self.type = type
        self.isDisabled = isDisabled
        self.start = start()
        self.end = end()
    }

    /// The label is up while there is a value under it or the field is being typed in.
    private var isLabelRaised: Bool {
        isFocused || !text.isEmpty || prefix != nil || placeholder != nil
    }

    private var markedLabel: String {
        isRequired && !label.isEmpty ? "\(label)*" : label
    }

    public var body: some View {
        Group {
            if style.isPlatform {
                platformField
            } else {
                frontendField
            }
        }
        .animation(.easeOut(duration: 0.15), value: isLabelRaised)
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = true
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }

    private var frontendField: some View {
        HAFormFieldBox(isFocused: isFocused) {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                start
                    .foregroundStyle(HAFormLabelStyle())
                ZStack(alignment: .leading) {
                    Text(isRequired ? "\(label)*" : label)
                        // The value's size at rest, three quarters of it once raised.
                        .haFont(.system(
                            size: isLabelRaised ? HAFormFieldMetrics.labelFontSize : HAFormFieldMetrics
                                .valueFontSize
                        ))
                        .foregroundStyle(HAFormLabelStyle(isActive: isFocused))
                        .lineLimit(1)
                        .frame(maxHeight: .infinity, alignment: isLabelRaised ? .top : .center)
                        .padding(.top, isLabelRaised ? HAFormFieldMetrics.labelTop : .zero)
                    HStack(spacing: .zero) {
                        if let prefix {
                            Text(prefix)
                                .haSecondaryText()
                        }
                        editableText(prompt: isLabelRaised ? (placeholder ?? "") : "")
                        if let suffix {
                            Text(suffix)
                                .haSecondaryText()
                                .padding(.leading, DesignSystem.Spaces.half)
                        }
                    }
                    .haFont(.system(size: HAFormFieldMetrics.valueFontSize))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, HAFormFieldMetrics.valueTop)
                }
                if type.isSecure {
                    revealButton
                        .foregroundStyle(HAFormLabelStyle())
                }
                end
                    .foregroundStyle(HAFormLabelStyle())
            }
        }
    }

    private var platformField: some View {
        HAPlatformFieldBox {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                start
                    .foregroundStyle(.secondary)
                if type == .number, !label.isEmpty {
                    Text(markedLabel)
                        .foregroundStyle(.primary)
                    platformValue(prompt: placeholder ?? "")
                        .multilineTextAlignment(.trailing)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        if isLabelRaised, !label.isEmpty {
                            HAPlatformLabel(text: markedLabel)
                                .accessibilityHidden(true)
                        }
                        platformValue(prompt: isLabelRaised ? (placeholder ?? "") : markedLabel)
                    }
                    // As tall empty as with its label up, so that nothing moves when it is filled in.
                    .frame(minHeight: label.isEmpty ? nil : platformHeight)
                }
                if type.isSecure {
                    revealButton
                        .foregroundStyle(.secondary)
                }
                end
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func platformValue(prompt: String) -> some View {
        HStack(spacing: .zero) {
            if let prefix {
                Text(prefix)
                    .foregroundStyle(.secondary)
            }
            editableText(prompt: prompt)
                .accessibilityLabel(label)
            if let suffix {
                Text(suffix)
                    .foregroundStyle(.secondary)
                    .padding(.leading, DesignSystem.Spaces.half)
            }
        }
    }

    private func editableText(prompt: String) -> some View {
        Group {
            if type.isSecure, !isRevealed {
                SecureField(prompt, text: $text)
            } else {
                TextField(prompt, text: $text)
            }
        }
        .focused($isFocused)
        .keyboardType(type.keyboardType)
        .textContentType(type.textContentType)
        .textInputAutocapitalization(keepsCase ? .never : .sentences)
        .autocorrectionDisabled(keepsCase)
    }

    private var revealButton: some View {
        Button {
            isRevealed.toggle()
        } label: {
            MaterialDesignIconsImage(icon: isRevealed ? .eyeOffIcon : .eyeIcon, size: 24)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            isRevealed
                ? HADesignSystemEnvironment.current.strings.hidePassword
                : HADesignSystemEnvironment.current.strings.showPassword
        )
    }
}

public extension HAInput where Start == EmptyView, End == EmptyView {
    /// A field with nothing either side of its text.
    init(
        label: String,
        text: Binding<String>,
        prefix: String? = nil,
        suffix: String? = nil,
        placeholder: String? = nil,
        isRequired: Bool = false,
        keepsCase: Bool = false,
        type: HAInputType = .text,
        isDisabled: Bool = false
    ) {
        self.init(
            label: label,
            text: text,
            prefix: prefix,
            suffix: suffix,
            placeholder: placeholder,
            isRequired: isRequired,
            keepsCase: keepsCase,
            type: type,
            isDisabled: isDisabled,
            start: { EmptyView() },
            end: { EmptyView() }
        )
    }
}

public extension HAInput where Start == EmptyView {
    /// A field with something after its text.
    init(
        label: String,
        text: Binding<String>,
        prefix: String? = nil,
        placeholder: String? = nil,
        isRequired: Bool = false,
        keepsCase: Bool = false,
        @ViewBuilder end: () -> End
    ) {
        self.init(
            label: label,
            text: text,
            prefix: prefix,
            placeholder: placeholder,
            isRequired: isRequired,
            keepsCase: keepsCase,
            start: { EmptyView() },
            end: end
        )
    }
}

#Preview("Platform") {
    Form {
        HAInput(label: "Name", text: .constant(""))
        HAInput(label: "Name", text: .constant("Kitchen Lights"))
        HAInput(label: "Entity ID", text: .constant("kitchen_lights"), prefix: "light.", isRequired: true)
        HAInput(label: "Port", text: .constant("8123"), suffix: "port", type: .number)
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAInput(label: "Name", text: .constant(""))
        HAInput(label: "Name", text: .constant("Kitchen Lights"))
        HAInput(label: "Entity ID", text: .constant("kitchen_lights"), prefix: "light.", isRequired: true) {
            MaterialDesignIconsImage(icon: .contentCopyIcon, size: 24)
        }
        HAInput(label: "Password", text: .constant("secret"), type: .password)
        HAInput(label: "Port", text: .constant("8123"), suffix: "port", type: .number)
    }
    .padding()
}

extension HAInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-input" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
