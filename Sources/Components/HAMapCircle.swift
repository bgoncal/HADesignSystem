#if !os(watchOS)
/// A circle ``HAMap`` draws on the ground: a zone's radius, or how far off the selected entity's
/// position may be. A value, so that the circles a map has can be compared with the ones it should
/// have and only those that differ are replaced (see ``HAMapChanges``).
struct HAMapCircle: Identifiable, Equatable {
    /// The accuracy an entity is drawn with when it reports none.
    static let defaultAccuracy: Double = 2.5
    /// The accuracy up to which an entity's circle is a fill with no edge.
    static let edgelessAccuracy: Double = 10

    /// Its place's.
    let id: String
    let latitude: Double
    let longitude: Double
    /// In metres.
    let radius: Double
    let color: HAMapColor
    /// Whether it has an edge around its fill.
    let hasEdge: Bool

    /// Zones' radii where they are shown, and the selected entity's accuracy.
    static func circles(for places: [HAMapDrawnPlace], selectedID: String?) -> [HAMapCircle] {
        places.compactMap { drawn in
            let place = drawn.place
            let isSelected = place.id == selectedID
            let radius: Double
            let hasEdge: Bool
            if place.isZone {
                guard place.showsRadius || isSelected, let zoneRadius = place.radius else {
                    return nil
                }
                radius = zoneRadius
                hasEdge = true
            } else if isSelected {
                radius = place.radius ?? defaultAccuracy
                hasEdge = (place.radius ?? 0) > edgelessAccuracy
            } else {
                return nil
            }
            guard radius > 0 else {
                return nil
            }
            return HAMapCircle(
                id: place.id,
                latitude: place.latitude,
                longitude: place.longitude,
                radius: radius,
                color: drawn.color,
                hasEdge: hasEdge
            )
        }
    }
}
#endif
