#if !os(watchOS)
import SwiftUI

/// Rows the user puts in order: each behind a handle it is dragged by, with a line where it would
/// land. The list the frontend's editors wrap in `ha-sortable`: the entities of a card, its
/// features, the options of a selector.
///
/// The rows are the caller's, and so is their order: this says which one was moved where. For
/// those who cannot drag, the handle moves its row up and down as an accessibility action.
public struct HASortableRows<Row: View>: View {
    @State private var listID = UUID().uuidString
    @State private var target: Int?
    private let count: Int
    private let isDisabled: Bool
    private let name: (Int) -> String
    private let onMove: (Int, Int) -> Void
    private let row: (Int) -> Row

    /// - Parameters:
    ///   - name: What a row is called, for its handle.
    ///   - onMove: Called with where the row was and where it now is, counted with the row taken
    ///     out.
    public init(
        count: Int,
        isDisabled: Bool = false,
        name: @escaping (Int) -> String,
        onMove: @escaping (_ from: Int, _ to: Int) -> Void,
        @ViewBuilder row: @escaping (Int) -> Row
    ) {
        self.count = count
        self.isDisabled = isDisabled
        self.name = name
        self.onMove = onMove
        self.row = row
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            ForEach(0 ..< count, id: \.self) { index in
                HStack(spacing: DesignSystem.Spaces.one) {
                    if !isDisabled, count > 1 {
                        handle(index)
                    }
                    row(index)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.haPrimary)
                        .frame(height: 2)
                        .offset(y: -DesignSystem.Spaces.half)
                        .opacity(target == index ? 1 : 0)
                }
                .dropDestination(for: String.self) { dropped, _ in
                    drop(dropped, on: index)
                } isTargeted: { isTargeted in
                    if isTargeted {
                        target = index
                    } else if target == index {
                        target = nil
                    }
                }
            }
        }
    }

    private func handle(_ index: Int) -> some View {
        let strings = HADesignSystemEnvironment.current.strings
        return MaterialDesignIconsImage(icon: .dragHorizontalVariantIcon, size: 24)
            .foregroundStyle(HAFormLabelStyle())
            .frame(width: 32, height: 44)
            .contentShape(Rectangle())
            .draggable("\(listID)/\(index)")
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(String(format: strings.reorderItem, name(index)))
            .accessibilityAction(named: Text(strings.moveUp)) {
                if index > 0 {
                    onMove(index, index - 1)
                }
            }
            .accessibilityAction(named: Text(strings.moveDown)) {
                if index < count - 1 {
                    onMove(index, index + 1)
                }
            }
    }

    private func drop(_ dropped: [String], on index: Int) -> Bool {
        target = nil
        guard let from = Self.source(of: dropped.first, in: listID), from != index, from < count else {
            return false
        }
        onMove(from, index)
        return true
    }

    /// The row of a list a dropped text stands for; `nil` for anything dragged in from elsewhere.
    static func source(of dropped: String?, in listID: String) -> Int? {
        let parts = dropped?.split(separator: "/", maxSplits: 1) ?? []
        guard parts.count == 2, parts[0] == listID else {
            return nil
        }
        return Int(parts[1])
    }
}

public extension Array {
    /// The elements with one moved to where another is, as ``HASortableRows`` says a row was.
    func moving(from source: Int, to destination: Int) -> [Element] {
        guard indices.contains(source) else {
            return self
        }
        var moved = self
        let element = moved.remove(at: source)
        moved.insert(element, at: Swift.min(Swift.max(destination, 0), moved.count))
        return moved
    }
}

#Preview {
    HASortableRows(count: 3, name: { "Row \($0)" }, onMove: { _, _ in }, row: { index in
        Text(verbatim: "Row \(index)")
    })
    .padding()
}

extension HASortableRows: FrontendComponent {
    public static var frontendComponentName: String { "ha-sortable" }
    public static var frontendComponentVersion: String { "2026-12-22" }
}
#endif
