#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// The fields of a form in the system's look (`HAComponentStyle`), on their own or as the rows of
/// a `Form`, a few at a time.
struct PlatformFieldsSample: View {
    enum Part: String, CaseIterable {
        case text
        case numbers
        case time
        case choices
        case pickers

        var title: String {
            switch self {
            case .text: "Text and switches"
            case .numbers: "Numbers and colors"
            case .time: "Dates and times"
            case .choices: "Choices"
            case .pickers: "Pickers"
            }
        }

        /// How tall a form of the part's rows is, which has no height of its own.
        var formHeight: CGFloat {
            switch self {
            case .text: 620
            case .numbers: 560
            case .time: 660
            case .choices: 900
            case .pickers: 780
            }
        }
    }

    let part: Part
    let isInForm: Bool

    /// The system's time pickers follow the device's 24-hour setting unless the locale says how
    /// hours are counted, and are not equally tall in both.
    private static let locale = Locale(identifier: "en_US@hours=h12")

    var body: some View {
        content
            .environment(\.locale, Self.locale)
    }

    @ViewBuilder
    private var content: some View {
        if isInForm {
            Form { fields }
                .haComponentStyle(.platformRow)
                .frame(height: part.formHeight)
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) { fields }
                .haComponentStyle(.platform)
        }
    }

    @ViewBuilder
    private var fields: some View {
        switch part {
        case .text: text
        case .numbers: numbers
        case .time: time
        case .choices: choices
        case .pickers: pickers
        }
    }

    @ViewBuilder
    private var text: some View {
        HAInput(label: "Name", text: .constant("Morning lights"))
        HAInput(label: "Host", text: .constant(""), type: .url)
        HATextArea(label: "Message", text: .constant("The front door was left open."))
        HASwitchField(label: "Use SSL", helper: "Encrypts what is sent.", isOn: .constant(true))
        HAAlertView("The device did not answer.", alertType: .warning)
        HAFormExpandable(title: "Network", icon: .cogIcon, isExpanded: true) {
            HAInput(label: "Port", text: .constant("8123"), type: .number)
        }
    }

    @ViewBuilder
    private var numbers: some View {
        HANumberInput(label: "Scan interval", value: .constant(30), mode: .box, unit: "s")
        HANumberInput(label: "Brightness", value: .constant(40), minimum: 0, maximum: 100, unit: "%")
        HASlider(value: 20, label: "Volume", onChange: { _ in })
        HAColorInput(label: "Color", value: .constant([255, 160, 0]), helper: "Used for the badge.")
        HAColorTemperatureInput(label: "Color temperature", value: .constant(4000))
    }

    @ViewBuilder
    private var time: some View {
        HADateInput(value: .constant(DesignSystemComponent.sampleMoment), label: "Start date", canClear: true)
        HADateInput(value: .constant(nil), label: "End date", helper: "Leave empty for no end.")
        HADateTimeInput(value: .constant(DesignSystemComponent.sampleMoment), label: "Moment")
        HATimeInput(value: .constant(HATimeComponents(hours: 8, minutes: 5)), label: "Wake up")
        HATimeInput(
            value: .constant(HATimeComponents(hours: 7, minutes: 15, seconds: 30, period: .pm)),
            label: "With seconds",
            enableSecond: true,
            format: .twelve
        )
        HADurationInput(
            value: .constant(HATimeComponents(minutes: 30)),
            isNegative: .constant(true),
            label: "Offset",
            allowNegative: true
        )
    }

    @ViewBuilder
    private var choices: some View {
        HASelect(
            label: "Mode",
            options: [.init(id: "auto", title: "Automatic"), .init(id: "off", title: "Off")],
            selection: .constant("auto")
        )
        HARadioGroup(label: "Mode", options: DesignSystemComponent.sampleChoices, selection: .constant("auto"))
        HACheckboxList(label: "Modes", options: DesignSystemComponent.sampleChoices, selection: .constant(["auto"]))
        HASelectBox(
            options: [
                .init(id: "cloud", label: "Home Assistant Link", description: "The easiest way to connect."),
                .init(id: "manual", label: "Manual"),
            ],
            selection: .constant("cloud")
        )
        HAButtonToggleGroup(
            buttons: [.init(id: "day", label: "Day"), .init(id: "week", label: "Week")],
            selection: .constant("week"),
            fullWidth: true
        )
    }

    @ViewBuilder
    private var pickers: some View {
        HAPickerField(
            label: "Entity",
            value: "light.kitchen",
            items: DesignSystemComponent.samplePickerItems,
            onChange: { _ in }
        )
        HAPickerField(label: "Area", value: nil, items: [], helper: "Where the device is.", onChange: { _ in })
        HAMultiPickerField(
            label: "Lights",
            values: ["light.kitchen", "light.desk"],
            items: DesignSystemComponent.samplePickerItems,
            onChange: { _ in }
        )
        HATargetPicker(
            label: "Targets",
            value: [.area: ["kitchen"], .entity: ["light.desk"]],
            items: [
                .area: [HAPickerItem(id: "kitchen", primary: "Kitchen", icon: .stoveIcon)],
                .entity: DesignSystemComponent.samplePickerItems,
            ],
            kindTitle: { $0.rawValue.capitalized },
            onChange: { _ in }
        )
    }
}

#Preview {
    ScrollView {
        PlatformFieldsSample(part: .text, isInForm: false)
            .padding()
    }
}
#endif
