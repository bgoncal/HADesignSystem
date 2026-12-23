#if !os(watchOS)
import SwiftUI

public extension View {
    /// Tints a whole card with a wash of a colour, over what it shows: what the frontend's home
    /// dashboard does to the summary of its alerts while any is active.
    ///
    /// - Parameter color: the colour, or `nil` to leave the card as it is.
    func haCardWash(_ color: Color?) -> some View {
        overlay {
            if let color {
                HACardWash(color: color)
            }
        }
    }
}

private struct HACardWash: View {
    @Environment(\.haRadii) private var radii
    let color: Color

    var body: some View {
        RoundedRectangle(cornerRadius: radii.card)
            .fill(color.opacity(0.3))
            .allowsHitTesting(false)
    }
}

#Preview {
    HATileCard(icon: .alarmLightIcon, primary: "Alerts", secondary: "1 active alert")
        .haCardWash(.red)
        .padding()
}
#endif
