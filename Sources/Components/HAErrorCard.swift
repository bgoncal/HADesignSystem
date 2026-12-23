#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The card a dashboard shows in place of one it could not build: the severity's icon and what went
/// wrong, on the card washed with the severity's colour. The SwiftUI counterpart of the frontend's
/// `hui-error-card`.
///
/// Takes the place of the broken card rather than being hidden, because a card that silently
/// vanishes is harder to diagnose than one that says what went wrong.
public struct HAErrorCard: View {
    @Environment(\.haRadii) private var radii

    /// How bad it is. The frontend's `severity`, which picks the icon and the tint.
    public enum Severity: Sendable {
        case warning
        case error

        var color: Color {
            switch self {
            case .warning: .haWarningColor
            case .error: .haErrorColor
            }
        }

        var icon: MaterialDesignIcons {
            switch self {
            case .warning: .alertOutlineIcon
            case .error: .alertCircleOutlineIcon
            }
        }
    }

    private let title: String
    private let message: String?
    private let severity: Severity
    private let showsTitle: Bool

    /// - Parameters:
    ///   - message: The detail behind the failure. The frontend shows this only in preview, where
    ///     the person seeing it is the one editing the card; elsewhere the title alone is shown.
    ///   - showsTitle: `false` draws the icon alone, centred: what a user who is not an
    ///     administrator sees, as they cannot fix it.
    public init(title: String, message: String? = nil, severity: Severity = .error, showsTitle: Bool = true) {
        self.title = title
        self.message = message
        self.severity = severity
        self.showsTitle = showsTitle
    }

    private static var cornerRadius: CGFloat { DesignSystem.CornerRadius.oneAndHalf }

    public var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            // `.header`: the icon and the title, `--ha-space-2` apart, 16 from the edges.
            HStack(spacing: DesignSystem.Spaces.one) {
                if !showsTitle {
                    Spacer(minLength: .zero)
                }
                MaterialDesignIconsImage(icon: severity.icon, size: 24)
                    .foregroundStyle(severity.color)
                if showsTitle {
                    Text(title)
                        .haFont(.body.weight(.bold))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Spacer(minLength: .zero)
            }
            .padding(DesignSystem.Spaces.two)
            if let message {
                Text(message)
                    .haFont(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // `ha-card::after`: the card, borderless, washed with the severity's colour at 12%.
        .haThemedText()
        .background(Color.haCardBackground)
        .overlay(severity.color.opacity(0.12).allowsHitTesting(false))
        .clipShape(RoundedRectangle(cornerRadius: radii(Self.cornerRadius)))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(title))
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAErrorCard(title: "Configuration error")
        HAErrorCard(
            title: "Configuration error",
            message: "Entity not found: sensor.kitchen_temperature"
        )
        HAErrorCard(title: "Configuration warning", severity: .warning)
        HAErrorCard(title: "Configuration error", showsTitle: false)
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAErrorCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-error-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
