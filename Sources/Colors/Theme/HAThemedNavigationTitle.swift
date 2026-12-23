#if !os(watchOS)
import SwiftUI
import UIKit

/// Gives the title, large title and subtitle of the navigation bar over a page a colour, which
/// SwiftUI has no way to ask for: it finds the page this is part of and sets the colour in the
/// appearance of that page's own navigation item, so the pages before and after keep theirs. The
/// bar's background, buttons and glass stay the system's.
struct HAThemedNavigationTitle: UIViewControllerRepresentable {
    /// `nil` gives the page the bar's own appearance back.
    let color: UIColor?

    func makeUIViewController(context: Context) -> HAThemedNavigationTitleController {
        HAThemedNavigationTitleController(color: color)
    }

    func updateUIViewController(_ controller: HAThemedNavigationTitleController, context: Context) {
        controller.color = color
    }
}
#endif
