#if !os(watchOS)
/// What it takes to turn what a map holds into what it should hold. Items are matched by their id,
/// so one that is as it was is left alone: MapKit is asked for no more than what differs.
struct HAMapChanges<Item: Identifiable & Equatable> {
    /// What the map holds that it should not any more.
    let removed: [Item.ID]
    /// What it does not hold yet, in the order given.
    let added: [Item]
    /// What it holds that is not as it was, as it should be now, in the order given.
    let changed: [Item]

    var isEmpty: Bool {
        removed.isEmpty && added.isEmpty && changed.isEmpty
    }

    /// - Parameters:
    ///   - current: what the map holds, by id.
    ///   - items: what it should hold. Of several with one id, the first counts.
    init(from current: [Item.ID: Item], to items: [Item]) {
        var seen = Set<Item.ID>()
        var added: [Item] = []
        var changed: [Item] = []
        for item in items where seen.insert(item.id).inserted {
            if let held = current[item.id] {
                if held != item {
                    changed.append(item)
                }
            } else {
                added.append(item)
            }
        }
        self.removed = current.keys.filter { !seen.contains($0) }
        self.added = added
        self.changed = changed
    }
}
#endif
