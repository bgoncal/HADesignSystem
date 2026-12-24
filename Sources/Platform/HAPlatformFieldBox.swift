#if !os(watchOS)
import SwiftUI

/// What a field in the system's look stands on: a rounded fill of its own, or nothing inside a
/// `Form`, where the row is the background.
struct HAPlatformFieldBox<Content: View>: View {
    @Environment(\.haComponentStyle) private var style
    @ScaledMetric private var minHeight: CGFloat = 44
    @ViewBuilder let content: Content

    var body: some View {
        if style == .platformRow {
            content
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            content
                .font(.body)
                .padding(.horizontal, DesignSystem.Spaces.two)
                .padding(.vertical, DesignSystem.Spaces.one)
                .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
                // With only a minimum, the frame gives in below its content where room is short.
                .fixedSize(horizontal: false, vertical: true)
                .background(
                    Color(uiColor: .secondarySystemFill),
                    in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf, style: .continuous)
                )
        }
    }
}

#Preview {
    VStack {
        HAPlatformFieldBox { Text(verbatim: "On its own") }
        Form {
            HAPlatformFieldBox { Text(verbatim: "In a form") }
        }
        .haComponentStyle(.platformRow)
    }
    .padding()
}
#endif
