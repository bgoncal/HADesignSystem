#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// A small glass handle at the leading edge of a page that fills the screen and has no bar of its
/// own to put a button in: a web page drawn edge to edge. It says what it does when it appears,
/// then folds to its icon so it covers as little of the page as it can.
///
/// Place it in an `.overlay(alignment: .leading)`: halfway down the edge it is clear of a page's
/// own toolbar at the top, and of its sheets and floating button at the bottom.
///
/// Frontend counterpart: none. The frontend's pages have their own toolbar.
public struct HAEdgeHandle: View {
    private static let size = CGSize(width: 32, height: 52)

    private let title: String
    private let icon: Image
    private let foldsAfter: TimeInterval?
    private let action: () -> Void
    @State private var showsTitle: Bool

    /// - Parameters:
    ///   - title: what a tap does; read by VoiceOver once it is folded as well.
    ///   - showsTitle: whether the title is shown at first.
    ///   - foldsAfter: how many seconds the title stays; `nil` keeps it as it is.
    public init(
        _ title: String,
        icon: Image,
        showsTitle: Bool = true,
        foldsAfter: TimeInterval? = 3,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.foldsAfter = foldsAfter
        self.action = action
        _showsTitle = State(initialValue: showsTitle)
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.one) {
                icon
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: Self.size.width)
                if showsTitle {
                    Text(title)
                        .haFont(.subheadline)
                        .lineLimit(1)
                        .padding(.trailing, DesignSystem.Spaces.two)
                }
            }
            .frame(minHeight: Self.size.height)
            .foregroundStyle(Color.haPrimary)
            .haGlassBackground(in: shape)
            // Wider than what is drawn, for a finger.
            .padding(.trailing, DesignSystem.Spaces.one)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .task {
            guard showsTitle, let foldsAfter else {
                return
            }
            try? await Task.sleep(nanoseconds: UInt64(foldsAfter * 1_000_000_000))
            guard !Task.isCancelled else {
                return
            }
            withAnimation(.easeInOut) {
                showsTitle = false
            }
        }
    }

    /// Flat against the edge, round towards the page.
    private var shape: some Shape {
        UnevenRoundedRectangle(
            bottomTrailingRadius: DesignSystem.CornerRadius.two,
            topTrailingRadius: DesignSystem.CornerRadius.two,
            style: .continuous
        )
    }
}

#Preview {
    Color(white: 0.9)
        .ignoresSafeArea()
        .overlay(alignment: .leading) {
            HAEdgeHandle("Use native editor", icon: Image(systemSymbol: .iphone)) {}
        }
}
#endif
