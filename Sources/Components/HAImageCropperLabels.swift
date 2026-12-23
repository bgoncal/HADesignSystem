import Foundation

/// The words of an ``HAImageCropperDialog``, with the frontend's (`ui.dialogs.image_cropper.*`) as
/// defaults.
public struct HAImageCropperLabels: Equatable, Sendable {
    public var title: String
    /// Keeps the part selected.
    public var crop: String
    /// Keeps the picture as it is.
    public var useOriginal: String
    public var cancel: String
    /// What is said in the place of a picture that could not be loaded.
    public var loadError: String

    public init(
        title: String = "Picture to crop",
        crop: String = "Crop",
        useOriginal: String = "Use original",
        cancel: String = "Cancel",
        loadError: String = "This picture could not be loaded. Try another file."
    ) {
        self.title = title
        self.crop = crop
        self.useOriginal = useOriginal
        self.cancel = cancel
        self.loadError = loadError
    }
}
