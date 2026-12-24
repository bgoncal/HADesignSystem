#if !os(watchOS)
@testable import HADesignSystemKit
import HAIconicKit
import Testing
import UIKit

/// The bitmaps behind the Material Design icons.
@MainActor
struct MaterialDesignIconsImageTests {
    @Test("A glyph is a template of its own, for the menus that ignore SwiftUI's rendering mode")
    func isTemplate() {
        let image = MaterialDesignIconsImage.image(for: .homeIcon, size: 24)

        #expect(image.renderingMode == .alwaysTemplate)
    }

    @Test("A glyph is drawn once for its size")
    func isCached() {
        let first = MaterialDesignIconsImage.image(for: .homeIcon, size: 24)

        #expect(MaterialDesignIconsImage.image(for: .homeIcon, size: 24) === first)
        #expect(MaterialDesignIconsImage.image(for: .homeIcon, size: 20) !== first)
    }
}
#endif
