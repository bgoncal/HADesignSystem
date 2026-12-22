#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// Which markers are one picture: the ones nothing tells apart by eye.
struct HAMapMarkerLookTests {
    private func look(_ place: HAMapPlace, isSelected: Bool = false) -> HAMapMarkerLook {
        HAMapMarkerLook(HAMapFixtures.drawn(place), isSelected: isSelected)
    }

    @Test func zonesWithTheSameIconAndColourLookTheSame() {
        let home = HAMapFixtures.zone("zone.home", name: "Home", label: "Ho", latitude: 52, radius: 100)
        let other = HAMapFixtures.zone("zone.other", name: "Other", label: "Ot", latitude: 53, radius: 20)
        #expect(look(home) == look(other))
        #expect(look(home).hashValue == look(other).hashValue)
    }

    @Test func aZonesIconAndColourTellItApart() {
        let home = HAMapFixtures.zone()
        #expect(look(home) != look(HAMapFixtures.zone(icon: .briefcaseIcon)))
        #expect(look(home) != look(HAMapFixtures.zone(color: .orange)))
    }

    @Test func aZoneWithoutAnIconIsToldApartByItsInitials() {
        let home = look(HAMapFixtures.zone(label: "Ho", icon: nil))
        #expect(home != look(HAMapFixtures.zone(label: "Wo", icon: nil)))
        #expect(home == look(HAMapFixtures.zone("zone.b", label: "Ho", icon: nil)))
        #expect(home != look(HAMapFixtures.zone(label: "Ho")))
    }

    @Test func aSelectedZonesMarkerIsAsAnyOther() {
        #expect(look(HAMapFixtures.zone(), isSelected: true) == look(HAMapFixtures.zone()))
    }

    @Test func aZonesColourIsTheOneOfTheMapsScheme() {
        let zone = HAMapFixtures.zone(color: Color(uiColor: .label))
        #expect(
            HAMapMarkerLook(HAMapFixtures.drawn(zone, in: HAMapFixtures.lightTraits), isSelected: false)
                != HAMapMarkerLook(HAMapFixtures.drawn(zone, in: HAMapFixtures.darkTraits), isSelected: false)
        )
    }

    @Test func pinsLookTheSameWithTheSameInitialsWhateverElseDiffers() {
        let anne = HAMapFixtures.person("person.anne", name: "Anne", label: "A", latitude: 52, radius: 30)
        let adam = HAMapFixtures.person(
            "person.adam", name: "Adam", label: "A", latitude: 53, radius: 5, color: .orange
        )
        #expect(look(anne) == look(adam))
        #expect(look(anne) != look(HAMapFixtures.person(label: "B")))
    }

    @Test func aSelectedPinIsAnotherPicture() {
        #expect(look(HAMapFixtures.person(), isSelected: true) != look(HAMapFixtures.person()))
    }

    @Test func aPinIsNotAZonesMarker() {
        let zone = HAMapFixtures.zone(label: "A", icon: nil)
        #expect(look(zone) != look(HAMapFixtures.person(label: "A")))
    }
}
#endif
