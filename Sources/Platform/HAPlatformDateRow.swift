#if !os(watchOS)
import SwiftUI

/// A date, or a moment, in the system's look: what it is called with the system's compact picker
/// at its end. The picker always shows a date, so an empty field offers to set one instead.
struct HAPlatformDateRow: View {
    @Binding var value: Date?
    let label: String?
    var helper: String?
    var range: ClosedRange<Date> = .distantPast ... .distantFuture
    var components: DatePickerComponents = .date
    var canClear = false

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HAPlatformFieldBox {
                HStack(spacing: DesignSystem.Spaces.one) {
                    if let value {
                        if let label {
                            // A date with its time leaves little of a phone's width: the label
                            // then stands above them, not broken over lines.
                            ViewThatFits(in: .horizontal) {
                                picker(label, value)
                                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                                    Text(label)
                                    picker(label, value)
                                        .labelsHidden()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        } else {
                            picker("", value)
                                .labelsHidden()
                        }
                        if canClear {
                            HAPlatformClearButton { self.value = nil }
                        }
                    } else {
                        Text(label ?? "")
                        Spacer(minLength: .zero)
                        Button(HADesignSystemEnvironment.current.strings.add) {
                            value = Self.clamped(Date(), to: range)
                        }
                        .buttonStyle(.borderless)
                        .tint(.haPrimary)
                        .accessibilityHint(optional: label)
                    }
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }

    private func picker(_ label: String, _ value: Date) -> some View {
        DatePicker(label, selection: picked(value), in: range, displayedComponents: components)
            .datePickerStyle(.compact)
    }

    private func picked(_ value: Date) -> Binding<Date> {
        Binding(
            get: { Self.clamped(value, to: range) },
            set: { self.value = $0 }
        )
    }

    /// The moment, or the end of the range it is past: the picker takes none outside its range.
    static func clamped(_ date: Date, to range: ClosedRange<Date>) -> Date {
        min(max(date, range.lowerBound), range.upperBound)
    }
}

private extension View {
    @ViewBuilder
    func accessibilityHint(optional hint: String?) -> some View {
        if let hint {
            accessibilityHint(hint)
        } else {
            self
        }
    }
}

#Preview {
    Form {
        HAPlatformDateRow(value: .constant(Date(timeIntervalSince1970: 1_787_996_467)), label: "Start", canClear: true)
        HAPlatformDateRow(value: .constant(nil), label: "End", helper: "Leave empty for no end.")
    }
    .haComponentStyle(.platformRow)
}
#endif
