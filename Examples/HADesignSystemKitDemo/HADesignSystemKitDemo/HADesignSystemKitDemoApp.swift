import SwiftUI

/// Browses every HADesignSystemKit component outside the Home Assistant app, in light, dark and a few
/// example themes.
@main
struct HADesignSystemKitDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
