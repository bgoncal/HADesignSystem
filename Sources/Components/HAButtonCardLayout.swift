#if !os(watchOS)
import SwiftUI

/// How `hui-button-card` sets out its icon and its words: one under the other in the middle of the
/// card, the icon two fifths of the card's width. Given a height (a card a number of rows tall in a
/// grid), the card is that tall and the icon gives up what the words need, as the frontend's
/// `ha-state-icon` shrinks in its flex column, rather than the card growing out of its rows.
///
/// The first subview is the icon, which draws at whatever square it is offered; the others are the
/// lines of text, at their own height.
struct HAButtonCardLayout: Layout {
    /// Whether the first subview is the icon.
    let hasIcon: Bool
    /// Whether the card is as tall as it is offered (a dashboard grid's rows), rather than as tall
    /// as its icon and words.
    let fillsHeight: Bool

    /// The space between the icon and the words (`ha-state-icon + span { margin-top: 8px }`).
    private let iconSpacing = DesignSystem.Spaces.one
    /// The words keep this far from the card's sides.
    private let textInset = DesignSystem.Spaces.one
    /// The largest the icon grows on a wide card, where two fifths of it would no longer read as an
    /// icon.
    private let largestIcon: CGFloat = 96

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? largestIcon / 0.4
        let metrics = metrics(width: width, height: fillsHeight ? proposal.height : nil, subviews: subviews)
        return CGSize(width: width, height: metrics.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let metrics = metrics(width: bounds.width, height: fillsHeight ? bounds.height : nil, subviews: subviews)
        // The column sits in the middle of the card, as `justify-content: center` puts it.
        var y = bounds.minY + max(0, (bounds.height - metrics.contentHeight) / 2)
        for (index, subview) in subviews.enumerated() {
            if hasIcon, index == 0 {
                subview.place(
                    at: CGPoint(x: bounds.midX, y: y),
                    anchor: .top,
                    proposal: ProposedViewSize(width: metrics.icon, height: metrics.icon)
                )
                y += metrics.icon + (subviews.count > 1 ? iconSpacing : 0)
            } else {
                let height = metrics.textHeights[index]
                subview.place(
                    at: CGPoint(x: bounds.midX, y: y),
                    anchor: .top,
                    proposal: ProposedViewSize(width: max(0, bounds.width - 2 * textInset), height: height)
                )
                y += height
            }
        }
    }

    private struct Metrics {
        let icon: CGFloat
        /// The height of each subview that is text, zero for the icon.
        let textHeights: [CGFloat]
        let contentHeight: CGFloat
        let height: CGFloat
    }

    private func metrics(width: CGFloat, height proposedHeight: CGFloat?, subviews: Subviews) -> Metrics {
        // `padding: 4% 0`: a percentage of the card's width, above and below.
        let padding = width * 0.04
        let textWidth = max(0, width - 2 * textInset)
        let textHeights = subviews.indices.map { index in
            hasIcon && index == 0
                ? 0
                : subviews[index].sizeThatFits(ProposedViewSize(width: textWidth, height: nil)).height
        }
        let text = textHeights.reduce(0, +)
        let spacing = hasIcon && subviews.count > 1 ? iconSpacing : 0
        let preferredIcon = hasIcon ? min(width * 0.4, largestIcon) : 0
        guard let proposedHeight, proposedHeight.isFinite else {
            let content = preferredIcon + spacing + text
            return Metrics(
                icon: preferredIcon,
                textHeights: textHeights,
                contentHeight: content,
                height: content + 2 * padding
            )
        }
        // `max-height: 80%`, and no more than what is left once the words have their lines.
        let icon = hasIcon
            ? max(0, min(preferredIcon, proposedHeight * 0.8, proposedHeight - 2 * padding - spacing - text))
            : 0
        return Metrics(
            icon: icon,
            textHeights: textHeights,
            contentHeight: icon + spacing + text,
            height: proposedHeight
        )
    }
}
#endif
