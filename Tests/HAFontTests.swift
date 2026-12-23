#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// A font of the design system with and without a theme that changes text.
struct HAFontTests {
    private static func typography(
        lengths: [String: Double] = [:],
        numbers: [String: Double] = [:],
        fontFamilies: [String: [String]] = [:]
    ) -> HAThemeTypography? {
        HAThemeTypography(lengths: lengths, numbers: numbers, fontFamilies: fontFamilies)
    }

    /// What keeps every screen as it was: without a theme each is the very font SwiftUI has.
    @Test func withoutAThemeItIsSwiftUIsOwnFont() {
        let pairs: [(HAFont, Font)] = [
            (.largeTitle, .largeTitle), (.title, .title), (.title2, .title2), (.title3, .title3),
            (.headline, .headline), (.body, .body), (.callout, .callout), (.subheadline, .subheadline),
            (.footnote, .footnote), (.caption, .caption), (.caption2, .caption2),
            (.caption3, .system(size: 10)), (.cardHeader, .title2), (.headingCardTitle, .system(size: 16)),
            (.headingCardSubtitle, .system(size: 14, weight: .medium)),
            (.footnote.weight(.semibold), .footnote.weight(.semibold)),
            (.callout.bold(), .callout.bold()),
            (.footnote.monospaced(), .footnote.monospaced()),
            (.system(size: 24).monospacedDigit(), .system(size: 24).monospacedDigit()),
            (.system(size: 14, weight: .medium), .system(size: 14, weight: .medium)),
            (.system(.body, design: .monospaced), .system(.body, design: .monospaced)),
        ]
        for (font, own) in pairs {
            #expect(font.font == own)
            #expect(font.font(in: nil, dynamicTypeSize: .large) == own)
        }
    }

    @Test func aThemeThatOnlySaysTheDefaultsChangesNothing() {
        #expect(Self.typography() == nil)
        #expect(Self.typography(
            lengths: ["ha-font-size-m": 14, "ha-font-size-2xl": 24],
            numbers: ["ha-font-size-scale": 1, "ha-font-weight-normal": 400, "ha-font-weight-bold": 700],
            fontFamilies: [
                "ha-font-family-body": ["-apple-system", "Roboto"],
                "ha-font-family-code": ["ui-monospace", "Menlo"],
            ]
        ) == nil)
    }

    @Test func aFactorMultipliesWhatTheTextSizeOfTheDeviceMakesOfIt() {
        let typography = Self.typography(numbers: ["ha-font-size-scale": 1.5])

        #expect(HAFont.body.points(at: .large) == 17)
        #expect(HAFont.body.points(at: .accessibility3) > 34)
        #expect(HAFont.system(size: 14).points(at: .accessibility3) == 14)
        for size in [DynamicTypeSize.large, .accessibility3] {
            #expect(HAFont.body.font(in: typography, dynamicTypeSize: size)
                == .system(size: HAFont.body.points(at: size) * 1.5).weight(.regular))
        }
        #expect(HAFont.system(size: 14, weight: .medium).font(in: typography, dynamicTypeSize: .large)
            == .system(size: 21).weight(.medium))
    }

    @Test func aSizeOfItsOwnGoesBeforeTheScale() throws {
        let typography = try #require(Self.typography(
            lengths: ["ha-font-size-l": 15, "ha-font-size-m": 0],
            numbers: ["ha-font-size-scale": 2]
        ))

        #expect(typography.factor(.large) == 15.0 / 16)
        #expect(typography.factor(.medium) == 2)
        #expect(Self.typography(numbers: ["ha-font-size-scale": 0]) == nil)
    }

    @Test func aHeaderHasVariablesOfItsOwn() throws {
        let own = try #require(Self.typography(
            lengths: ["ha-card-header-font-size": 21, "ha-heading-card-title-font-size": 24],
            numbers: ["ha-heading-card-subtitle-font-weight": 700],
            fontFamilies: ["ha-card-header-font-family": ["Georgia"]]
        ))
        #expect(own.factor(.cardHeader) == 21.0 / 24)
        #expect(own.factor(.headingCardTitle) == 1.5)
        #expect(own.factor(.headingCardSubtitle) == 1)
        #expect(own.weight(.headingCardSubtitle) == .bold)
        #expect(own.weight(.headingCardTitle) == nil)
        #expect(own.cardHeader == .installed("Georgia"))
        #expect(own.body == nil)

        let scale = try #require(Self.typography(
            lengths: ["ha-font-size-2xl": 36],
            fontFamilies: ["ha-font-family-body": ["Georgia"]]
        ))
        #expect(scale.factor(.cardHeader) == 1.5)
        #expect(scale.cardHeader == .installed("Georgia"))
    }

    @Test func aWeightIsTheThemesOnlyWhereItSaysAnother() throws {
        let typography = try #require(Self.typography(numbers: [
            "ha-font-weight-normal": 300, "ha-font-weight-medium": 500, "ha-font-weight-bold": 5000,
        ]))

        #expect(typography.weight(Font.Weight.regular) == .light)
        #expect(typography.weight(Font.Weight.medium) == nil)
        #expect(typography.weight(Font.Weight.semibold) == nil)
        #expect(HAFont.body.font(in: typography, dynamicTypeSize: .large) == .body.weight(.light))
        #expect(HAFont.headline.font(in: typography, dynamicTypeSize: .large) == .headline)
    }

    @Test func codeTakesTheFamilyForCode() {
        let typography = Self.typography(fontFamilies: [
            "ha-font-family-body": ["Georgia"], "ha-font-family-code": ["Menlo"],
        ])
        let size = HAFont.footnote.points(at: .large)

        #expect(HAFont.footnote.font(in: typography, dynamicTypeSize: .large)
            == .custom("Georgia", fixedSize: size).weight(.regular))
        #expect(HAFont.footnote.monospaced().font(in: typography, dynamicTypeSize: .large)
            == .custom("Menlo", fixedSize: size).weight(.regular))
    }

    @Test(arguments: zip(
        [100.0, 200, 300, 400, 500, 600, 700, 800, 900],
        [Font.Weight.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    ))
    func aCSSWeightIsTheSystemsOfTheSameName(css: Double, weight: Font.Weight) {
        #expect(Font.Weight(css: css) == weight)
    }
}
#endif
