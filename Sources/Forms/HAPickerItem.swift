import HAIconicKit
import SwiftUI

/// Something a picker offers: what it sets when picked, what it is called, and what is said and
/// shown beside it. The rows of the frontend's `ha-picker-combo-box` (`PickerComboBoxItem`): an
/// entity, a device, an area, an icon, an option.
public struct HAPickerItem: Identifiable, Equatable {
    public let id: String
    public let primary: String
    public let secondary: String?
    public let icon: MaterialDesignIcons?
    /// The color it is, for a picker of colors: shown as a dot where the icon would be.
    public let color: Color?
    /// More text the item is found by, besides what it shows: an entity's id, a device's model.
    public let searchTerms: [String]
    /// The heading it is listed under, for a picker that keeps its items in sections.
    public let section: String?

    public init(
        id: String,
        primary: String,
        secondary: String? = nil,
        icon: MaterialDesignIcons? = nil,
        color: Color? = nil,
        searchTerms: [String] = [],
        section: String? = nil
    ) {
        self.id = id
        self.primary = primary
        self.secondary = secondary
        self.icon = icon
        self.color = color
        self.searchTerms = searchTerms
        self.section = section
    }

    /// Whether every word of a search is in what the item is called or found by, whatever their
    /// case and accents. An empty search matches everything.
    public func matches(_ query: String) -> Bool {
        let words = query.split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else {
            return true
        }
        let haystack = ([id, primary, secondary ?? ""] + searchTerms).joined(separator: " ")
        return words.allSatisfy { haystack.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
    }

    /// The items a search finds, those whose name starts with it first, as the frontend ranks its
    /// best matches first.
    public static func search(_ items: [HAPickerItem], for query: String) -> [HAPickerItem] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            return items
        }
        let found = items.filter { $0.matches(trimmed) }
        let leading = found.filter {
            $0.primary.range(of: trimmed, options: [.caseInsensitive, .diacriticInsensitive, .anchored]) != nil
        }
        let leadingIds = Set(leading.map(\.id))
        return leading + found.filter { !leadingIds.contains($0.id) }
    }

    /// The items by the heading they are under, the headings in the order their first item comes.
    /// Those with none come together, under none.
    public static func sections(of items: [HAPickerItem]) -> [(title: String?, items: [HAPickerItem])] {
        var sections: [(title: String?, items: [HAPickerItem])] = []
        for item in items {
            if let index = sections.firstIndex(where: { $0.title == item.section }) {
                sections[index].items.append(item)
            } else {
                sections.append((item.section, [item]))
            }
        }
        return sections
    }

    public static func == (lhs: HAPickerItem, rhs: HAPickerItem) -> Bool {
        lhs.id == rhs.id && lhs.primary == rhs.primary && lhs.secondary == rhs.secondary
            && lhs.icon == rhs.icon && lhs.color == rhs.color
            && lhs.searchTerms == rhs.searchTerms && lhs.section == rhs.section
    }
}
