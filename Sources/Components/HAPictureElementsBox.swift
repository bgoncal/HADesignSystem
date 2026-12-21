import SwiftUI

/// The box of an ``HAPictureElements`` picture with a ratio: as wide as it is offered, as tall as
/// the ratio makes it, whatever its picture asks for, with the picture filling it.
struct HAPictureElementsBox: Layout {
    /// Width over height.
    let aspectRatio: CGFloat
    /// The width taken where none is offered, that of a card on a phone.
    private static let defaultWidth: CGFloat = 343

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? Self.defaultWidth
        return CGSize(width: width, height: width / max(aspectRatio, 0.01))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            subview.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
        }
    }
}
