#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// The system's way to empty a field: a filled circle with a cross at its end.
struct HAPlatformClearButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemSymbol: .xmarkCircleFill)
                // Not `.tertiary`, which is a shade of the tint in a borderless button.
                .foregroundStyle(Color(uiColor: .tertiaryLabel))
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(HADesignSystemEnvironment.current.strings.clearValue)
    }
}

#Preview {
    HAPlatformClearButton {}
}
#endif
