#if !os(watchOS)
import SwiftUI

public extension View {
    /// Makes a chip one of several the user puts in order: dragged onto another it takes its place,
    /// and its accessibility actions move it one forward or back.
    ///
    /// - Parameter listID: Tells the chips of one field from those of another on the same page.
    func haReorderable(
        _ values: [String],
        value: String,
        listID: String,
        onChange: @escaping ([String]) -> Void
    ) -> some View {
        let strings = HADesignSystemEnvironment.current.strings
        let index = values.firstIndex(of: value) ?? 0
        return draggable("\(listID)/\(index)")
            .dropDestination(for: String.self) { dropped, _ in
                guard let from = HASortableRows<EmptyView>.source(of: dropped.first, in: listID), from != index else {
                    return false
                }
                onChange(values.moving(from: from, to: index))
                return true
            }
            .accessibilityAction(named: Text(strings.moveUp)) {
                if index > 0 {
                    onChange(values.moving(from: index, to: index - 1))
                }
            }
            .accessibilityAction(named: Text(strings.moveDown)) {
                if index < values.count - 1 {
                    onChange(values.moving(from: index, to: index + 1))
                }
            }
    }
}
#endif
