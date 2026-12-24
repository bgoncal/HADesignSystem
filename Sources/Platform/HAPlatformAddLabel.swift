#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// The last row of a field that holds several things, which adds one: a green plus and what it
/// says, as in Contacts.
struct HAPlatformAddLabel: View {
    let title: String

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            Image(systemSymbol: .plusCircleFill)
                .symbolRenderingMode(.multicolor)
                .imageScale(.large)
            Text(title)
                .foregroundStyle(Color.haPrimary)
            Spacer(minLength: .zero)
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    HAPlatformAddLabel(title: "Add")
        .padding()
}
#endif
