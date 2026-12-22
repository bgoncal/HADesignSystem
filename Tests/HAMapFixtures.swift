#if os(iOS)
@testable import HADesignSystemKit
import HAIconicKit
import SwiftUI
import UIKit

/// Places for the map's tests, made anew on every call as an app makes them on every redraw.
enum HAMapFixtures {
    static let lightTraits = UITraitCollection(userInterfaceStyle: .light)
    static let darkTraits = UITraitCollection(userInterfaceStyle: .dark)

    static func zone(
        _ id: String = "zone.home",
        name: String = "Home",
        label: String = "Ho",
        latitude: Double = 52.37,
        longitude: Double = 4.89,
        radius: Double? = 100,
        color: Color = .haPrimary,
        icon: MaterialDesignIcons? = .homeIcon,
        showsRadius: Bool = true
    ) -> HAMapPlace {
        HAMapPlace(
            id: id,
            name: name,
            label: label,
            latitude: latitude,
            longitude: longitude,
            radius: radius,
            isZone: true,
            color: color,
            icon: icon,
            showsRadius: showsRadius
        )
    }

    static func person(
        _ id: String = "person.anne",
        name: String = "Anne",
        label: String = "A",
        latitude: Double = 52.36,
        longitude: Double = 4.9,
        radius: Double? = 30,
        color: Color = .haPrimary
    ) -> HAMapPlace {
        HAMapPlace(
            id: id,
            name: name,
            label: label,
            latitude: latitude,
            longitude: longitude,
            radius: radius,
            color: color
        )
    }

    static func drawn(_ place: HAMapPlace, in traits: UITraitCollection = lightTraits) -> HAMapDrawnPlace {
        HAMapDrawnPlace(place, in: traits)
    }

    /// A home with many zones, in a few icons and colours as zones are, and three people; the first
    /// person `moved` degrees north of where they start.
    static func home(zones: Int, moved: Double = 0) -> [HAMapPlace] {
        let icons: [MaterialDesignIcons?] = [.homeIcon, .briefcaseIcon, .schoolIcon, .mapMarkerRadiusIcon, nil]
        let colors: [Color] = [.haPrimary, .orange, .purple, .green]
        let zones = (0 ..< zones).map { index in
            zone(
                "zone.z\(index)",
                name: "Zone \(index)",
                label: "Z\(index % 7)",
                latitude: 52.0 + Double(index / 20) * 0.01,
                longitude: 4.0 + Double(index % 20) * 0.01,
                color: colors[index % colors.count],
                icon: icons[index % icons.count]
            )
        }
        let people = (0 ..< 3).map { index in
            person(
                "person.p\(index)",
                name: "Person \(index)",
                label: "P\(index)",
                latitude: 52.05 + Double(index) * 0.01 + (index == 0 ? moved : 0),
                longitude: 4.05
            )
        }
        return zones + people
    }
}
#endif
