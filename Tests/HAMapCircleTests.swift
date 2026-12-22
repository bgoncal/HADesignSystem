#if os(iOS)
@testable import HADesignSystemKit
import MapKit
import SwiftUI
import Testing

/// Which circles a map draws: zones' radii where they are shown, and the selected entity's
/// accuracy.
struct HAMapCircleTests {
    private func circles(_ places: [HAMapPlace], selectedID: String? = nil) -> [HAMapCircle] {
        HAMapCircle.circles(for: places.map { HAMapFixtures.drawn($0) }, selectedID: selectedID)
    }

    @Test func aZoneHasACircleOfItsRadiusInItsColourWithAnEdge() {
        let zone = HAMapFixtures.zone(radius: 120, color: Color(red: 1, green: 0.5, blue: 0))
        #expect(circles([zone]) == [
            HAMapCircle(
                id: "zone.home",
                latitude: 52.37,
                longitude: 4.89,
                radius: 120,
                color: HAMapColor(red: 1, green: 0.5, blue: 0),
                hasEdge: true
            ),
        ])
    }

    @Test func aZoneWithoutARadiusHasNoCircle() {
        #expect(circles([HAMapFixtures.zone(radius: nil), HAMapFixtures.zone("zone.work", radius: 0)]).isEmpty)
    }

    @Test func aZoneWhoseRadiusIsNotShownHasACircleOnlyWhileSelected() {
        let zone = HAMapFixtures.zone(showsRadius: false)
        #expect(circles([zone]).isEmpty)
        #expect(circles([zone], selectedID: "zone.home").map(\.id) == ["zone.home"])
    }

    @Test func anEntityHasACircleOnlyWhileSelected() {
        let person = HAMapFixtures.person(radius: 30)
        #expect(circles([person]).isEmpty)
        let selected = circles([person], selectedID: "person.anne")
        #expect(selected.map(\.radius) == [30])
        #expect(selected.map(\.hasEdge) == [true])
    }

    @Test func anAccurateEntitysCircleHasNoEdge() {
        #expect(circles([HAMapFixtures.person(radius: 10)], selectedID: "person.anne").map(\.hasEdge) == [false])
        #expect(circles([HAMapFixtures.person(radius: 10.5)], selectedID: "person.anne").map(\.hasEdge) == [true])
    }

    @Test func anEntityThatReportsNoAccuracyIsDrawnWithTheDefault() {
        let selected = circles([HAMapFixtures.person(radius: nil)], selectedID: "person.anne")
        #expect(selected.map(\.radius) == [HAMapCircle.defaultAccuracy])
        #expect(selected.map(\.hasEdge) == [false])
        #expect(circles([HAMapFixtures.person(radius: 0)], selectedID: "person.anne").isEmpty)
    }

    @Test func circlesAreInThePlacesOrderAndNamedAfterThem() {
        let places = [HAMapFixtures.zone("zone.b"), HAMapFixtures.person(), HAMapFixtures.zone("zone.a")]
        #expect(circles(places, selectedID: "person.anne").map(\.id) == ["zone.b", "person.anne", "zone.a"])
    }

    @Test func theSameZonesGiveTheSameCirclesSoNoneIsReplaced() {
        let before = circles(HAMapFixtures.home(zones: 50))
        let after = circles(HAMapFixtures.home(zones: 50, moved: 0.01))
        let held = Dictionary(before.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        #expect(before.count == 50)
        #expect(HAMapChanges(from: held, to: after).isEmpty)
    }

    @Test func aCircleIsHeldByMapKitWithWhatItIsACircleOf() {
        let circle = HAMapCircle(
            id: "zone.home",
            latitude: 52.37,
            longitude: 4.89,
            radius: 120,
            color: HAMapColor(red: 1, green: 0.5, blue: 0),
            hasEdge: true
        )
        let overlay = HAMapCircleOverlay(circle)
        #expect(overlay.circle == circle)
        #expect(overlay.radius == 120)
        #expect(abs(overlay.coordinate.latitude - 52.37) < 0.000001)
        #expect(abs(overlay.coordinate.longitude - 4.89) < 0.000001)
    }
}
#endif
