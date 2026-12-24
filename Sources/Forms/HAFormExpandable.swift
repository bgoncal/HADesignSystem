#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A section of a form that folds away: an outlined panel whose header has the section's icon,
/// title and what it is for, over its fields. The SwiftUI counterpart of the frontend's
/// `ha-form-expandable`, an outlined `ha-expansion-panel`.
///
/// In the system's look (``HAComponentStyle``) it is the system's disclosure group, whose fields are rows of
/// their own inside a `Form`.
public struct HAFormExpandable<Content: View>: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.haRadii) private var radii
    @State private var isExpanded: Bool
    private let title: String
    private let description: String?
    private let icon: MaterialDesignIcons?
    private let content: Content

    public init(
        title: String,
        description: String? = nil,
        icon: MaterialDesignIcons? = nil,
        isExpanded: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        _isExpanded = State(initialValue: isExpanded)
        self.title = title
        self.description = description
        self.icon = icon
        self.content = content()
    }

    public var body: some View {
        if style.isPlatform {
            platformField
        } else {
            frontendField
        }
    }

    @ViewBuilder
    private var platformField: some View {
        if style == .platformRow {
            DisclosureGroup(isExpanded: $isExpanded) {
                content
            } label: {
                platformLabel
            }
        } else {
            HAPlatformFieldBox {
                DisclosureGroup(isExpanded: $isExpanded) {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        content
                    }
                    .padding(.top, DesignSystem.Spaces.one)
                    .frame(maxWidth: .infinity, alignment: .leading)
                } label: {
                    platformLabel
                }
            }
        }
    }

    private var platformLabel: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            if let icon {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(Color.haPrimary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    // `.primary` is a shade of the tint inside the group's button.
                    .foregroundStyle(Color.primary)
                if let description, !description.isEmpty {
                    Text(description)
                        .font(.footnote)
                        .foregroundStyle(Color.secondary)
                }
            }
            .multilineTextAlignment(.leading)
        }
    }

    private var frontendField: some View {
        let strings = HADesignSystemEnvironment.current.strings
        return VStack(alignment: .leading, spacing: .zero) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: DesignSystem.Spaces.two) {
                    if let icon {
                        MaterialDesignIconsImage(icon: icon, size: 24)
                            .foregroundStyle(HAFormLabelStyle())
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .haFont(.system(size: 16, weight: .medium))
                            .haTextStyle(.primary)
                        if let description, !description.isEmpty {
                            Text(description)
                                .haFont(.system(size: 14))
                                .haTextStyle(.secondary)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: .zero)
                    MaterialDesignIconsImage(icon: .chevronDownIcon, size: 24)
                        .foregroundStyle(HAFormLabelStyle())
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
                .frame(minHeight: 48)
                .padding(.vertical, DesignSystem.Spaces.one)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(isExpanded ? strings.collapsibleViewCollapse : strings.collapsibleViewExpand)
            if isExpanded {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    content
                }
                .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
                .padding(.top, DesignSystem.Spaces.half)
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
                .strokeBorder(Color.haDivider, lineWidth: 1)
        }
    }
}

#Preview("Platform") {
    Form {
        HAFormExpandable(title: "Network", icon: .cogIcon, isExpanded: true) {
            HAInput(label: "Host", text: .constant("192.168.1.20"), type: .url)
            HASwitchField(label: "Use SSL", isOn: .constant(true))
        }
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAFormExpandable(title: "Advanced options", description: "Change these only if needed.", icon: .cogIcon) {
            HAInput(label: "Timeout", text: .constant("10"), suffix: "s", type: .number)
        }
        HAFormExpandable(title: "Network", isExpanded: true) {
            HAInput(label: "Host", text: .constant("192.168.1.20"), type: .url)
            HASwitchField(label: "Use SSL", isOn: .constant(true))
        }
    }
    .padding()
}

extension HAFormExpandable: FrontendComponent {
    public static var frontendComponentName: String { "ha-form-expandable" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
