#if !os(watchOS)
import SwiftUI

/// A section while its dashboard is being edited: a dashed outline around its cards, with the section's
/// own buttons on a tab at the top trailing corner. The frontend's `hui-section-edit-mode`.
public struct HASectionEditFrame<Content: View, Toolbar: View>: View {
    @Environment(\.haRadii) private var radii

    private let isAutomatic: Bool
    private let content: Content
    private let toolbar: Toolbar

    private static var toolbarHeight: CGFloat {
        36
    }

    private static var lineWidth: CGFloat {
        2
    }

    /// - Parameter isAutomatic: a section that fills itself, whose outline is solid as its cards are not
    ///   there to be edited.
    public init(
        isAutomatic: Bool = false,
        @ViewBuilder content: () -> Content,
        @ViewBuilder toolbar: () -> Toolbar
    ) {
        self.isAutomatic = isAutomatic
        self.content = content()
        self.toolbar = toolbar()
    }

    public var body: some View {
        VStack(alignment: .trailing, spacing: .zero) {
            HStack(spacing: .zero) {
                toolbar
                    .frame(minWidth: Self.toolbarHeight, minHeight: Self.toolbarHeight)
                    .contentShape(Rectangle())
            }
            .haTextStyle(.primary)
            .background(
                Color.haSecondaryBackground,
                in: UnevenRoundedRectangle(topLeadingRadius: radii.card, topTrailingRadius: radii.card)
            )
            content
                .padding(DesignSystem.Spaces.one)
                .frame(maxWidth: .infinity, minHeight: HAAddCardButton.height, alignment: .top)
                // A frame with only a least height is no taller than what it is offered, even when what it
                // holds is.
                .fixedSize(horizontal: false, vertical: true)
                .overlay {
                    UnevenRoundedRectangle(
                        topLeadingRadius: radius,
                        bottomLeadingRadius: radius,
                        bottomTrailingRadius: radius
                    )
                    .stroke(Color.haDivider, style: stroke)
                    .padding(Self.lineWidth / 2)
                    .allowsHitTesting(false)
                }
        }
    }

    private var radius: CGFloat {
        radii(HASectionPanel<Content>.cornerRadius, for: "ha-section-border-radius")
    }

    private var stroke: StrokeStyle {
        StrokeStyle(lineWidth: Self.lineWidth, dash: isAutomatic ? [] : [6, 4])
    }
}

#Preview {
    HASectionEditFrame {
        HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
    } toolbar: {
        MaterialDesignIconsImage(icon: .dragIcon, size: 20)
        MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 20)
    }
    .padding()
}

extension HASectionEditFrame: FrontendComponent {
    public static var frontendComponentName: String { "hui-section-edit-mode" }
    public static var frontendComponentVersion: String { "2026-12-23" }
}
#endif
