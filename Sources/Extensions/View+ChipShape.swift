#if !os(watchOS)
import SwiftUI

extension View {
    /// The Material 3 chip box the frontend's three chip elements share — `ha-assist-chip`,
    /// `ha-filter-chip` and `ha-input-chip`: 32pt tall, a 1pt outline in the divider colour, and a
    /// 14pt label.
    ///
    /// Shared so `HAAssistChip`, `HAFilterChip` and `HAInputChip` cannot drift apart in the metrics
    /// they are supposed to have in common — they differ only in corner radius and fill.
    func haChipShape(cornerRadius: CGFloat, background: Color, showsOutline: Bool) -> some View {
        modifier(HAChipShape(cornerRadius: cornerRadius, background: background, showsOutline: showsOutline))
    }
}

private struct HAChipShape: ViewModifier {
    @Environment(\.haRadii) private var radii
    let cornerRadius: CGFloat
    let background: Color
    let showsOutline: Bool

    func body(content: Content) -> some View {
        content
            .haFont(.system(size: 14))
            .foregroundStyle(Color(uiColor: .label))
            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
            .frame(height: 32)
            .background(background)
            .overlay(
                RoundedRectangle(cornerRadius: radii(cornerRadius))
                    .strokeBorder(
                        showsOutline ? Color.haDivider : .clear,
                        lineWidth: DesignSystem.Border.Width.default
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: radii(cornerRadius)))
    }
}
#endif
