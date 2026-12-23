#if !os(watchOS)
import SwiftUI

/// A card, or a badge, while its dashboard is being edited: what it shows with an outline around it and
/// the control that edits it on its corner. The card itself no longer answers, a tap on it is `onTap`.
/// The frontend's `hui-card-edit-mode`, which shows its controls under the pointer; a finger has none,
/// so here they always show.
public struct HACardEditFrame<Content: View, Corner: View>: View {
    @Environment(\.haRadii) private var radii

    private let cornerRadius: CGFloat?
    private let overhang: CGFloat
    private let onTap: (() -> Void)?
    private let content: Content
    private let corner: Corner

    /// - Parameters:
    ///   - cornerRadius: the corners of what is outlined, those of a card unless given.
    ///   - overhang: how far the control on the corner reaches outside the card.
    ///   - onTap: what a tap on the card does, `nil` for one that only its corner acts on.
    public init(
        cornerRadius: CGFloat? = nil,
        overhang: CGFloat = 6,
        onTap: (() -> Void)?,
        @ViewBuilder content: () -> Content,
        @ViewBuilder corner: () -> Corner
    ) {
        self.cornerRadius = cornerRadius
        self.overhang = overhang
        self.onTap = onTap
        self.content = content()
        self.corner = corner()
    }

    public var body: some View {
        framed
            .overlay(alignment: .topTrailing) {
                corner
                    .offset(x: overhang, y: -overhang)
            }
    }

    @ViewBuilder
    private var framed: some View {
        if let onTap {
            Button(action: onTap) { outlined }
                .buttonStyle(.plain)
        } else {
            outlined
        }
    }

    private var outlined: some View {
        content
            .allowsHitTesting(false)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius ?? radii.card)
                    .strokeBorder(Color.haDivider, lineWidth: 1)
            }
            .contentShape(Rectangle())
    }
}

#Preview {
    HACardEditFrame {} content: {
        HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
    } corner: {
        HAEditCornerLabel()
    }
    .padding()
}

extension HACardEditFrame: FrontendComponent {
    public static var frontendComponentName: String {
        "hui-card-edit-mode"
    }

    public static var frontendComponentVersion: String {
        "2026-12-23"
    }
}
#endif
