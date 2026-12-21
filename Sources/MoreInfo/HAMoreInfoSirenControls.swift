#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// What a siren can be set to before it sounds: a tone, a volume, how long, then two buttons to
/// turn it on with them, or off. The SwiftUI counterpart of the frontend's
/// `ha-more-info-siren-advanced-controls`, the dialog `more-info-siren` opens with "More controls".
///
/// The volume and the duration are typed in as the frontend's number fields have them, a percent
/// and seconds; an empty field leaves the siren's own.
public struct HAMoreInfoSirenControls: View {
    private let tones: [HASelectOption<String>]
    @Binding private var tone: String
    @Binding private var volume: String
    @Binding private var duration: String
    private let hasVolume: Bool
    private let hasDuration: Bool
    private let labels: Labels
    private let onTurnOn: () -> Void
    private let onTurnOff: () -> Void

    /// What the fields and the buttons are called.
    public struct Labels {
        public var tone: String
        public var volume: String
        public var duration: String
        public var turnOn: String
        public var turnOff: String

        public init(
            tone: String = "Tone",
            volume: String = "Volume",
            duration: String = "Duration",
            turnOn: String = "Turn on",
            turnOff: String = "Turn off"
        ) {
            self.tone = tone
            self.volume = volume
            self.duration = duration
            self.turnOn = turnOn
            self.turnOff = turnOff
        }
    }

    /// `ha-control-button { width: 64px; height: 64px }`.
    private static let buttonSize: CGFloat = 64

    /// - Parameters:
    ///   - tones: The siren's tones; none for a siren that has one sound, and the field is left out.
    ///   - tone: The id of the tone chosen, empty for none.
    ///   - volume: The volume typed in, `nil` for a siren whose volume cannot be set.
    ///   - duration: The seconds typed in, `nil` for a siren that sounds as long as it sounds.
    public init(
        tones: [HASelectOption<String>],
        tone: Binding<String>,
        volume: Binding<String>?,
        duration: Binding<String>?,
        labels: Labels = Labels(),
        onTurnOn: @escaping () -> Void,
        onTurnOff: @escaping () -> Void
    ) {
        self.tones = tones
        _tone = tone
        _volume = volume ?? .constant("")
        _duration = duration ?? .constant("")
        self.hasVolume = volume != nil
        self.hasDuration = duration != nil
        self.labels = labels
        self.onTurnOn = onTurnOn
        self.onTurnOff = onTurnOff
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            // `.options { flex-direction: column; gap: var(--ha-space-4) }`
            if !tones.isEmpty {
                HASelect(label: labels.tone, options: tones, selection: $tone)
            }
            if hasVolume {
                HAInput(label: labels.volume, text: $volume) {
                    Text(verbatim: "%")
                }
                .keyboardType(.numberPad)
            }
            if hasDuration {
                HAInput(label: labels.duration, text: $duration) {
                    Text(verbatim: "s")
                }
                .keyboardType(.numberPad)
            }
            // `.controls { justify-content: center; gap: var(--ha-space-4) }`, 16 points under the
            // fields as its `margin-top` puts it.
            HStack(spacing: DesignSystem.Spaces.two) {
                HAControlButton(
                    icon: .playIcon,
                    label: labels.turnOn,
                    size: Self.buttonSize,
                    cornerRadius: DesignSystem.CornerRadius.two,
                    iconSize: 24,
                    action: onTurnOn
                )
                HAControlButton(
                    icon: .stopIcon,
                    label: labels.turnOff,
                    size: Self.buttonSize,
                    cornerRadius: DesignSystem.CornerRadius.two,
                    iconSize: 24,
                    action: onTurnOff
                )
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    HAMoreInfoSirenControls(
        tones: [HASelectOption(id: "fire", title: "Fire"), HASelectOption(id: "ding", title: "Ding")],
        tone: .constant("fire"),
        volume: .constant("80"),
        duration: .constant(""),
        onTurnOn: {},
        onTurnOff: {}
    )
    .padding()
}

extension HAMoreInfoSirenControls: FrontendComponent {
    public static var frontendComponentName: String { "ha-more-info-siren-advanced-controls" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
