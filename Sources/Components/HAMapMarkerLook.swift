#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// What a marker of ``HAMap`` looks like, and nothing a marker's picture does not depend on: markers
/// that look the same are one picture, however many places wear it (see
/// ``HAMapMarkerImageCache``).
enum HAMapMarkerLook: Hashable {
    /// A zone's disc, with its icon or, having none, its initials.
    case zone(label: String, icon: MaterialDesignIcons?, color: HAMapColor)
    /// An entity's pin.
    case pin(label: String, isSelected: Bool)

    init(_ drawn: HAMapDrawnPlace, isSelected: Bool) {
        let place = drawn.place
        if place.isZone {
            // Under an icon the initials are not drawn, and a selected zone's marker is as any other.
            self = .zone(label: place.icon == nil ? place.label : "", icon: place.icon, color: drawn.color)
        } else {
            self = .pin(label: place.label, isSelected: isSelected)
        }
    }

    /// The marker itself.
    @ViewBuilder
    var marker: some View {
        switch self {
        case let .zone(label, icon, color):
            HAMapZoneMarker(label: label, icon: icon, color: Color(uiColor: color.uiColor))
        case let .pin(label, isSelected):
            HAMapPin(label: label, isSelected: isSelected)
        }
    }
}
#endif
