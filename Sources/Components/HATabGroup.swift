#if !os(watchOS)
import SwiftUI

/// A scrolling row of tabs with the active one underlined. The SwiftUI counterpart of the frontend's
/// `ha-tab-group` and `ha-tab`.
///
/// This is the config panel's tab bar, not the app's main navigation — for that, `TabView` is the
/// platform's answer and this would be the wrong shape.
public struct HATabGroup: View {
    private let tabs: [HATabItem]
    private let narrow: Bool
    @Binding private var selection: String?

    /// - Parameter narrow: Stacks each tab's icon over its name instead of setting them side by
    ///   side, for a bar too tight to lay them out in a row.
    public init(tabs: [HATabItem], selection: Binding<String?>, narrow: Bool = false) {
        self.tabs = tabs
        _selection = selection
        self.narrow = narrow
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: .zero) {
                ForEach(tabs) { tab in
                    HATab(tab, isActive: selection == tab.id, narrow: narrow) {
                        selection = tab.id
                    }
                }
            }
        }
    }
}

private let sampleTabs = [
    HATabItem(id: "general", name: "General", icon: .cogIcon),
    HATabItem(id: "areas", name: "Areas", icon: .sofaIcon),
    HATabItem(id: "devices", name: "Devices", icon: .devicesIcon),
]

#Preview {
    VStack(spacing: DesignSystem.Spaces.three) {
        HATabGroup(tabs: sampleTabs, selection: .constant("areas"))
        HATabGroup(tabs: sampleTabs, selection: .constant("areas"), narrow: true)
    }
    .padding()
}

extension HATabGroup: FrontendComponent {
    public static var frontendComponentName: String { "ha-tab-group" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
