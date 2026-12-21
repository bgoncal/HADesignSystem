#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// The variants of what the frontend's startup details are drawn from (`dialog-startup-progress`):
/// the plain list row, the status with its bar, and the lists of integrations. Kept apart from the
/// rest of the library because they show one startup at several of its moments.
extension DesignSystemComponent {
    var startupVariants: [DesignSystemComponentVariant] {
        switch self {
        case .listItemBase:
            [
                .init("Headline") { HAListItemBase(headline: "Z-Wave") },
                .init("With icons") {
                    HAListItemBase(headline: "Matter", icon: .puzzleIcon, endIcon: .alertCircleIcon)
                },
                .init("With supporting text") {
                    HAListItemBase(headline: "Philips Hue", supportingText: "2 devices", icon: .lightbulbGroupIcon)
                },
                .init("Disabled") {
                    HAListItemBase(headline: "Bluetooth", icon: .bluetoothIcon, isDisabled: true)
                },
                .init("With its own start and end") {
                    HAListItemBase(headline: "Zigbee Home Automation") {
                        MaterialDesignIconsImage(icon: .zigbeeIcon, size: 24)
                            .foregroundStyle(Color.haPrimary)
                    } end: {
                        Text("8.5 s")
                            .foregroundStyle(.secondary)
                    }
                },
            ]
        case .startupProgressStatus:
            [
                .init("Before the integrations are counted") {
                    HAStartupProgressStatus(
                        phase: "Preparing startup",
                        detail: "Not everything is available until startup is finished",
                        value: nil
                    )
                    .environment(\.haProgressBarFixedPhase, Self.sampleSweep)
                },
                .init("Setting up, with the share set up") {
                    HAStartupProgressStatus(
                        phase: "Setting up integrations",
                        detail: "10 of 40 integrations set up · Starting for 12 s",
                        value: 0.25
                    )
                },
                .init("Finishing, the share no longer saying how far it is") {
                    HAStartupProgressStatus(
                        phase: "Finishing integration setup",
                        detail: "40 of 40 integrations set up · Starting for 31 s",
                        value: nil
                    )
                    .environment(\.haProgressBarFixedPhase, Self.sampleSweep)
                },
            ]
        case .startupProgressList:
            [
                .init("Being set up, with how long each has taken") {
                    HAStartupProgressList(
                        title: "Setting up now",
                        items: [
                            HAStartupProgressItem(id: "zwave_js", name: "Z-Wave", duration: "8.5 s"),
                            HAStartupProgressItem(id: "hue", name: "Philips Hue", duration: "2.1 s"),
                            HAStartupProgressItem(
                                id: "met",
                                name: "Meteorologisk institutt (Met.no)",
                                duration: "0.4 s"
                            ),
                        ]
                    ) { item in
                        Self.sampleIntegrationIcon(item)
                    }
                },
                .init("Failed to set up") {
                    HAStartupProgressList(
                        title: "Failed to set up",
                        items: [
                            HAStartupProgressItem(id: "matter", name: "Matter"),
                            HAStartupProgressItem(id: "bluetooth", name: "Bluetooth"),
                        ]
                    ) { item in
                        Self.sampleIntegrationIcon(item)
                    }
                },
            ]
        default:
            []
        }
    }

    /// Where the sweeping bars are held for the recorded images: midway across.
    private static let sampleSweep = 0.375

    private static func sampleIntegrationIcon(_ item: HAStartupProgressItem) -> some View {
        let icon: MaterialDesignIcons = switch item.id {
        case "zwave_js": .zWaveIcon
        case "hue": .lightbulbGroupIcon
        case "met": .weatherPartlyCloudyIcon
        case "bluetooth": .bluetoothIcon
        default: .puzzleIcon
        }
        return MaterialDesignIconsImage(icon: icon, size: HAStartupProgressList<EmptyView>.iconSize)
    }
}
#endif
