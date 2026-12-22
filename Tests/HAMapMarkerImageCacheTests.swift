#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// The markers' pictures: each look drawn once, for one colour scheme and scale at a time.
@MainActor
struct HAMapMarkerImageCacheTests {
    private func look(_ place: HAMapPlace, isSelected: Bool = false) -> HAMapMarkerLook {
        HAMapMarkerLook(HAMapFixtures.drawn(place), isSelected: isSelected)
    }

    @Test func aLookIsDrawnOnceHoweverOftenItIsAskedFor() {
        let cache = HAMapMarkerImageCache()
        let first = cache.image(for: look(HAMapFixtures.zone()), colorScheme: .light, scale: 3)
        let again = cache.image(for: look(HAMapFixtures.zone("zone.other")), colorScheme: .light, scale: 3)
        #expect(first === again)
        #expect(cache.drawCount == 1)
        #expect(cache.count == 1)
    }

    @Test func eachLookHasItsOwnPicture() {
        let cache = HAMapMarkerImageCache()
        let zone = cache.image(for: look(HAMapFixtures.zone()), colorScheme: .light, scale: 3)
        let work = cache.image(for: look(HAMapFixtures.zone(icon: .briefcaseIcon)), colorScheme: .light, scale: 3)
        let pin = cache.image(for: look(HAMapFixtures.person()), colorScheme: .light, scale: 3)
        let selected = cache.image(for: look(HAMapFixtures.person(), isSelected: true), colorScheme: .light, scale: 3)
        #expect(Set([zone, work, pin, selected].map(ObjectIdentifier.init)).count == 4)
        #expect(cache.drawCount == 4)
        #expect(cache.count == 4)
    }

    @Test func aPictureIsTheMarkerWithRoomForItsShadows() {
        let cache = HAMapMarkerImageCache()
        let margin = HAMapMarkerImageCache.shadowMargin * 2
        let zone = cache.image(for: look(HAMapFixtures.zone()), colorScheme: .light, scale: 3)
        #expect(zone.size == CGSize(width: 36 + margin, height: 36 + margin))
        #expect(zone.scale == 3)
        let pin = cache.image(for: look(HAMapFixtures.person()), colorScheme: .light, scale: 2)
        #expect(pin.size == CGSize(width: 48 + margin, height: 48 + HAMapPin.below + margin))
        #expect(pin.scale == 2)
    }

    /// A zone's picture is drawn from what its colour comes to on the map, and is the picture of
    /// its marker in the colour itself, to the pixel.
    @Test(arguments: [ColorScheme.light, .dark])
    func aZonesPictureIsItsMarkerInItsOwnColour(colorScheme: ColorScheme) throws {
        let colors: [Color] = [.haPrimary, FrontendColors.color3.color, .orange, Color(uiColor: .secondaryLabel)]
        let traits = colorScheme == .dark ? HAMapFixtures.darkTraits : HAMapFixtures.lightTraits
        for color in colors {
            for place in [HAMapFixtures.zone(color: color), HAMapFixtures.zone(label: "Wo", color: color, icon: nil)] {
                let look = HAMapMarkerLook(HAMapFixtures.drawn(place, in: traits), isSelected: false)
                let picture = HAMapMarkerImageCache().image(for: look, colorScheme: colorScheme, scale: 3)
                let renderer = ImageRenderer(
                    content: HAMapZoneMarker(label: place.label, icon: place.icon, color: place.color)
                        .padding(HAMapMarkerImageCache.shadowMargin)
                        .environment(\.colorScheme, colorScheme)
                )
                renderer.scale = 3
                // As in an app shown in that scheme, where the marker reads its colour's contrast.
                var marker: UIImage?
                traits.performAsCurrent {
                    marker = renderer.uiImage
                }
                #expect(try picture.pngData() == #require(marker).pngData())
            }
        }
    }

    @Test func aManyZoneHomeIsAsManyPicturesAsItHasLooks() {
        let cache = HAMapMarkerImageCache()
        let places = HAMapFixtures.home(zones: 200).map { HAMapFixtures.drawn($0) }
        for place in places {
            _ = cache.image(for: HAMapMarkerLook(place, isSelected: false), colorScheme: .light, scale: 3)
        }
        // Four icons in four colours, seven initials in four colours where there is no icon, and
        // three people.
        #expect(Set(places.map { HAMapMarkerLook($0, isSelected: false) }).count == 4 * 4 + 7 * 4 + 3)
        #expect(cache.drawCount == 4 * 4 + 7 * 4 + 3)
    }

    @Test func thePicturesAreDrawnAgainInAnotherColourSchemeOrScale() {
        let cache = HAMapMarkerImageCache()
        let light = cache.image(for: look(HAMapFixtures.person()), colorScheme: .light, scale: 3)
        let dark = cache.image(for: look(HAMapFixtures.person()), colorScheme: .dark, scale: 3)
        #expect(light !== dark)
        #expect(cache.drawCount == 2)
        #expect(cache.count == 1)
        _ = cache.image(for: look(HAMapFixtures.person()), colorScheme: .dark, scale: 2)
        #expect(cache.drawCount == 3)
        #expect(cache.count == 1)
    }
}
#endif
