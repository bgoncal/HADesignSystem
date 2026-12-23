#if os(iOS)
@testable import HADesignSystemKit
import Testing

/// Which font a CSS family list comes to: the first the device has, and never one to download.
struct HAFontFamilyTests {
    @Test func theFirstInstalledFamilyIsTaken() {
        #expect(HAFontFamily.first(of: ["Tungsten", "georgia", "Menlo"]) == .installed("Georgia"))
        #expect(HAFontFamily.first(of: ["Tungsten", "Antonio"]) == nil)
        #expect(HAFontFamily.first(of: []) == nil)
    }

    @Test(arguments: HAGenericFontFamily.allCases)
    func aGenericFamilyIsTheSystemsWhateverFollows(generic: HAGenericFontFamily) {
        #expect(HAFontFamily.first(of: ["Not installed", generic.rawValue.uppercased(), "Georgia"]) == generic.family)
    }

    @Test func theGenericFamiliesAreTheSystemsDesigns() {
        #expect(HAFontFamily.first(of: ["system-ui"]) == .system)
        #expect(HAFontFamily.first(of: ["sans-serif"]) == .system)
        #expect(HAFontFamily.first(of: ["serif"]) == .systemDesign(.serif))
        #expect(HAFontFamily.first(of: ["ui-rounded"]) == .systemDesign(.rounded))
        #expect(HAFontFamily.first(of: ["monospace"]) == .systemDesign(.monospaced))
    }
}
#endif
