#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// Asks which part of a picture is kept, in a sheet: the frontend's `image-cropper-dialog`. Its
/// confirming button hands back the part selected; the button under the picture keeps the picture
/// as it is, where that is offered.
///
/// It cuts nothing itself: what is kept, and what file it is written as, is the caller's.
public struct HAImageCropperDialog: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selection: HAImageCropperSelection
    private let image: UIImage?
    private let isRound: Bool
    private let labels: HAImageCropperLabels
    private let onCrop: (CGRect) -> Void
    private let onUseOriginal: (() -> Void)?

    /// - Parameters:
    ///   - image: The picture, a point to a pixel. `nil` says it could not be loaded.
    ///   - isRound: Draws the selection as a circle, or an ellipse.
    ///   - aspectRatio: The width over the height of what is kept, `nil` for any.
    ///   - onCrop: Called with the part to keep, in whole pixels of the picture.
    ///   - onUseOriginal: Called to keep the picture whole; without it that is not offered.
    public init(
        image: UIImage?,
        isRound: Bool = false,
        aspectRatio: Double? = nil,
        labels: HAImageCropperLabels,
        onCrop: @escaping (CGRect) -> Void,
        onUseOriginal: (() -> Void)? = nil
    ) {
        self.image = image
        self.isRound = isRound
        self.labels = labels
        self.onCrop = onCrop
        self.onUseOriginal = onUseOriginal
        _selection = State(initialValue: HAImageCropperSelection(
            bounds: image?.size ?? CGSize(width: 1, height: 1),
            aspectRatio: aspectRatio
        ))
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let image {
                    VStack(spacing: DesignSystem.Spaces.two) {
                        HAImageCropper(
                            image: image,
                            isRound: isRound,
                            selection: $selection,
                            accessibilityLabel: labels.title
                        )
                        if let onUseOriginal {
                            Button(labels.useOriginal) {
                                onUseOriginal()
                                dismiss()
                            }
                            .buttonStyle(.secondaryButton)
                        }
                    }
                } else {
                    HAAlertView(labels.loadError, alertType: .error)
                        .frame(maxHeight: .infinity, alignment: .top)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .navigationTitle(labels.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(labels.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(labels.crop) {
                        onCrop(selection.pixels)
                        dismiss()
                    }
                    .disabled(image == nil)
                }
            }
        }
        // Moving the selection is a drag like the one that puts a sheet away.
        .interactiveDismissDisabled()
    }
}

#Preview {
    HAImageCropperDialog(
        image: UIImage(systemSymbol: .photo),
        labels: HAImageCropperLabels(),
        onCrop: { _ in },
        onUseOriginal: {}
    )
}

extension HAImageCropperDialog: FrontendComponent {
    public static var frontendComponentName: String { "image-cropper-dialog" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
