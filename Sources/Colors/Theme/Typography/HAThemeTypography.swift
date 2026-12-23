import SwiftUI

/// What a theme does to text other than colour it, for one mode: its families, how much larger or
/// smaller than the frontend's its sizes are, and its weights.
///
/// Read once from the theme's `--ha-font-family-body` and `-code`, `--ha-font-size-*` with
/// `--ha-font-size-scale`, `--ha-font-weight-light`, `-normal`, `-medium` and `-bold`, and what a card's
/// header and a heading card have of their own. `--ha-font-family-heading` is not here: the frontend
/// reads it for the titles that are the system's bars in the app.
struct HAThemeTypography: Equatable, Hashable, Sendable {
    /// `nil` leaves the text of that kind in its own font.
    let body: HAFontFamily?
    let code: HAFontFamily?
    let cardHeader: HAFontFamily?
    private let factors: [HAFontSizeToken: Double]
    private let weights: [HAFontWeightToken: Double]
    /// Only what a text's own variables say: without one it goes with its size and weight.
    private let roleFactors: [HAFontRole: Double]
    private let roleWeights: [HAFontRole: Double]

    /// `nil` when the theme leaves text as the frontend has it.
    init?(lengths: [String: Double], numbers: [String: Double], fontFamilies: [String: [String]]) {
        func family(_ name: String) -> HAFontFamily? {
            fontFamilies[name].flatMap(HAFontFamily.first(of:))
        }
        /// The system's font is what text has already.
        func changing(_ family: HAFontFamily?, from own: HAFontFamily) -> HAFontFamily? {
            family == own ? nil : family
        }
        let body = family("ha-font-family-body")
        self.body = changing(body, from: .system)
        self.cardHeader = changing(family("ha-card-header-font-family") ?? body, from: .system)
        self.code = changing(family("ha-font-family-code"), from: .systemDesign(.monospaced))

        /// How a size of the theme's compares to the frontend's.
        func factor(_ name: String, of token: HAFontSizeToken) -> Double? {
            lengths[name].flatMap { $0 > 0 ? $0 / token.defaultSize : nil }
        }
        let scale = numbers["ha-font-size-scale"].flatMap { $0 > 0 ? $0 : nil } ?? 1
        var factors: [HAFontSizeToken: Double] = [:]
        for token in HAFontSizeToken.allCases {
            let factor = factor(token.rawValue, of: token) ?? scale
            if abs(factor - 1) > 0.001 {
                factors[token] = factor
            }
        }
        self.factors = factors
        self.roleFactors = HAFontRole.allCases.reduce(into: [:]) { factors, role in
            factors[role] = factor(role.sizeVariable, of: role.token)
        }

        var weights: [HAFontWeightToken: Double] = [:]
        for token in HAFontWeightToken.allCases {
            if let weight = numbers[token.rawValue], 1 ... 1000 ~= weight, weight != token.defaultWeight {
                weights[token] = weight
            }
        }
        self.weights = weights
        self.roleWeights = HAFontRole.allCases.reduce(into: [:]) { weights, role in
            weights[role] = role.weightVariable.flatMap { numbers[$0] }.flatMap { 1 ... 1000 ~= $0 ? $0 : nil }
        }

        let hasFamily = self.body != nil || code != nil || cardHeader != nil
        if !hasFamily, factors.isEmpty, weights.isEmpty, roleFactors.isEmpty, roleWeights.isEmpty {
            return nil
        }
    }

    func factor(_ token: HAFontSizeToken) -> CGFloat {
        CGFloat(factors[token] ?? 1)
    }

    func factor(_ role: HAFontRole) -> CGFloat {
        roleFactors[role].map { CGFloat($0) } ?? factor(role.token)
    }

    func weight(_ role: HAFontRole) -> Font.Weight? {
        roleWeights[role].map(Font.Weight.init(css:))
    }

    /// The theme's weight for a weight of the design system's, `nil` when it leaves it.
    func weight(_ weight: Font.Weight) -> Font.Weight? {
        weights[HAFontWeightToken(weight: weight)].map(Font.Weight.init(css:))
    }
}
