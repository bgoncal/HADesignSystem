#if os(iOS)
@testable import HADesignSystemKit
import Testing

/// What changes on a map when it is handed its places again: only what differs, matched by id.
struct HAMapChangesTests {
    private struct Item: Identifiable, Equatable {
        let id: String
        var value = 0
    }

    private func held(_ items: [Item]) -> [String: Item] {
        Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    @Test func theSameItemsAreNoChange() {
        let items = [Item(id: "a"), Item(id: "b", value: 2)]
        let changes = HAMapChanges(from: held(items), to: items)
        #expect(changes.isEmpty)
        #expect(changes.removed.isEmpty)
        #expect(changes.added.isEmpty)
        #expect(changes.changed.isEmpty)
    }

    @Test func theSameItemsInAnotherOrderAreNoChange() {
        let items = [Item(id: "a"), Item(id: "b"), Item(id: "c")]
        #expect(HAMapChanges(from: held(items), to: items.reversed()).isEmpty)
    }

    @Test func everythingIsAddedToAnEmptyMapInTheOrderGiven() {
        let items = [Item(id: "b"), Item(id: "a"), Item(id: "c")]
        let changes = HAMapChanges(from: [:], to: items)
        #expect(changes.added == items)
        #expect(changes.removed.isEmpty)
        #expect(changes.changed.isEmpty)
    }

    @Test func anItemNoLongerGivenIsRemovedAndTheOthersAreLeftAlone() {
        let items = [Item(id: "a"), Item(id: "b"), Item(id: "c")]
        let changes = HAMapChanges(from: held(items), to: [items[0], items[2]])
        #expect(changes.removed == ["b"])
        #expect(changes.added.isEmpty)
        #expect(changes.changed.isEmpty)
    }

    @Test func anItemThatDiffersIsChangedAndOnlyThatOne() {
        let items = [Item(id: "a"), Item(id: "b"), Item(id: "c")]
        let moved = Item(id: "b", value: 7)
        let changes = HAMapChanges(from: held(items), to: [items[0], moved, items[2]])
        #expect(changes.changed == [moved])
        #expect(changes.removed.isEmpty)
        #expect(changes.added.isEmpty)
    }

    @Test func addedRemovedAndChangedAreToldApart() {
        let changes = HAMapChanges(
            from: held([Item(id: "kept"), Item(id: "gone"), Item(id: "moved")]),
            to: [Item(id: "new"), Item(id: "moved", value: 1), Item(id: "kept")]
        )
        #expect(changes.removed == ["gone"])
        #expect(changes.added == [Item(id: "new")])
        #expect(changes.changed == [Item(id: "moved", value: 1)])
        #expect(!changes.isEmpty)
    }

    @Test func ofSeveralItemsWithOneIdTheFirstCounts() {
        let changes = HAMapChanges(from: [:], to: [Item(id: "a", value: 1), Item(id: "a", value: 2)])
        #expect(changes.added == [Item(id: "a", value: 1)])

        let again = HAMapChanges(
            from: held([Item(id: "a", value: 1)]),
            to: [Item(id: "a", value: 1), Item(id: "a", value: 2)]
        )
        #expect(again.isEmpty)
    }

    @Test func everythingIsRemovedWhenNothingIsGiven() {
        let changes = HAMapChanges(from: held([Item(id: "a"), Item(id: "b")]), to: [])
        #expect(Set(changes.removed) == ["a", "b"])
        #expect(changes.added.isEmpty)
        #expect(changes.changed.isEmpty)
    }
}
#endif
