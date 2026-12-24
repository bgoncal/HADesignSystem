#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// The pair of arrows the system puts after a value that opens a menu or a list.
struct HAPlatformMenuIndicator: View {
    var body: some View {
        Image(systemSymbol: .chevronUpChevronDown)
            .font(.footnote.weight(.medium))
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
    }
}

#Preview {
    HAPlatformMenuIndicator()
}
#endif
