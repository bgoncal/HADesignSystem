import SwiftUI

private struct HAComponentStyleKey: EnvironmentKey {
    static let defaultValue: HAComponentStyle = .frontend
}

public extension EnvironmentValues {
    /// The look the components of a form are drawn in.
    var haComponentStyle: HAComponentStyle {
        get { self[HAComponentStyleKey.self] }
        set { self[HAComponentStyleKey.self] = newValue }
    }
}

public extension View {
    /// Draws the components of a form under it in the frontend's look or in the system's.
    func haComponentStyle(_ style: HAComponentStyle) -> some View {
        environment(\.haComponentStyle, style)
    }
}
