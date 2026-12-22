#if os(iOS)
import MapKit

/// A map that counts what is asked of it, for the tests to say how much work an update is.
final class CountingMapView: MKMapView {
    private(set) var overlaysAdded = 0
    private(set) var overlaysRemoved = 0
    private(set) var annotationsAdded = 0
    private(set) var annotationsRemoved = 0

    /// Everything added to or taken off the map since the last reset.
    var changes: Int {
        overlaysAdded + overlaysRemoved + annotationsAdded + annotationsRemoved
    }

    func resetCounts() {
        overlaysAdded = 0
        overlaysRemoved = 0
        annotationsAdded = 0
        annotationsRemoved = 0
    }

    override func addOverlays(_ overlays: [MKOverlay], level: MKOverlayLevel) {
        overlaysAdded += overlays.count
        super.addOverlays(overlays, level: level)
    }

    override func addOverlay(_ overlay: MKOverlay, level: MKOverlayLevel) {
        overlaysAdded += 1
        super.addOverlay(overlay, level: level)
    }

    override func insertOverlay(_ overlay: MKOverlay, at index: Int, level: MKOverlayLevel) {
        overlaysAdded += 1
        super.insertOverlay(overlay, at: index, level: level)
    }

    override func removeOverlays(_ overlays: [MKOverlay]) {
        overlaysRemoved += overlays.count
        super.removeOverlays(overlays)
    }

    override func removeOverlay(_ overlay: MKOverlay) {
        overlaysRemoved += 1
        super.removeOverlay(overlay)
    }

    override func addAnnotations(_ annotations: [MKAnnotation]) {
        annotationsAdded += annotations.count
        super.addAnnotations(annotations)
    }

    override func addAnnotation(_ annotation: MKAnnotation) {
        annotationsAdded += 1
        super.addAnnotation(annotation)
    }

    override func removeAnnotations(_ annotations: [MKAnnotation]) {
        annotationsRemoved += annotations.count
        super.removeAnnotations(annotations)
    }

    override func removeAnnotation(_ annotation: MKAnnotation) {
        annotationsRemoved += 1
        super.removeAnnotation(annotation)
    }
}
#endif
