#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// A map with many zones, handed its places again every second as a map card is while the
/// states it draws from change: what panning and zooming have to stay smooth through, however
/// many zones there are.
///
/// Gallery scaffolding, not a component.
@available(iOS 17.0, *)
struct ManyZonesMapExample: View {
    let zones: Int

    private static let icons: [MaterialDesignIcons?] = [.homeIcon, .briefcaseIcon, .schoolIcon, nil]
    private static let columns = 20

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            HAMap(places: places)
        }
    }

    /// Made anew on every redraw, colours included, as an app makes them.
    private var places: [HAMapPlace] {
        let colors: [Color] = [.haPrimary, .orange, .purple, .green]
        let zones = (0 ..< zones).map { index in
            HAMapPlace(
                id: "zone.z\(index)",
                name: "Zone \(index)",
                label: "Z\(index % 7)",
                latitude: 52.3 + Double(index / Self.columns) * 0.01,
                longitude: 4.8 + Double(index % Self.columns) * 0.01,
                radius: 200,
                isZone: true,
                color: colors[index % colors.count],
                icon: Self.icons[index % Self.icons.count]
            )
        }
        return zones + [
            HAMapPlace(id: "person.anne", name: "Anne", label: "A", latitude: 52.37, longitude: 4.895, radius: 30),
        ]
    }
}

@available(iOS 17.0, *)
#Preview {
    ManyZonesMapExample(zones: 200)
}
#endif
