import SwiftUI

public extension View {
    /// Fades what scrolls under the top bar out in a soft blur. The system's own choice for a list
    /// is a nearly solid bar that ends in a line.
    ///
    /// On a navigation stack it reaches every page of the stack. A sheet doesn't inherit it from
    /// the view that presents it, so a sheet with a stack of its own needs it too.
    @ViewBuilder
    func haSoftTopEdge() -> some View {
        if #available(iOS 26.0, macOS 26.0, watchOS 26.0, *) {
            scrollEdgeEffectStyle(.soft, for: .top)
        } else {
            self
        }
    }
}

#if !os(watchOS)
#Preview {
    NavigationStack {
        List(0 ..< 40, id: \.self) { row in
            Text(verbatim: "Row \(row)")
        }
        .navigationTitle(Text(verbatim: "Soft top edge"))
    }
    .haSoftTopEdge()
}
#endif
