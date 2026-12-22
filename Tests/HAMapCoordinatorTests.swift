#if os(iOS)
@testable import HADesignSystemKit
import MapKit
import SwiftUI
import Testing

/// How much of the map an update touches: what changed, and nothing else, however many zones it
/// has. Counted on a map that is on no screen, so what is counted is what is asked of MapKit, not
/// how long MapKit takes over it.
@MainActor
struct HAMapCoordinatorTests {
    private let mapView = CountingMapView(frame: CGRect(x: 0, y: 0, width: 390, height: 390))
    private let coordinator = HAMapCoordinator()

    init() {
        coordinator.attach(to: mapView)
    }

    private func update(_ places: [HAMapPlace], selectedID: String? = nil, colorScheme: ColorScheme = .light) {
        coordinator.update(
            places: places,
            selectedID: selectedID,
            insets: .zero,
            colorScheme: colorScheme,
            resetRequests: 0
        )
    }

    /// The pictures on the markers MapKit would show with every place in sight, by place.
    private func markerImages() -> [String: UIImage] {
        var images: [String: UIImage] = [:]
        for annotation in mapView.annotations.compactMap({ $0 as? HAMapPlaceAnnotation }) {
            images[annotation.place.id] = coordinator.mapView(mapView, viewFor: annotation)?.image
        }
        return images
    }

    private func milliseconds(_ work: () -> Void) -> Double {
        let duration = ContinuousClock().measure(work)
        return Double(duration.components.seconds) * 1000 + Double(duration.components.attoseconds) / 1e15
    }

    @Test(arguments: [5, 50, 200])
    func theFirstUpdatePutsEveryPlaceOnTheMapOnce(zones: Int) {
        update(HAMapFixtures.home(zones: zones))
        #expect(mapView.annotationsAdded == zones + 3)
        #expect(mapView.overlaysAdded == zones)
        #expect(mapView.annotations.count == zones + 3)
        #expect(mapView.overlays.count == zones)
        #expect(mapView.overlaysRemoved == 0)
        #expect(mapView.annotationsRemoved == 0)
    }

    @Test(arguments: [5, 50, 200])
    func handedThePlacesItShowsTheMapIsNotTouched(zones: Int) {
        update(HAMapFixtures.home(zones: zones))
        mapView.resetCounts()
        let overlays = mapView.overlays.map(ObjectIdentifier.init)
        let time = milliseconds {
            for _ in 0 ..< 60 {
                update(HAMapFixtures.home(zones: zones))
            }
        }
        #expect(mapView.changes == 0)
        #expect(mapView.overlays.map(ObjectIdentifier.init) == overlays)
        print(
            "MAPBENCH zones=\(zones) unchanged: overlays +\(mapView.overlaysAdded) -\(mapView.overlaysRemoved), "
                + "annotations +\(mapView.annotationsAdded) -\(mapView.annotationsRemoved) over 60 updates, "
                + "\(String(format: "%.3f", time / 60)) ms/update"
        )
    }

    @Test(arguments: [5, 50, 200])
    func aPersonWhoMovesIsMovedAndNothingIsAddedOrRemoved(zones: Int) throws {
        update(HAMapFixtures.home(zones: zones))
        mapView.resetCounts()
        let annotation = try #require(
            mapView.annotations.compactMap { $0 as? HAMapPlaceAnnotation }.first { $0.place.id == "person.p0" }
        )
        let time = milliseconds {
            for step in 1 ... 60 {
                update(HAMapFixtures.home(zones: zones, moved: Double(step) * 0.0001))
            }
        }
        #expect(mapView.changes == 0)
        #expect(abs(annotation.coordinate.latitude - 52.056) < 0.000001)
        #expect(annotation.place.latitude == annotation.coordinate.latitude)
        print(
            "MAPBENCH zones=\(zones) one-person-moves: overlays +\(mapView.overlaysAdded) "
                + "-\(mapView.overlaysRemoved), annotations +\(mapView.annotationsAdded) "
                + "-\(mapView.annotationsRemoved) over 60 updates, \(String(format: "%.3f", time / 60)) ms/update"
        )
    }

    @Test(arguments: [5, 50, 200])
    func theCameraMovingAsksNothingOfTheMap(zones: Int) {
        update(HAMapFixtures.home(zones: zones))
        mapView.resetCounts()
        for step in 0 ..< 120 {
            coordinator.mapView(mapView, regionWillChangeAnimated: false)
            mapView.setCenter(
                CLLocationCoordinate2D(latitude: 52, longitude: 4 + Double(step) * 0.001),
                animated: false
            )
            coordinator.didLayout()
        }
        #expect(mapView.changes == 0)
    }

    @Test(arguments: [5, 50, 200])
    func markersThatLookTheSameShareOnePicture(zones: Int) {
        let places = HAMapFixtures.home(zones: zones)
        update(places)
        let looks = Set(places.map { HAMapMarkerLook(HAMapFixtures.drawn($0), isSelected: false) })
        let images = markerImages()
        #expect(images.count == zones + 3)
        #expect(Set(images.values.map(ObjectIdentifier.init)).count == looks.count)
        // And the same pictures when MapKit asks again, as it does for a marker coming into sight.
        #expect(markerImages().mapValues(ObjectIdentifier.init) == images.mapValues(ObjectIdentifier.init))
        print("MAPBENCH zones=\(zones) views: \(images.count) annotation views, \(looks.count) marker pictures drawn")
    }

    @Test func aZoneThatChangesIsTheOnlyCircleReplaced() {
        var places = HAMapFixtures.home(zones: 50)
        update(places)
        mapView.resetCounts()
        let before = mapView.overlays.map(ObjectIdentifier.init)
        places[7] = HAMapFixtures.zone("zone.z7", name: "Zone 7", latitude: 52, longitude: 4.07, radius: 250)
        update(places)
        #expect(mapView.overlaysRemoved == 1)
        #expect(mapView.overlaysAdded == 1)
        #expect(mapView.annotationsAdded == 0)
        #expect(mapView.annotationsRemoved == 0)
        // Where it was among the others, which are the ones that were there.
        let after = mapView.overlays
        #expect((after[7] as? MKCircle)?.radius == 250)
        #expect(after.map(ObjectIdentifier.init).enumerated().filter { $0.offset != 7 }.map(\.element)
            == before.enumerated().filter { $0.offset != 7 }.map(\.element))
    }

    @Test func aPlaceThatGoesTakesItsMarkerAndCircleAndNoOthers() {
        var places = HAMapFixtures.home(zones: 50)
        update(places)
        mapView.resetCounts()
        places.remove(at: 3)
        update(places)
        #expect(mapView.overlaysRemoved == 1)
        #expect(mapView.annotationsRemoved == 1)
        #expect(mapView.overlaysAdded == 0)
        #expect(mapView.annotationsAdded == 0)
        #expect(mapView.overlays.count == 49)
        #expect(mapView.annotations.count == 52)
    }

    @Test func aPlaceThatComesIsTheOnlyOneAdded() {
        var places = HAMapFixtures.home(zones: 50)
        update(places)
        mapView.resetCounts()
        places.insert(HAMapFixtures.zone("zone.new", radius: 77), at: 10)
        update(places)
        #expect(mapView.overlaysAdded == 1)
        #expect(mapView.annotationsAdded == 1)
        #expect(mapView.overlaysRemoved == 0)
        #expect(mapView.annotationsRemoved == 0)
        #expect((mapView.overlays[10] as? MKCircle)?.radius == 77)
    }

    @Test func selectingAnEntityAddsItsAccuracyAndDeselectingTakesItOff() {
        let places = HAMapFixtures.home(zones: 50)
        update(places)
        mapView.resetCounts()
        update(places, selectedID: "person.p1")
        #expect(mapView.overlaysAdded == 1)
        #expect(mapView.overlaysRemoved == 0)
        #expect(mapView.overlays.count == 51)
        update(places)
        #expect(mapView.overlaysAdded == 1)
        #expect(mapView.overlaysRemoved == 1)
        #expect(mapView.overlays.count == 50)
        #expect(mapView.annotationsAdded == 0)
        #expect(mapView.annotationsRemoved == 0)
    }

    @Test func theSelectedPinIsDrawnLargerAndTheOthersKeepTheirPictures() throws {
        let places = HAMapFixtures.home(zones: 5)
        update(places)
        let before = markerImages()
        update(places, selectedID: "person.p1")
        let after = markerImages()
        #expect(before.keys.filter { before[$0] !== after[$0] } == ["person.p1"])
        let unselected = try #require(before["person.p1"]), selected = try #require(after["person.p1"])
        #expect(selected.size.width == unselected.size.width + 12)
    }

    @Test func anotherColourSchemeReplacesTheCirclesWhoseColourChangesAndKeepsEveryMarker() {
        let adaptive = Color(uiColor: .label), fixed = Color(red: 1, green: 0, blue: 0)
        let places = [
            HAMapFixtures.zone("zone.a", color: adaptive),
            HAMapFixtures.zone("zone.b", color: fixed),
            HAMapFixtures.person(),
        ]
        update(places)
        let light = markerImages()
        mapView.resetCounts()
        update(places, colorScheme: .dark)
        #expect(mapView.overlaysRemoved == 1)
        #expect(mapView.overlaysAdded == 1)
        #expect(mapView.annotationsAdded == 0)
        #expect(mapView.annotationsRemoved == 0)
        // Every picture is of the other scheme.
        let dark = markerImages()
        #expect(dark.count == 3)
        #expect(light.keys.allSatisfy { light[$0] !== dark[$0] })
    }

    @Test func aCircleIsDrawnInAFifthOfItsColourWithAnEdgeOfIt() throws {
        update([HAMapFixtures.zone(color: Color(red: 1, green: 0, blue: 0)), HAMapFixtures.person(radius: 5)],
               selectedID: "person.anne")
        let renderers = mapView.overlays.map { coordinator.mapView(mapView, rendererFor: $0) as? MKCircleRenderer }
        let zone = try #require(renderers.first ?? nil)
        #expect(zone.fillColor == UIColor(red: 1, green: 0, blue: 0, alpha: 0.2))
        #expect(zone.strokeColor == UIColor(red: 1, green: 0, blue: 0, alpha: 1))
        #expect(zone.lineWidth == 3)
        let accuracy = try #require(renderers.last ?? nil)
        #expect(accuracy.strokeColor == nil)
        #expect(accuracy.lineWidth == 0)
    }
}
#endif
