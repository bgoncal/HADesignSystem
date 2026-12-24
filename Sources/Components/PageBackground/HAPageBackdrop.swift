#if !os(watchOS)
import SwiftUI

/// What is behind a page with the theme's card filter over it: what shows through a see-through
/// card in a theme that blurs behind its cards (`--ha-card-backdrop-filter`).
///
/// A page's background does not move, or moves with the cards, so it is filtered once for the whole
/// page, and each card shows the part it is over. That is the theme's own blur, not a system material close to it, and
/// costs nothing as the page scrolls. The page's own background is all it has: a card over another
/// card does not blur that one.
struct HAPageBackdrop: Equatable {
    /// The page's space.
    static let space = "HAPageBackdrop"
    /// The space of the content that scrolls on the page.
    static let contentSpace = "HAPageBackdropContent"

    let filter: HABackdropFilter
    let picture: UIImage
    /// Where the background is, in the page's space or in its content's.
    let frame: CGRect
    /// Whether that is the content's: the background scrolls with the cards.
    var scrolls = false
}

private struct HAPageBackdropKey: EnvironmentKey {
    static let defaultValue: HAPageBackdrop? = nil
}

extension EnvironmentValues {
    /// The filtered background of the page being drawn. `nil` when its theme has no filter.
    var haPageBackdrop: HAPageBackdrop? {
        get { self[HAPageBackdropKey.self] }
        set { self[HAPageBackdropKey.self] = newValue }
    }
}
#endif
