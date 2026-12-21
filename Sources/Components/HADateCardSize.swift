import Foundation

/// How large an ``HADateCard`` writes the date: `date_size` of the frontend's date card.
public enum HADateCardSize: String, CaseIterable, Sendable {
    case small
    case medium
    case large
}

extension HADateCardSize: FrontendComponent {
    public static var frontendComponentName: String { "hui-date-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
