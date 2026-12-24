#if !os(watchOS)
import SwiftUI

/// A moment, as a date and a time of day: the date's field with the time's boxes beside it. The
/// SwiftUI counterpart of the frontend's `ha-selector-datetime`, an `ha-date-input` and an
/// `ha-time-input` side by side.
///
/// In the system's look (``HAComponentStyle``) it is the system's compact picker of both.
public struct HADateTimeInput: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.calendar) private var calendar
    @Binding private var value: Date?
    private let label: String?
    private let helper: String?
    private let isRequired: Bool
    private let isDisabled: Bool

    public init(
        value: Binding<Date?>,
        label: String? = nil,
        helper: String? = nil,
        isRequired: Bool = false,
        isDisabled: Bool = false
    ) {
        _value = value
        self.label = label
        self.helper = helper
        self.isRequired = isRequired
        self.isDisabled = isDisabled
    }

    /// The day of the moment, keeping its time of day when another day is picked.
    private var day: Binding<Date?> {
        Binding(
            get: { value },
            set: { newDay in
                guard let newDay else {
                    value = nil
                    return
                }
                let time = calendar.dateComponents([.hour, .minute, .second], from: value ?? newDay)
                var parts = calendar.dateComponents([.year, .month, .day], from: newDay)
                parts.hour = time.hour
                parts.minute = time.minute
                parts.second = time.second
                value = calendar.date(from: parts)
            }
        )
    }

    /// The time of day of the moment, on the day it is on, or today before a day is picked.
    private var time: Binding<HATimeComponents> {
        Binding(
            get: {
                let parts = calendar.dateComponents([.hour, .minute, .second], from: value ?? Date())
                return HATimeComponents(hours: parts.hour ?? 0, minutes: parts.minute ?? 0, seconds: parts.second ?? 0)
            },
            set: { newTime in
                var parts = calendar.dateComponents([.year, .month, .day], from: value ?? Date())
                parts.hour = newTime.hours
                parts.minute = newTime.minutes
                parts.second = newTime.seconds
                value = calendar.date(from: parts)
            }
        )
    }

    public var body: some View {
        if style.isPlatform {
            platformField
        } else {
            frontendField
        }
    }

    private var platformField: some View {
        HAPlatformDateRow(
            value: $value,
            label: label.map { isRequired ? "\($0) *" : $0 },
            helper: helper,
            components: [.date, .hourAndMinute]
        )
        .disabled(isDisabled)
    }

    private var frontendField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .bottom, spacing: DesignSystem.Spaces.one) {
                    HADateInput(value: day, label: label, disabled: isDisabled, required: isRequired)
                    HATimeInput(
                        value: time,
                        required: isRequired,
                        disabled: isDisabled,
                        enableSecond: true,
                        format: .twentyFour
                    )
                    .fixedSize()
                }
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    HADateInput(value: day, label: label, disabled: isDisabled, required: isRequired)
                    HATimeInput(
                        value: time,
                        required: isRequired,
                        disabled: isDisabled,
                        enableSecond: true,
                        format: .twentyFour
                    )
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }
}

#Preview("Platform") {
    Form {
        HADateTimeInput(value: .constant(Date(timeIntervalSince1970: 1_767_000_000)), label: "Start")
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HADateTimeInput(value: .constant(Date(timeIntervalSince1970: 1_767_000_000)), label: "Start")
        HADateTimeInput(value: .constant(nil), label: "End", helper: "When the window closes.")
    }
    .padding()
}

extension HADateTimeInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-selector-datetime" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
