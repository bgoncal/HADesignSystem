#if !os(watchOS)
import MapKit

/// A circle of ``HAMap`` as MapKit holds it, with what it is a circle of, for its renderer to be
/// drawn from.
final class HAMapCircleOverlay: MKCircle {
    private(set) var circle: HAMapCircle?

    convenience init(_ circle: HAMapCircle) {
        self.init(
            center: CLLocationCoordinate2D(latitude: circle.latitude, longitude: circle.longitude),
            radius: circle.radius
        )
        self.circle = circle
    }
}
#endif
