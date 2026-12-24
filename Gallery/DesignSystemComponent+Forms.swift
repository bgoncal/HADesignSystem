#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// The variants of the fields a form of the frontend is made of (`ha-form` and the selectors it
/// draws), kept apart from the rest of the library because each field shows several of the
/// selector options it is drawn for.
extension DesignSystemComponent {
    var formVariants: [DesignSystemComponentVariant] {
        switch self {
        case .textArea:
            [
                .init("Empty") { HATextArea(label: "Description", text: .constant("")) },
                .init("With text, required") {
                    HATextArea(
                        label: "Message",
                        text: .constant("The front door was left open.\nClose it before leaving."),
                        isRequired: true
                    )
                },
                .init("Disabled") { HATextArea(label: "Notes", text: .constant("Read only"), isDisabled: true) },
            ]
        case .codeEditor:
            [
                .init("YAML") {
                    HACodeEditor(
                        label: "Configuration",
                        text: .constant("title: Home\nviews:\n  - title: \"Living room\"\n    type: sections")
                    )
                    .frame(height: 120)
                },
            ]
        case .inputHelperText:
            [
                .init("Description") { HAInputHelperText("The address you reach the device at.") },
                .init("Error") { HAInputHelperText("Failed to connect", isError: true) },
            ]
        case .switchField:
            [
                .init("On") { HASwitchField(label: "Use SSL", isOn: .constant(true)) },
                .init("Off, with a description") {
                    HASwitchField(
                        label: "Verify SSL certificate",
                        helper: "Turn this off for a device with a certificate it signed itself.",
                        isOn: .constant(false)
                    )
                },
                .init("Disabled") { HASwitchField(label: "Enable polling", isOn: .constant(true), isDisabled: true) },
            ]
        case .radioGroup:
            [
                .init("One chosen, one disabled") {
                    HARadioGroup(
                        label: "Mode",
                        options: Self.sampleChoices,
                        selection: .constant("auto")
                    )
                },
                .init("Nothing chosen, no label") {
                    HARadioGroup(label: nil, options: Self.sampleChoices, selection: .constant(nil))
                },
            ]
        case .checkboxList:
            [
                .init("Some checked") {
                    HACheckboxList(label: "Modes", options: Self.sampleChoices, selection: .constant(["auto", "off"]))
                },
                .init("Disabled") {
                    HACheckboxList(label: nil, options: Self.sampleChoices, selection: .constant([]), isDisabled: true)
                },
            ]
        case .numberInput:
            [
                .init("Box with a unit") {
                    HANumberInput(label: "Scan interval", value: .constant(30), mode: .box, unit: "s")
                },
                .init("Box, empty, required, with a description") {
                    HANumberInput(
                        label: "Port",
                        value: .constant(nil),
                        helper: "The port the device listens on.",
                        mode: .box,
                        isRequired: true
                    )
                },
                .init("Slider") {
                    HANumberInput(label: "Brightness", value: .constant(40), minimum: 0, maximum: 100, unit: "%")
                },
                .init("Slider without a unit, any step") {
                    HANumberInput(label: "Offset", value: .constant(0.5), minimum: -2, maximum: 2, step: nil)
                },
            ]
        case .dateTimeInput:
            [
                .init("With a value") {
                    HADateTimeInput(value: .constant(Self.sampleMoment), label: "Start")
                },
                .init("Empty, with a description") {
                    HADateTimeInput(value: .constant(nil), label: "End", helper: "When the window closes.")
                },
            ]
        case .colorInput:
            [
                .init("With a colour") { HAColorInput(label: "Color", value: .constant([255, 160, 0])) },
                .init("Empty, with a description") {
                    HAColorInput(label: "Accent", value: .constant(nil), helper: "Used for the badge.")
                },
            ]
        case .colorTemperatureInput:
            [
                .init("Kelvin") { HAColorTemperatureInput(label: "Color temperature", value: .constant(4000)) },
                .init("Mired") {
                    HAColorTemperatureInput(
                        label: "Color temperature",
                        value: .constant(250),
                        minimum: 153,
                        maximum: 500,
                        isMired: true,
                        unit: "mired"
                    )
                },
            ]
        case .pickerList:
            [
                .init("Items, one ticked") {
                    NavigationStack {
                        HAPickerList(items: Self.samplePickerItems, selected: ["light.desk"], onPick: { _ in })
                            .navigationTitle("Entity")
                            .navigationBarTitleDisplayMode(.inline)
                    }
                    .frame(height: 300)
                },
                .init("In sections") {
                    NavigationStack {
                        HAPickerList(items: Self.sampleSectionedItems, onPick: { _ in })
                            .navigationTitle("Path")
                            .navigationBarTitleDisplayMode(.inline)
                    }
                    .frame(height: 400)
                },
            ]
        case .pickerField:
            [
                .init("Picked") {
                    HAPickerField(
                        label: "Entity",
                        value: "light.kitchen",
                        items: Self.samplePickerItems,
                        onChange: { _ in }
                    )
                },
                .init("Nothing picked, required, with a description") {
                    HAPickerField(
                        label: "Area",
                        value: nil,
                        items: [],
                        helper: "Where the device is.",
                        isRequired: true,
                        onChange: { _ in }
                    )
                },
                .init("A color") {
                    HAPickerField(
                        label: "Color",
                        value: "red",
                        items: [HAPickerItem(id: "red", primary: "Red", color: .red)],
                        onChange: { _ in }
                    )
                },
                .init("Not one of the items") {
                    HAPickerField(
                        label: "Device",
                        value: "a1b2c3",
                        items: [],
                        unknownItemText: "Unknown item",
                        onChange: { _ in }
                    )
                },
            ]
        case .multiPickerField:
            [
                .init("Two picked") {
                    HAMultiPickerField(
                        label: "Lights",
                        values: ["light.kitchen", "light.desk"],
                        items: Self.samplePickerItems,
                        onChange: { _ in }
                    )
                },
                .init("None picked, with a description") {
                    HAMultiPickerField(
                        label: "Options",
                        values: [],
                        items: Self.samplePickerItems,
                        helper: "Pick as many as you need.",
                        onChange: { _ in }
                    )
                },
            ]
        case .targetPicker:
            [
                .init("An area and an entity") {
                    HATargetPicker(
                        label: "Targets",
                        value: [.area: ["kitchen"], .entity: ["light.desk"]],
                        items: [
                            .area: [HAPickerItem(id: "kitchen", primary: "Kitchen", icon: .stoveIcon)],
                            .entity: Self.samplePickerItems,
                        ],
                        kindTitle: { $0.rawValue.capitalized },
                        onChange: { _ in }
                    )
                },
                .init("Nothing picked") {
                    HATargetPicker(
                        label: nil,
                        value: [:],
                        items: [.entity: Self.samplePickerItems],
                        kindTitle: { $0.rawValue.capitalized },
                        onChange: { _ in }
                    )
                },
            ]
        case .iconPicker:
            [
                .init("With an icon") { HAIconPicker(label: "Icon", value: "mdi:lightbulb-outline", onChange: { _ in
                }) },
                .init("Empty, with a placeholder") {
                    HAIconPicker(label: "Icon", value: nil, placeholder: "mdi:fan", onChange: { _ in })
                },
            ]
        case .imageCropper:
            [
                .init("A square, drawn round") {
                    HAImageCropper(
                        image: .cropperSample,
                        isRound: true,
                        selection: .constant(HAImageCropperSelection(
                            bounds: UIImage.cropperSample.size,
                            aspectRatio: 1
                        )),
                        accessibilityLabel: "Picture to crop"
                    )
                    .frame(height: 220)
                },
                .init("Any shape, with the edges' handles") {
                    HAImageCropper(
                        image: .cropperSample,
                        selection: .constant(HAImageCropperSelection(bounds: UIImage.cropperSample.size)),
                        accessibilityLabel: "Picture to crop"
                    )
                    .frame(height: 220)
                },
                .init("In its dialog, where the original can be kept") {
                    HAImageCropperDialog(
                        image: .cropperSample,
                        labels: HAImageCropperLabels(),
                        onCrop: { _ in },
                        onUseOriginal: {}
                    )
                    .frame(height: 420)
                },
                .init("A picture that could not be loaded") {
                    HAImageCropperDialog(image: nil, labels: HAImageCropperLabels(), onCrop: { _ in })
                        .frame(height: 200)
                },
            ]
        case .sortableRows:
            [
                .init("Three entities") {
                    HASortableRows(count: Self.samplePickerItems.count, name: { "\($0)" }, onMove: { _, _ in }) {
                        HAPickerField(
                            label: "Entity",
                            value: Self.samplePickerItems[$0].id,
                            items: Self.samplePickerItems,
                            onChange: { _ in }
                        )
                    }
                },
            ]
        case .formExpandable:
            [
                .init("Folded, with an icon and a description") {
                    HAFormExpandable(
                        title: "Advanced options",
                        description: "Change these only if needed.",
                        icon: .cogIcon
                    ) {
                        HAInput(label: "Timeout", text: .constant("10"), suffix: "s", type: .number)
                    }
                },
                .init("Unfolded") {
                    HAFormExpandable(title: "Network", isExpanded: true) {
                        HAInput(label: "Host", text: .constant("192.168.1.20"), type: .url)
                        HASwitchField(label: "Use SSL", isOn: .constant(true))
                    }
                },
            ]
        case .platformFields:
            PlatformFieldsSample.Part.allCases.flatMap { part in
                [
                    .init("\(part.title), on their own") { PlatformFieldsSample(part: part, isInForm: false) },
                    .init("\(part.title), in a form") { PlatformFieldsSample(part: part, isInForm: true) },
                ]
            }
        default:
            []
        }
    }

    static let sampleChoices = [
        HAChoiceOption(id: "auto", label: "Automatic"),
        HAChoiceOption(id: "manual", label: "Manual"),
        HAChoiceOption(id: "off", label: "Off"),
        HAChoiceOption(id: "eco", label: "Eco", isDisabled: true),
    ]

    private static let sampleSectionedItems = [
        HAPickerItem(id: "/home", primary: "Overview", secondary: "/home", icon: .homeIcon, section: "Dashboards"),
        HAPickerItem(id: "/map", primary: "Map", secondary: "/map", icon: .mapIcon, section: "Dashboards"),
        HAPickerItem(id: "/todo", primary: "To-do lists", secondary: "/todo", section: "Other routes"),
    ]

    static let samplePickerItems = [
        HAPickerItem(id: "light.kitchen", primary: "Kitchen", secondary: "Ceiling light", icon: .lightbulbIcon),
        HAPickerItem(id: "light.desk", primary: "Desk lamp", secondary: "Office", icon: .deskLampIcon),
        HAPickerItem(id: "switch.fan", primary: "Fan", secondary: "Bedroom", icon: .fanIcon),
    ]

    /// 21 December 2026, 18:30 UTC: the snapshots' time zone.
    static let sampleMoment = Date(timeIntervalSince1970: 1_797_877_800)
}
#endif
