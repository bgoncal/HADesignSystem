#if !os(watchOS)
import MapKit

/// A place of ``HAMap`` as MapKit holds it: moved by changing its coordinate, which MapKit
/// observes.
final class HAMapPlaceAnnotation: NSObject, MKAnnotation {
    var drawn: HAMapDrawnPlace
    @objc dynamic var coordinate: CLLocationCoordinate2D

    var place: HAMapPlace {
        drawn.place
    }

    var title: String? {
        place.name
    }

    init(_ drawn: HAMapDrawnPlace) {
        self.drawn = drawn
        self.coordinate = CLLocationCoordinate2D(latitude: drawn.place.latitude, longitude: drawn.place.longitude)
    }
}
#endif
