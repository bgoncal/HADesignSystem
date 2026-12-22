#if !os(watchOS)
import SwiftUI
import UIKit

/// The pictures of a map's markers, each look drawn once: a picture is what MapKit moves for free
/// as the map moves, and drawing one (a SwiftUI view, its icon out of the icon font, its shadows)
/// is too much to do while the map is moving.
///
/// The pictures are of one colour scheme and one scale, and are dropped when either changes.
@MainActor
final class HAMapMarkerImageCache {
    /// Room around a marker's picture for its shadows.
    static let shadowMargin: CGFloat = 4

    private var images: [HAMapMarkerLook: UIImage] = [:]
    private var colorScheme = ColorScheme.light
    private var scale: CGFloat = 0
    /// How many pictures have been drawn so far.
    private(set) var drawCount = 0

    /// How many pictures are held.
    var count: Int {
        images.count
    }

    func image(for look: HAMapMarkerLook, colorScheme: ColorScheme, scale: CGFloat) -> UIImage {
        if colorScheme != self.colorScheme || scale != self.scale {
            images = [:]
            self.colorScheme = colorScheme
            self.scale = scale
        }
        if let image = images[look] {
            return image
        }
        let renderer = ImageRenderer(
            content: look.marker
                .padding(Self.shadowMargin)
                .environment(\.colorScheme, colorScheme)
        )
        renderer.scale = scale
        let image = renderer.uiImage ?? UIImage()
        drawCount += 1
        images[look] = image
        return image
    }
}
#endif
