#if !os(watchOS)
import SwiftUI

/// What a field in the system's look is called, small over what it holds.
struct HAPlatformLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    HAPlatformLabel(text: "Name")
}
#endif
