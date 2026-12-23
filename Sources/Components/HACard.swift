#if !os(watchOS)
import SwiftUI

/// The surface every dashboard card sits on: the card background, a hairline border and a 12pt
/// radius. The SwiftUI counterpart of the frontend's `ha-card`.
///
/// A theme changes that surface through the variables `ha-card` reads: its background
/// (`--ha-card-background`), radius (`--ha-card-border-radius`), border (`--ha-card-border-width`,
/// `--ha-card-border-color`), shadow (`--ha-card-box-shadow`) and what it does to the page behind it
/// (`--ha-card-backdrop-filter`, see `haPageBackground(_:)`). Without them it is drawn as above.
///
/// Distinct from ``CardView``, which predates it and is what the app's settings screens use — that
/// one has an 8pt radius, a different border colour and no background of its own. They should be
/// folded together once the dashboard cards land; until then this is the one that matches the
/// frontend, and `CardView` is left alone rather than restyled under its existing call sites.
public struct HACard<Content: View>: View {
    private let header: String?
    private let raised: Bool
    private let content: Content
    @Environment(\.haCardFillsHeight) private var fillsHeight
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    /// - Parameter raised: Drops the border for a shadow, the frontend's `raised` attribute.
    public init(header: String? = nil, raised: Bool = false, @ViewBuilder content: () -> Content) {
        self.header = header
        self.raised = raised
        self.content = content()
    }

    public var body: some View {
        // The theme of this part of the screen, else the app's.
        let surface = HACardSurface(palette: palette ?? HAThemeStore.current, isDark: colorScheme == .dark)
        let shape = HACardShape(cornerRadius: surface.cornerRadius)
        VStack(alignment: .leading, spacing: .zero) {
            if let header {
                Text(header)
                    .font(DesignSystem.Font.title2)
                    .padding(.horizontal, DesignSystem.Spaces.two)
                    .padding(.top, DesignSystem.Spaces.oneAndHalf)
                    .padding(.bottom, DesignSystem.Spaces.two)
            }
            content
        }
        .haThemedText()
        // A dashboard grid offers a card the rows it was given; anywhere else the card hugs its
        // content, which is what a minimum-only or unbounded proposal would otherwise stretch.
        .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil, alignment: .topLeading)
        .background {
            HAPageBackdropView(filter: surface.backdropFilter)
            surface.background
            if !surface.insetShadows.isEmpty {
                HACardShadows(shadows: surface.insetShadows, cornerRadius: surface.cornerRadius, placement: .inside)
            }
        }
        .clipShape(shape)
        .overlay {
            if !raised, surface.borderWidth > 0 {
                shape.strokeBorder(surface.border, lineWidth: surface.borderWidth)
            }
        }
        .background {
            if !surface.outerShadows.isEmpty {
                HACardShadows(shadows: surface.outerShadows, cornerRadius: surface.cornerRadius, placement: .around)
            }
        }
        // The card's own shadow, when the theme has none to say: the frontend's for `raised`.
        .shadow(
            color: raised && surface.shadows == nil ? .black.opacity(0.2) : .clear,
            radius: raised && surface.shadows == nil ? 3 : 0,
            y: raised && surface.shadows == nil ? 1 : 0
        )
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HACard {
            Text("Card content").padding()
        }
        HACard(header: "With a header") {
            Text("Card content").padding()
        }
        HACard(raised: true) {
            Text("Raised").padding()
        }
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HACard: FrontendComponent {
    public static var frontendComponentName: String { "ha-card" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
