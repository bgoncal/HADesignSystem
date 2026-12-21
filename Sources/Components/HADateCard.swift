#if !os(watchOS)
import SwiftUI

/// Today's date, written large in the middle of a card, under a title if it has one. The SwiftUI
/// counterpart of the frontend's `hui-date-card`.
public struct HADateCard: View {
    private let title: String?
    private let text: String
    private let size: HADateCardSize
    private let hasBackground: Bool

    /// - Parameters:
    ///   - text: The date, already written out; a new line in it breaks it there.
    ///   - hasBackground: `false` draws the words alone, without the card: `no_background`.
    public init(title: String? = nil, text: String, size: HADateCardSize = .small, hasBackground: Bool = true) {
        self.title = title
        self.text = text
        self.size = size
        self.hasBackground = hasBackground
    }

    /// `--ha-font-size-m`, `-l` and `-2xl`.
    private var titleSize: CGFloat {
        switch size {
        case .small: 14
        case .medium: 16
        case .large: 24
        }
    }

    /// `--ha-font-size-xl`, `-3xl` and `-5xl`.
    private var textSize: CGFloat {
        switch size {
        case .small: 20
        case .medium: 28
        case .large: 40
        }
    }

    public var body: some View {
        let content = VStack(spacing: size == .small ? 6 : DesignSystem.Spaces.oneAndHalf) {
            if let title {
                Text(title)
                    .font(.system(size: titleSize))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            Text(text)
                .font(.system(size: textSize, weight: .medium))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
        }
        .foregroundStyle(Color(uiColor: .label))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // `.date-wrapper`: 6 by 8 small, 16 all round larger.
        .padding(.vertical, size == .small ? 6 : DesignSystem.Spaces.two)
        .padding(.horizontal, size == .small ? DesignSystem.Spaces.one : DesignSystem.Spaces.two)
        .accessibilityElement(children: .combine)
        if hasBackground {
            HACard { content }
        } else {
            content
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HADateCard(text: "Wednesday, December 16")
        HADateCard(title: "Today", text: "Wednesday, December 16", size: .medium)
        HADateCard(title: "Today", text: "Wednesday\nDecember 16", size: .large)
        HADateCard(text: "16/12/2026", hasBackground: false)
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HADateCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-date-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
