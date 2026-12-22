#if !os(watchOS)
import UIKit

/// A place as ``HAMap`` draws it: the place, with its colour as it is on this map. Two are equal
/// when nothing the map shows of them differs, however the places they are of were made, so a map
/// handed the places it already shows has nothing to change (see ``HAMapChanges``).
struct HAMapDrawnPlace: Identifiable, Equatable {
    let place: HAMapPlace
    let color: HAMapColor

    var id: String {
        place.id
    }

    init(place: HAMapPlace, color: HAMapColor) {
        self.place = place
        self.color = color
    }

    /// - Parameter traits: the map's: its colour scheme, and its theme where it has one.
    init(_ place: HAMapPlace, in traits: UITraitCollection) {
        self.init(place: place, color: HAMapColor(place.color, in: traits))
    }

    static func == (lhs: HAMapDrawnPlace, rhs: HAMapDrawnPlace) -> Bool {
        lhs.color == rhs.color && lhs.place.isSame(asApartFromColor: rhs.place)
    }
}
#endif
