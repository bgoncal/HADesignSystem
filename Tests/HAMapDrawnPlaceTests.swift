#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// When a place handed to the map again is the place it already shows.
struct HAMapDrawnPlaceTests {
    @Test func aPlaceMadeAgainIsTheSamePlaceWhateverItsColourIsMadeOf() {
        // The app makes its places, and their colours, anew on every redraw.
        let colors: [() -> Color] = [
            { .haPrimary },
            { .orange },
            { Color(uiColor: .secondaryLabel) },
            { FrontendColors.color3.color },
        ]
        for color in colors {
            #expect(
                HAMapFixtures.drawn(HAMapFixtures.zone(color: color()))
                    == HAMapFixtures.drawn(HAMapFixtures.zone(color: color()))
            )
        }
        #expect(HAMapFixtures.drawn(HAMapFixtures.person()) == HAMapFixtures.drawn(HAMapFixtures.person()))
    }

    @Test func aColourIsWhatItComesToInTheMapsScheme() {
        let light = HAMapColor(Color(uiColor: .label), in: HAMapFixtures.lightTraits)
        let dark = HAMapColor(Color(uiColor: .label), in: HAMapFixtures.darkTraits)
        #expect([light.red, light.green, light.blue].allSatisfy { abs($0) < 0.001 })
        #expect([dark.red, dark.green, dark.blue].allSatisfy { abs($0 - 1) < 0.001 })
        #expect(light.alpha == 1)
    }

    @Test func aColourMadeAgainComesToTheSame() {
        let colors: [() -> Color] = [{ .haPrimary }, { .orange }, { FrontendColors.color3.color }]
        for color in colors {
            for traits in [HAMapFixtures.lightTraits, HAMapFixtures.darkTraits] {
                #expect(HAMapColor(color(), in: traits) == HAMapColor(color(), in: traits))
            }
        }
    }

    @Test func aColourIsDrawnAsItsComponents() {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        HAMapColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 0.5).uiColor
            .getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #expect([red, green, blue, alpha] == [0.25, 0.5, 0.75, 0.5])
    }

    @Test func aPlaceInAnotherSchemeDiffersWhereItsColourDoes() {
        let adaptive = HAMapFixtures.zone(color: Color(uiColor: .label))
        #expect(
            HAMapFixtures.drawn(adaptive, in: HAMapFixtures.lightTraits)
                != HAMapFixtures.drawn(adaptive, in: HAMapFixtures.darkTraits)
        )
        let fixed = HAMapFixtures.zone(color: Color(red: 1, green: 0, blue: 0))
        #expect(
            HAMapFixtures.drawn(fixed, in: HAMapFixtures.lightTraits)
                == HAMapFixtures.drawn(fixed, in: HAMapFixtures.darkTraits)
        )
    }

    @Test func aPlaceThatDiffersInAnythingItShowsIsAnotherPlace() {
        let zone = HAMapFixtures.drawn(HAMapFixtures.zone())
        let others = [
            HAMapFixtures.zone("zone.work"),
            HAMapFixtures.zone(name: "House"),
            HAMapFixtures.zone(label: "H"),
            HAMapFixtures.zone(latitude: 52.38),
            HAMapFixtures.zone(longitude: 4.9),
            HAMapFixtures.zone(radius: 150),
            HAMapFixtures.zone(radius: nil),
            HAMapFixtures.zone(color: .orange),
            HAMapFixtures.zone(icon: .briefcaseIcon),
            HAMapFixtures.zone(icon: nil),
            HAMapFixtures.zone(showsRadius: false),
        ]
        for other in others {
            #expect(zone != HAMapFixtures.drawn(other))
        }
        let active = HAMapPlace(id: "zone.home", name: "Home", label: "Ho", latitude: 52.37, longitude: 4.89)
        let passive = HAMapPlace(
            id: "zone.home", name: "Home", label: "Ho", latitude: 52.37, longitude: 4.89, isPassive: true
        )
        #expect(HAMapFixtures.drawn(active) != HAMapFixtures.drawn(passive))
        let entity = HAMapPlace(id: "zone.home", name: "Home", label: "Ho", latitude: 52.37, longitude: 4.89)
        let asZone = HAMapPlace(
            id: "zone.home", name: "Home", label: "Ho", latitude: 52.37, longitude: 4.89, isZone: true
        )
        #expect(HAMapFixtures.drawn(entity) != HAMapFixtures.drawn(asZone))
    }

    @Test func aFitDependsOnWhichPlaceItIsAndWhere() {
        let zone = HAMapFixtures.zone()
        #expect(zone.fits(as: HAMapFixtures.zone(name: "House", radius: 20, color: .orange)))
        #expect(!zone.fits(as: HAMapFixtures.zone("zone.work")))
        #expect(!zone.fits(as: HAMapFixtures.zone(latitude: 52.38)))
        #expect(!zone.fits(as: HAMapFixtures.zone(longitude: 4.9)))
    }
}
#endif
