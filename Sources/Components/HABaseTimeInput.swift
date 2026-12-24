#if !os(watchOS)
import SwiftUI

/// A row of colon-separated number boxes for entering a time or a span — days, hours, minutes,
/// seconds, milliseconds, and an AM/PM select on a 12-hour clock. The SwiftUI counterpart of the
/// frontend's `ha-base-time-input`.
///
/// This is the shared machinery, not a control to reach for directly: use ``HATimeInput`` for a
/// time of day and ``HADurationInput`` for a span, exactly as the frontend wraps this element.
///
/// Which boxes appear is the caller's choice, because it is the wrapper's: `ha-duration-input`
/// shows days and seconds for a script delay but hides both for a simple "wait 5 minutes".
///
/// In the system's look (``HAComponentStyle``) each number has a rounded box of its own with its unit under
/// it, and the half of the day is a segmented control.
public struct HABaseTimeInput: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.haRadii) private var radii
    @Environment(\.haTextColors) private var textColors

    /// Whether hours run 0–23 or 1–12 beside an AM/PM select.
    public enum Format: Sendable {
        case twelve
        case twentyFour
    }

    /// The row is 56pt tall, matching the frontend's filled fields — the same height as a Material
    /// text field, which is what these boxes are.
    private static let rowHeight: CGFloat = 56
    /// `.time-separator` is a fixed 12px column, narrower than a box so the colon reads as
    /// punctuation between the numbers rather than as another field.
    private static let separatorWidth: CGFloat = 12
    /// `ha-input { width: 60px }`. Fixed rather than flexible: the frontend's wrap is sized to its
    /// content, so the row of boxes is as wide as the boxes and no wider. A `TextField` left to
    /// itself would swallow the whole container instead.
    private static let boxWidth: CGFloat = 60
    /// `ha-input::part(wa-base) { padding: 4px }`, and 16px where the row begins.
    private static let boxInset: CGFloat = 4
    private static let rowInset: CGFloat = 16
    /// How much of its neighbours the colon's column covers: `margin-inline: -4px`.
    private static let separatorOverlap: CGFloat = 4
    /// `--ha-font-size-m`, which the numbers and the AM/PM select are written in.
    private static let valueFontSize: CGFloat = 14
    /// A box's caption is its floating label, raised: three quarters of the value's size.
    private static let captionFontSize: CGFloat = 10.5
    /// Where a caption and a number sit in the row, from its top: a filled field's raised label
    /// and the value under it.
    private static let captionTop: CGFloat = 11.5
    private static let valueTop: CGFloat = 25
    /// The AM/PM select's share of the row.
    private static let periodWidth: CGFloat = 80

    @ScaledMetric private var platformBoxWidth: CGFloat = 60
    @Binding private var value: HATimeComponents
    private let label: String?
    private let helper: String?
    private let required: Bool
    private let disabled: Bool
    private let format: Format
    private let enableDay: Bool
    private let enableSecond: Bool
    private let enableMillisecond: Bool
    private let noHoursLimit: Bool
    private let clearable: Bool
    private let dayLabel: String
    private let hourLabel: String
    private let minuteLabel: String
    private let secondLabel: String
    private let millisecondLabel: String
    private let onClear: (() -> Void)?

    /// - Parameters:
    ///   - noHoursLimit: Lets the hours box exceed a day's worth, which a duration needs and a time
    ///     of day does not.
    ///   - clearable: Shows a clear button at the end of the row. The frontend hides it when the
    ///     field is required or disabled, and so does this.
    public init(
        value: Binding<HATimeComponents>,
        label: String? = nil,
        helper: String? = nil,
        required: Bool = false,
        disabled: Bool = false,
        format: Format = .twentyFour,
        enableDay: Bool = false,
        enableSecond: Bool = false,
        enableMillisecond: Bool = false,
        noHoursLimit: Bool = false,
        clearable: Bool = false,
        dayLabel: String = "dd",
        hourLabel: String = "hh",
        minuteLabel: String = "mm",
        secondLabel: String = "ss",
        millisecondLabel: String = "ms",
        onClear: (() -> Void)? = nil
    ) {
        self._value = value
        self.label = label
        self.helper = helper
        self.required = required
        self.disabled = disabled
        self.format = format
        self.enableDay = enableDay
        self.enableSecond = enableSecond
        self.enableMillisecond = enableMillisecond
        self.noHoursLimit = noHoursLimit
        self.clearable = clearable
        self.dayLabel = dayLabel
        self.hourLabel = hourLabel
        self.minuteLabel = minuteLabel
        self.secondLabel = secondLabel
        self.millisecondLabel = millisecondLabel
        self.onClear = onClear
    }

    /// 23 on a 24-hour clock, 12 on a 12-hour one, and unbounded for a duration — a span of 40
    /// hours is a perfectly good answer where a time of day is not.
    private var hourMax: Int? {
        if noHoursLimit {
            return nil
        }
        return format == .twelve ? 12 : 23
    }

    private var showsClearButton: Bool {
        clearable && !required && !disabled
    }

    public var body: some View {
        if style.isPlatform {
            platformField
        } else {
            frontendField
        }
    }

    private var platformField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HAPlatformFieldBox {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    if let label {
                        HAPlatformLabel(text: required ? "\(label) *" : label)
                    }
                    platformBoxes
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
        .disabled(disabled)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(optional: label)
    }

    private var platformBoxes: some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.half) {
            if enableDay {
                platformBox(dayLabel, value: $value.days, max: nil, pad: 1)
                platformSeparator
            }
            platformBox(hourLabel, value: $value.hours, max: hourMax, pad: 1)
            platformSeparator
            platformBox(minuteLabel, value: $value.minutes, max: 59, pad: 2)
            if enableSecond {
                platformSeparator
                platformBox(secondLabel, value: $value.seconds, max: 59, pad: 2)
            }
            if enableMillisecond {
                platformSeparator
                platformBox(millisecondLabel, value: $value.milliseconds, max: 999, pad: 3)
            }
            if format == .twelve {
                Picker("", selection: $value.period) {
                    ForEach(HADayPeriod.allCases, id: \.self) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .padding(.leading, DesignSystem.Spaces.one)
            }
            if showsClearButton {
                HAPlatformClearButton { onClear?() }
                    .padding(.vertical, DesignSystem.Spaces.one)
            }
        }
    }

    private var platformSeparator: some View {
        Text(verbatim: ":")
            .foregroundStyle(.secondary)
            .padding(.vertical, DesignSystem.Spaces.half)
            .accessibilityHidden(true)
    }

    private func platformBox(_ caption: String, value: Binding<Int>, max: Int?, pad: Int) -> some View {
        VStack(spacing: 2) {
            TextField("", text: Self.textBinding(for: value, max: max, pad: pad))
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .keyboardType(.numberPad)
                .padding(.vertical, DesignSystem.Spaces.half)
                .background(
                    Color(uiColor: .tertiarySystemFill),
                    in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one, style: .continuous)
                )
                .accessibilityLabel(caption)
            Text(caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .accessibilityHidden(true)
        }
        .frame(minWidth: 36, maxWidth: platformBoxWidth)
    }

    private var frontendField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            if let label {
                Text(required ? "\(label) *" : label)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary, unless: disabled ? Color.haDisabled : nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            fields
            if let helper {
                Text(helper)
                    .haFont(.system(size: 12))
                    .haTextStyle(.secondary, unless: disabled ? Color.haDisabled : nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .opacity(disabled ? 0.5 : 1)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(optional: label)
    }

    private var fields: some View {
        HStack(spacing: 0) {
            if enableDay {
                box(dayLabel, value: $value.days, max: nil, pad: 1, isFirst: true)
                separator
            }
            box(hourLabel, value: $value.hours, max: hourMax, pad: 1, isFirst: !enableDay)
            separator
            box(
                minuteLabel,
                value: $value.minutes,
                max: 59,
                pad: 2,
                isLast: endsWithBox && !enableSecond && !enableMillisecond
            )
            if enableSecond {
                separator
                box(secondLabel, value: $value.seconds, max: 59, pad: 2, isLast: endsWithBox && !enableMillisecond)
                if enableMillisecond {
                    separator
                }
            }
            if enableMillisecond {
                box(millisecondLabel, value: $value.milliseconds, max: 999, pad: 3, isLast: endsWithBox)
            }
            if format == .twelve {
                periodSelect
            }
            if showsClearButton {
                clearButton
            }
        }
        .frame(height: Self.rowHeight)
        .background(Color.haFormBackground)
        // Rounded at the top and square at the bottom, so the underline below reads as one
        // continuous rule under the whole row rather than as a border around each box.
        .clipShape(TopRoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.half)))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.haBorderNeutralLoud)
                .frame(height: DesignSystem.Border.Width.default)
        }
    }

    private var separator: some View {
        Text(":")
            .haFont(.system(size: Self.valueFontSize))
            .foregroundStyle(HAFormLabelStyle())
            .frame(width: Self.separatorWidth)
            .padding(.horizontal, -Self.separatorOverlap)
    }

    /// Whether the row's last element is a number box, with no select or clear button after it.
    private var endsWithBox: Bool {
        format != .twelve && !showsClearButton
    }

    /// - Parameters:
    ///   - isFirst: whether the box opens the row, where its number starts further in.
    ///   - isLast: whether it closes the row, where its number ends further in.
    private func box(
        _ caption: String,
        value: Binding<Int>,
        max: Int?,
        pad: Int,
        isFirst: Bool = false,
        isLast: Bool = false
    ) -> some View {
        ZStack(alignment: .topLeading) {
            // Its floating label, which starts at the same place in every box.
            Text(required ? "\(caption)*" : caption)
                .haFont(.system(size: Self.captionFontSize))
                .foregroundStyle(HAFormLabelStyle())
                .padding(.leading, Self.rowInset)
                .padding(.top, Self.captionTop)
            TextField("", text: Self.textBinding(for: value, max: max, pad: pad))
                .haFont(.system(size: Self.valueFontSize))
                .multilineTextAlignment(.center)
                .keyboardType(.numberPad)
                .disabled(disabled)
                .padding(.leading, isFirst ? Self.rowInset : Self.boxInset)
                .padding(.trailing, isLast ? Self.rowInset : Self.boxInset)
                .padding(.top, Self.valueTop)
        }
        .frame(width: Self.boxWidth, height: Self.rowHeight, alignment: .topLeading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(caption))
    }

    /// The boxes are `type="number"` inputs in the frontend, which reject non-digits and clamp to
    /// `max` for free. A SwiftUI `TextField` does neither, so the same guarantees are applied here:
    /// anything that is not a digit is dropped, and the result is capped.
    private static func textBinding(for value: Binding<Int>, max: Int?, pad: Int) -> Binding<String> {
        Binding(
            get: { String(value.wrappedValue).leftPadded(to: pad) },
            set: { text in
                let digits = text.filter(\.isNumber)
                let entered = Int(digits) ?? 0
                value.wrappedValue = max.map { Swift.min(entered, $0) } ?? entered
            }
        )
    }

    private var periodSelect: some View {
        Menu {
            Picker("", selection: $value.period) {
                ForEach(HADayPeriod.allCases, id: \.self) { period in
                    Text(period.rawValue).tag(period)
                }
            }
        } label: {
            // Measured on the frontend's select: its text 12pt in, its arrow's box ending 12pt
            // from the row's end, 80pt in all.
            HStack(spacing: .zero) {
                Text(value.period.rawValue)
                    .haFont(.system(size: Self.valueFontSize))
                    .foregroundStyle(textColors.primary)
                Spacer(minLength: .zero)
                MaterialDesignIconsImage(icon: .menuDownIcon, size: 22)
                    .foregroundStyle(HAFormLabelStyle())
            }
            .padding(.leading, DesignSystem.Spaces.oneAndHalf)
            .padding(.trailing, DesignSystem.Spaces.oneAndHalf)
            .frame(width: Self.periodWidth)
        }
        .disabled(disabled)
    }

    private var clearButton: some View {
        Button {
            onClear?()
        } label: {
            MaterialDesignIconsImage(icon: .closeIcon, size: 18)
                .haSecondaryText()
                .frame(width: DesignSystem.Spaces.five)
                .frame(maxHeight: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.dismissAlert))
    }
}

private extension String {
    /// `_formatValue` in the frontend, which pads with zeroes to a fixed width so the boxes do not
    /// jump between "5" and "05" as you type.
    func leftPadded(to width: Int) -> String {
        count >= width ? self : String(repeating: "0", count: width - count) + self
    }
}

#Preview("Platform") {
    Form {
        HABaseTimeInput(
            value: .constant(HATimeComponents(hours: 2, minutes: 30, period: .pm)),
            label: "12-hour",
            format: .twelve,
            enableSecond: true
        )
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
        HABaseTimeInput(value: .constant(HATimeComponents(hours: 14, minutes: 30)), label: "Time")
        HABaseTimeInput(
            value: .constant(HATimeComponents(hours: 2, minutes: 30, period: .pm)),
            label: "12-hour",
            format: .twelve
        )
        HABaseTimeInput(
            value: .constant(HATimeComponents(days: 1, hours: 2, minutes: 30, seconds: 15, milliseconds: 250)),
            label: "Everything",
            helper: "Days through milliseconds",
            enableDay: true,
            enableSecond: true,
            enableMillisecond: true,
            noHoursLimit: true,
            clearable: true
        )
    }
    .padding()
}

extension HABaseTimeInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-base-time-input" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
