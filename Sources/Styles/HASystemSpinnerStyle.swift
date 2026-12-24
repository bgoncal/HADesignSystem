import SwiftUI

/// Draws a spinner in the system's own colour, whatever tint it inherits: the tabs of an app are
/// tinted, and a tint reaches everything under it. A progress bar keeps the tint.
public struct HASystemSpinnerStyle: ProgressViewStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        if configuration.fractionCompleted == nil {
            ProgressView(configuration)
                .progressViewStyle(.circular)
                .tint(nil)
        } else {
            ProgressView(configuration)
                .progressViewStyle(.linear)
        }
    }
}

public extension View {
    /// Keeps the spinners inside in the system's own colour. A sheet doesn't inherit it from the
    /// view that presents it, so what a sheet shows needs its own.
    func haSystemSpinners() -> some View {
        progressViewStyle(HASystemSpinnerStyle())
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        ProgressView()
        ProgressView(value: 0.4)
    }
    .haSystemSpinners()
    .tint(.orange)
    .padding()
}
