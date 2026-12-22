#if !os(watchOS)
import MapKit
import SwiftUI

/// What ``HAMap`` does with MapKit: keeps its annotations and circles in step with the places, and
/// moves the camera as the frontend's map card does.
///
/// Each marker is an annotation view holding a picture of the design system's marker, drawn once
/// for each look (``HAMapMarkerImageCache``). MapKit moves those for free as the map moves, where
/// a SwiftUI annotation is a view of its own that SwiftUI updates on every frame: with many zones,
/// that made moving the map stutter.
///
/// An update changes on the map only what changed in the places (``HAMapChanges``): the map is
/// handed its places again whenever anything around it is redrawn, and a map card as often as
/// states change. Taking every circle off and putting it back each time, as this once did, cost
/// more with every zone, and showed as a stutter in whatever pan or zoom was under way. Nothing
/// here is done as the camera moves.
///
/// It fits what it shows as the frontend's `fitMap` does (half the span again on every side, no
/// closer than street level, one point centred) until the user moves the map, and again on
/// Reset focus or when the selection is cleared.
@MainActor
final class HAMapCoordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
    private enum Constants {
        static let reuseIdentifier = "place"
        /// From a pin's foot up to its point, the centre of its dot.
        static let pinPointAboveFoot: CGFloat = 5
        /// The scale markers are drawn at where the map does not know its screen's yet.
        static let defaultScale: CGFloat = 3
    }

    var onSelect: (HAMapPlace) -> Void = { _ in }
    var onDeselect: () -> Void = {}

    private weak var mapView: MKMapView?
    private var places: [HAMapPlace] = []
    /// The places as they are on the map.
    private var drawn: [HAMapDrawnPlace] = []
    private var selectedID: String?
    private var insets = UIEdgeInsets.zero
    private var colorScheme: ColorScheme = .light
    private var resetRequests = 0
    private var annotations: [String: HAMapPlaceAnnotation] = [:]
    private let markerImages = HAMapMarkerImageCache()
    /// The circles on the map, by their place's id.
    private var circles: [String: HAMapCircleOverlay] = [:]
    /// A user's pan or zoom pauses fitting, as in the frontend.
    private var isFitPaused = false
    private var hasFitted = false

    func attach(to mapView: MKMapView) {
        self.mapView = mapView
        mapView.delegate = self
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapMap))
        tap.delegate = self
        mapView.addGestureRecognizer(tap)
    }

    /// Takes what the map shows now, and moves the camera where that calls for it.
    func update(
        places: [HAMapPlace],
        selectedID: String?,
        insets: UIEdgeInsets,
        colorScheme: ColorScheme,
        resetRequests: Int
    ) {
        let previous = (
            places: self.places,
            selectedID: self.selectedID,
            insets: self.insets,
            resetRequests: self.resetRequests
        )
        let drawn = drawnPlaces(places, colorScheme: colorScheme)
        let placesChanged = drawn != self.drawn
        let schemeChanged = colorScheme != self.colorScheme
        self.places = places
        self.drawn = drawn
        self.selectedID = selectedID
        self.insets = insets
        self.colorScheme = colorScheme
        self.resetRequests = resetRequests
        // Handed what it already shows, the map is not touched.
        if placesChanged || schemeChanged || selectedID != previous.selectedID {
            syncAnnotations(previousSelectedID: previous.selectedID, redrawingAll: schemeChanged)
            syncCircles()
        }

        guard hasFitted else {
            return
        }
        if resetRequests != previous.resetRequests {
            isFitPaused = false
            refocus()
        } else if selectedID != previous.selectedID {
            if let selectedID {
                focus(on: selectedID)
            } else {
                isFitPaused = false
                fit(animated: true)
            }
        } else if insets != previous.insets {
            if let selectedID {
                focus(on: selectedID)
            } else if !isFitPaused {
                fit(animated: true)
            }
        } else if placesChanged, selectedID == nil, !isFitPaused,
                  !places.elementsEqual(previous.places, by: { $0.fits(as: $1) }) {
            fit(animated: true)
        }
    }

    /// The map has a size: the first fit, now that there is something to fit into.
    func didLayout() {
        guard !hasFitted, let mapView, mapView.bounds.width > 0, mapView.bounds.height > 0 else {
            return
        }
        hasFitted = true
        refocus(animated: false)
    }

    /// The places with their colours as they are on this map: in the scheme it is shown in, which
    /// UIKit may not have heard of yet, and the map's theme.
    private func drawnPlaces(_ places: [HAMapPlace], colorScheme: ColorScheme) -> [HAMapDrawnPlace] {
        let traits = UITraitCollection(traitsFrom: [
            mapView?.traitCollection ?? .current,
            UITraitCollection(userInterfaceStyle: colorScheme == .dark ? .dark : .light),
        ])
        return places.map { HAMapDrawnPlace($0, in: traits) }
    }

    private func refocus(animated: Bool = true) {
        if let selectedID {
            focus(on: selectedID)
        } else {
            fit(animated: animated)
        }
    }

    // MARK: - Annotations

    /// Adds the places that are new, takes off the ones that are gone, and moves or redraws the
    /// ones that are not as they were. A place that is as it was is not touched.
    private func syncAnnotations(previousSelectedID: String?, redrawingAll: Bool) {
        guard let mapView else {
            return
        }
        let changes = HAMapChanges(from: annotations.mapValues(\.drawn), to: drawn)
        let gone = changes.removed.compactMap { annotations.removeValue(forKey: $0) }
        if !gone.isEmpty {
            mapView.removeAnnotations(gone)
        }

        // The places whose marker is to be drawn again: the ones selected and deselected, and
        // the ones that look different.
        var redrawn = Set<String>()
        if selectedID != previousSelectedID {
            redrawn.formUnion([previousSelectedID, selectedID].compactMap { $0 })
        }
        for drawn in changes.changed {
            guard let annotation = annotations[drawn.id] else {
                continue
            }
            let held = annotation.drawn, place = drawn.place
            annotation.drawn = drawn
            if place.latitude != held.place.latitude || place.longitude != held.place.longitude {
                annotation.coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
            }
            if place.name != held.place.name
                || HAMapMarkerLook(drawn, isSelected: false) != HAMapMarkerLook(held, isSelected: false) {
                redrawn.insert(drawn.id)
            }
        }
        if redrawingAll {
            redrawn = Set(annotations.keys)
        }
        for id in redrawn {
            if let annotation = annotations[id], let view = mapView.view(for: annotation) {
                configure(view, for: annotation.drawn)
            }
        }

        let added = changes.added.map { drawn in
            let annotation = HAMapPlaceAnnotation(drawn)
            annotations[drawn.id] = annotation
            return annotation
        }
        if !added.isEmpty {
            mapView.addAnnotations(added)
        }
    }

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard let annotation = annotation as? HAMapPlaceAnnotation else {
            return nil
        }
        let view = mapView.dequeueReusableAnnotationView(withIdentifier: Constants.reuseIdentifier)
            ?? MKAnnotationView(annotation: annotation, reuseIdentifier: Constants.reuseIdentifier)
        view.annotation = annotation
        configure(view, for: annotation.drawn)
        return view
    }

    private func configure(_ view: MKAnnotationView, for drawn: HAMapDrawnPlace) {
        let place = drawn.place
        let isSelected = place.id == selectedID
        let image = markerImages.image(
            for: HAMapMarkerLook(drawn, isSelected: isSelected),
            colorScheme: colorScheme,
            scale: displayScale
        )
        view.image = image
        view.canShowCallout = false
        // Every marker shows, however close they are, as on the frontend's map.
        view.displayPriority = .required
        // Entities over zones, and the selected one over the rest.
        view.zPriority = isSelected ? .max : MKAnnotationViewZPriority(rawValue: place.isZone ? 0 : 500)
        if place.isZone {
            view.centerOffset = .zero
        } else {
            // The pin's point is the centre of its dot, 5 above its foot.
            let point = image.size.height - HAMapMarkerImageCache.shadowMargin - Constants.pinPointAboveFoot
            view.centerOffset = CGPoint(x: 0, y: image.size.height / 2 - point)
        }
        view.isAccessibilityElement = true
        view.accessibilityLabel = place.name
        view.accessibilityTraits = .button
    }

    /// The scale of the map's screen.
    private var displayScale: CGFloat {
        let scale = mapView?.traitCollection.displayScale ?? 0
        return scale > 0 ? scale : Constants.defaultScale
    }

    func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
        mapView.deselectAnnotation(annotation, animated: false)
        if let annotation = annotation as? HAMapPlaceAnnotation {
            onSelect(annotation.place)
        }
    }

    // MARK: - Circles

    /// Zones' radii where they are shown, and the selected entity's accuracy: the circles that are
    /// new go on the map, the ones that are gone come off it, and one that changed (moved, resized,
    /// or of another colour, as all are in another colour scheme) is replaced, as MapKit's circles
    /// cannot be changed. A circle that is as it was is not touched.
    private func syncCircles() {
        guard let mapView else {
            return
        }
        let wanted = HAMapCircle.circles(for: drawn, selectedID: selectedID)
        let changes = HAMapChanges(from: circles.compactMapValues(\.circle), to: wanted)
        guard !changes.isEmpty else {
            return
        }
        let replaced = Set(changes.changed.map(\.id))
        let gone = (changes.removed + replaced).compactMap { circles.removeValue(forKey: $0) }
        if !gone.isEmpty {
            mapView.removeOverlays(gone)
        }
        // Onto an empty map all at once. Among others, each where it would be had they all been
        // added in the places' order, which is the order overlapping circles are drawn in.
        let isFirst = circles.isEmpty
        var onMap = circles.count
        var first: [HAMapCircleOverlay] = []
        for (index, circle) in wanted.enumerated() where circles[circle.id] == nil {
            let overlay = HAMapCircleOverlay(circle)
            circles[circle.id] = overlay
            if isFirst {
                first.append(overlay)
            } else {
                mapView.insertOverlay(overlay, at: min(index, onMap), level: .aboveRoads)
                onMap += 1
            }
        }
        if !first.isEmpty {
            mapView.addOverlays(first, level: .aboveRoads)
        }
    }

    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        guard let overlay = overlay as? HAMapCircleOverlay, let circle = overlay.circle else {
            return MKOverlayRenderer(overlay: overlay)
        }
        // A fifth of its colour inside, and an edge of it where it has one.
        let renderer = MKCircleRenderer(circle: overlay)
        let color = circle.color.uiColor
        renderer.fillColor = color.withAlphaComponent(0.2)
        renderer.strokeColor = circle.hasEdge ? color : nil
        renderer.lineWidth = circle.hasEdge ? 3 : 0
        return renderer
    }

    // MARK: - Taps and moves

    /// A tap on the map away from any marker.
    @objc private func didTapMap() {
        onDeselect()
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view {
            if current is MKAnnotationView {
                return false
            }
            view = current.superview
        }
        return true
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }

    func mapView(_ mapView: MKMapView, regionWillChangeAnimated animated: Bool) {
        // The user's pan or pinch pauses fitting as soon as it starts.
        let recognizers = (mapView.gestureRecognizers ?? [])
            + mapView.subviews.flatMap { $0.gestureRecognizers ?? [] }
        if recognizers.contains(where: { [.began, .changed].contains($0.state) && !($0 is UITapGestureRecognizer) }) {
            isFitPaused = true
        }
    }

    // MARK: - Camera

    /// What of the map is not covered by the bars or a sheet.
    private var visibleSize: CGSize {
        let bounds = mapView?.bounds.size ?? .zero
        return CGSize(
            width: max(bounds.width - insets.left - insets.right, 1),
            height: max(bounds.height - insets.top - insets.bottom, 1)
        )
    }

    /// The span, in metres, the frontend's zoom level 14 shows across a length of the view.
    private func metres(atZoom14 points: CGFloat, latitude: Double) -> Double {
        // A 256-point Leaflet tile covers 156 543 m × cos(latitude) at zoom 0.
        156_543.03 * cos(latitude * .pi / 180) / pow(2, 14) * Double(max(points, 1))
    }

    /// `fitMap`: the entities (or, with none, the zones), half their span again on every side,
    /// and never closer than zoom 14; one point is centred at 14.
    private func fit(animated: Bool) {
        let entities = places.filter { !$0.isZone }
        let points = (entities.isEmpty ? places : entities).map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }
        guard !points.isEmpty else {
            return
        }
        let latitudes = points.map(\.latitude), longitudes = points.map(\.longitude)
        let minLat = latitudes.min() ?? 0, maxLat = latitudes.max() ?? 0
        let minLon = longitudes.min() ?? 0, maxLon = longitudes.max() ?? 0
        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2)
        let visible = visibleSize
        let closest = MKCoordinateRegion(
            center: center,
            latitudinalMeters: metres(atZoom14: visible.height, latitude: center.latitude),
            longitudinalMeters: metres(atZoom14: visible.width, latitude: center.latitude)
        )
        let padded = MKCoordinateSpan(
            latitudeDelta: min((maxLat - minLat) * 2, 170),
            longitudeDelta: min((maxLon - minLon) * 2, 360)
        )
        let span = MKCoordinateSpan(
            latitudeDelta: max(padded.latitudeDelta, closest.span.latitudeDelta),
            longitudeDelta: max(padded.longitudeDelta, closest.span.longitudeDelta)
        )
        move(to: MKCoordinateRegion(center: center, span: span), animated: animated)
    }

    /// `_focusEntity`: a zone with its whole radius in view, an entity centred no farther out
    /// than the map already is.
    private func focus(on id: String) {
        guard let place = places.first(where: { $0.id == id }), let mapView else {
            return
        }
        isFitPaused = true
        let center = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
        if place.isZone {
            let diameter = (place.radius ?? 100) * 2 * 1.4
            move(
                to: MKCoordinateRegion(center: center, latitudinalMeters: diameter, longitudinalMeters: diameter),
                animated: true
            )
        } else {
            // Centred in what is not covered, as close as the map already is.
            let bounds = mapView.bounds.size
            let visible = visibleSize
            let current = mapView.visibleMapRect.size
            let width = current.width * visible.width / max(bounds.width, 1)
            let height = current.height * visible.height / max(bounds.height, 1)
            let point = MKMapPoint(center)
            mapView.setVisibleMapRect(
                MKMapRect(x: point.x - width / 2, y: point.y - height / 2, width: width, height: height),
                edgePadding: insets,
                animated: true
            )
        }
    }

    /// Shows a region in what of the map is not covered.
    private func move(to region: MKCoordinateRegion, animated: Bool) {
        guard let mapView else {
            return
        }
        let corner1 = MKMapPoint(CLLocationCoordinate2D(
            latitude: min(region.center.latitude + region.span.latitudeDelta / 2, 85),
            longitude: region.center.longitude - region.span.longitudeDelta / 2
        ))
        let corner2 = MKMapPoint(CLLocationCoordinate2D(
            latitude: max(region.center.latitude - region.span.latitudeDelta / 2, -85),
            longitude: region.center.longitude + region.span.longitudeDelta / 2
        ))
        let rect = MKMapRect(
            x: min(corner1.x, corner2.x),
            y: min(corner1.y, corner2.y),
            width: abs(corner1.x - corner2.x),
            height: abs(corner1.y - corner2.y)
        )
        mapView.setVisibleMapRect(rect, edgePadding: insets, animated: animated)
    }
}
#endif
