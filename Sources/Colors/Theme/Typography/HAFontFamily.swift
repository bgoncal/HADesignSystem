import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// The font a theme's `font-family` list comes to on this device.
public enum HAFontFamily: Equatable, Hashable, Sendable {
    /// The system's own, San Francisco: what `system-ui`, `sans-serif` and `-apple-system` are.
    case system
    /// The system's serif, rounded or monospaced form: `serif`, `ui-rounded`, `monospace`.
    case systemDesign(Font.Design)
    /// A family installed on the device, by the name to ask for it with.
    case installed(String)

    /// The first of a list's families that this device has, as a browser picks one. `nil` when it
    /// has none, which leaves the text in the font it had: a font is never downloaded.
    static func first(of names: [String]) -> HAFontFamily? {
        for name in names {
            if let generic = HAGenericFontFamily(rawValue: name.lowercased()) {
                return generic.family
            }
            if let installed = installedName(name) {
                return .installed(installed)
            }
        }
        return nil
    }

    /// The name iOS lists the family under: CSS compares family names without regard to case.
    private static func installedName(_ name: String) -> String? {
        #if os(watchOS) || !canImport(UIKit)
        return nil
        #else
        return UIFont.familyNames.first { $0.caseInsensitiveCompare(name) == .orderedSame }
        #endif
    }
}
