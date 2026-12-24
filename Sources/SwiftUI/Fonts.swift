// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/CustomFonts.md: Font, its resolution, and the text styling modifiers.

import Foundation
import UIKit
internal import NashiFontBackend
internal import NashiRuntime

private var fontRegistry: FontRegistry { .shared(appFonts: nashiAppFontPaths) }

@_silgen_name("_NashiAppFontPaths")
private func nashiAppFontPaths() -> [String]

@_silgen_name("_NashiPreferredFont")
private func nashiPreferredFont(forTextStyle style: UIFont.TextStyle, category: Int) -> UIFont

@_silgen_name("_NashiFontFace")
private func nashiFontFace(_ font: UIFont) -> AnyObject

@_silgen_name("_NashiStyleFont")
private func nashiStyleFont(_ base: UIFont, weight: UIFont.Weight, italic: Bool, monospacedDigits: Bool) -> UIFont

@frozen public struct Font: Equatable, Hashable, Sendable {
    @frozen public struct Weight: BitwiseCopyable, Equatable, Hashable, Sendable {
        @usableFromInline internal let value: Int
        public static var ultraLight: Weight { Weight(value: -3) }
        public static var thin: Weight { Weight(value: -2) }
        public static var light: Weight { Weight(value: -1) }
        public static var regular: Weight { Weight(value: 0) }
        public static var medium: Weight { Weight(value: 1) }
        public static var semibold: Weight { Weight(value: 2) }
        public static var bold: Weight { Weight(value: 3) }
        public static var heavy: Weight { Weight(value: 4) }
        public static var black: Weight { Weight(value: 5) }

        fileprivate var uiWeight: UIFont.Weight {
            let weights: [UIFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
            return weights[value - Weight.ultraLight.value]
        }
    }
    public enum Design: Equatable, Hashable, Sendable {
        case `default`
        case serif
        case rounded
        case monospaced
    }
    public enum TextStyle: CaseIterable, Hashable, Sendable {
        case largeTitle
        case title
        case title2
        case title3
        case headline
        case subheadline
        case body
        case callout
        case footnote
        case caption
        case caption2

        fileprivate var uiStyle: UIFont.TextStyle {
            switch self {
            case .largeTitle: .largeTitle
            case .title: .title1
            case .title2: .title2
            case .title3: .title3
            case .headline: .headline
            case .subheadline: .subheadline
            case .body: .body
            case .callout: .callout
            case .footnote: .footnote
            case .caption: .caption1
            case .caption2: .caption2
            }
        }
    }

    // A font's value is what was asked for, in order: the oracle tells italic() twice from once
    // (SwiftUI/CustomFonts/system_font_value_equality).
    @usableFromInline internal enum Source: Equatable, Hashable, Sendable {
        case style(TextStyle)
        /// A nil style does not scale.
        case named(String, CGFloat, TextStyle?)
        case system(CGFloat, Weight?, Design?)
    }
    @usableFromInline internal enum Modifier: Equatable, Hashable, Sendable {
        case bold, italic, monospacedDigit
        case weight(Weight)
    }
    @usableFromInline internal var source: Source
    @usableFromInline internal var modifiers: [Modifier] = []

    private init(_ source: Source) { self.source = source }

    public static var largeTitle: Font { Font(.style(.largeTitle)) }
    public static var title: Font { Font(.style(.title)) }
    public static var title2: Font { Font(.style(.title2)) }
    public static var title3: Font { Font(.style(.title3)) }
    public static var headline: Font { Font(.style(.headline)) }
    public static var body: Font { Font(.style(.body)) }
    public static var subheadline: Font { Font(.style(.subheadline)) }
    public static var callout: Font { Font(.style(.callout)) }
    public static var footnote: Font { Font(.style(.footnote)) }
    public static var caption: Font { Font(.style(.caption)) }
    public static var caption2: Font { Font(.style(.caption2)) }

    public static func custom(_ name: String, size: CGFloat) -> Font {
        guard size.isFinite, size > 0 else { nashiUnimplemented("Font.custom(_:size:)") }
        return Font(.named(name, size, .body))
    }
    public static func custom(_ name: String, size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font {
        guard size.isFinite, size > 0 else { nashiUnimplemented("Font.custom(_:size:relativeTo:)") }
        return Font(.named(name, size, textStyle))
    }
    public static func custom(_ name: String, fixedSize: CGFloat) -> Font { Font(.named(name, fixedSize, nil)) }
    public static func system(size: CGFloat, weight: Font.Weight? = nil, design: Font.Design? = nil) -> Font {
        guard size.isFinite, size > 0 else { nashiUnimplemented("Font.system(size:weight:design:)") }
        return Font(.system(size, weight, design))
    }
    public static func system(_ style: Font.TextStyle, design: Font.Design? = nil, weight: Font.Weight? = nil) -> Font {
        nashiUnimplemented("Font.system(_:design:weight:)")
    }

    private func adding(_ modifier: Modifier) -> Font {
        var result = self
        result.modifiers.append(modifier)
        return result
    }
    public func bold() -> Font { adding(.bold) }
    public func weight(_ weight: Weight) -> Font { adding(.weight(weight)) }
    public func italic() -> Font { adding(.italic) }
    public func monospacedDigit() -> Font { adding(.monospacedDigit) }

    private struct Request {
        /// The last of `bold()` and `weight(_:)` decides.
        var weight: Weight?
        var emphasis = false
        var italic = false
        var digits = false
        var isPlain: Bool { weight == nil && !emphasis && !italic && !digits }
    }

    private var request: Request {
        var request = Request()
        for modifier in modifiers {
            switch modifier {
            case .bold: (request.emphasis, request.weight) = (true, nil)
            case let .weight(weight): (request.emphasis, request.weight) = (false, weight)
            case .italic: request.italic = true
            case .monospacedDigit: request.digits = true
            }
        }
        return request
    }

    internal func resolved(_ sizeCategory: ContentSizeCategory = .large) -> (font: UIFont, face: FontFace) {
        let font = resolvedUIFont(sizeCategory)
        return (font, nashiFontFace(font) as! FontFace)
    }

    private func resolvedUIFont(_ sizeCategory: ContentSizeCategory) -> UIFont {
        let request = request
        let category = ContentSizeCategory.allCases.firstIndex(of: sizeCategory)!
        switch source {
        case let .system(size, weight, design):
            return Font.systemFont(size: size, weight: request.weight ?? (request.emphasis ? .bold : weight ?? .regular),
                                   design: design, request: request)
        case let .named(name, size, style):
            var size = size
            if let style {
                let categories: [UIContentSizeCategory] = [
                    .extraSmall, .small, .medium, .large, .extraLarge, .extraExtraLarge, .extraExtraExtraLarge,
                    .accessibilityMedium, .accessibilityLarge, .accessibilityExtraLarge,
                    .accessibilityExtraExtraLarge, .accessibilityExtraExtraExtraLarge]
                let traits = UITraitCollection(preferredContentSizeCategory: categories[category])
                size = UIFontMetrics(forTextStyle: style.uiStyle).scaledValue(for: size, compatibleWith: traits).rounded()
            }
            // The system font's family name takes the system font, with any weight.
            guard name != ".AppleSystemUIFont", let named = UIFont(name: name, size: size)
                    ?? (request.isPlain ? UIFont(name: ".NashiUnknownFontName", size: size) : nil) else {
                let weight = request.weight ?? (request.emphasis ? .semibold : .regular)
                return Font.systemFont(size: size, weight: weight, design: nil, request: request)
            }
            return Font.variant(of: named, request: request)
        case let .style(style):
            return Font.styleFont(style, category: category, request: request)
        }
    }

    /// The point size and weight a symbol image takes from this font (SwiftUI/SymbolImages, U2).
    internal func symbolAttributes(_ sizeCategory: ContentSizeCategory) -> (CGFloat, UIImage.SymbolWeight) {
        let request = request
        let size: CGFloat, own: Weight
        switch source {
        case let .system(points, weight, _):
            (size, own) = (points, weight ?? .regular)
        case .named:
            (size, own) = (resolvedUIFont(sizeCategory).pointSize, .regular)
        case let .style(style):
            let category = ContentSizeCategory.allCases.firstIndex(of: sizeCategory)!
            size = nashiPreferredFont(forTextStyle: style.uiStyle, category: category).pointSize
            own = style == .headline ? .semibold : .regular
        }
        let weights: [UIImage.SymbolWeight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
        let weight = request.weight ?? (request.emphasis ? .bold : own)
        return (size, weights[weight.value - Weight.ultraLight.value])
    }

    // The system font setting has no rounded or serif face (memo R3).
    private static func systemFont(size: CGFloat, weight: Weight, design: Design?, request: Request) -> UIFont {
        let font: UIFont
        if design == .monospaced {
            font = .monospacedSystemFont(ofSize: size, weight: weight.uiWeight)
        } else if request.digits {
            font = .monospacedDigitSystemFont(ofSize: size, weight: weight.uiWeight)
        } else {
            font = .systemFont(ofSize: size, weight: weight.uiWeight)
        }
        return request.italic ? italic(font) : font
    }

    private static func italic(_ font: UIFont) -> UIFont {
        let traits = font.fontDescriptor.symbolicTraits.intersection(.traitBold).union(.traitItalic)
        guard let descriptor = font.fontDescriptor.withSymbolicTraits(traits) else { return font }
        return UIFont(descriptor: descriptor, size: font.pointSize)
    }

    private static func styleFont(_ style: TextStyle, category: Int, request: Request) -> UIFont {
        var font = nashiPreferredFont(forTextStyle: style.uiStyle, category: category)
        if let weight = request.weight {
            return nashiStyleFont(font, weight: weight.uiWeight, italic: request.italic, monospacedDigits: request.digits)
        }
        if request.emphasis, let descriptor = font.fontDescriptor.withSymbolicTraits(.traitBold) {
            font = UIFont(descriptor: descriptor, size: font.pointSize)
        }
        if request.digits {
            var weight = Weight.regular
            if font.fontDescriptor.symbolicTraits.contains(.traitBold) {
                let heavier = request.emphasis && [.largeTitle, .title, .title2].contains(style)
                weight = heavier ? .bold : .semibold
            }
            return nashiStyleFont(font, weight: weight.uiWeight, italic: request.italic, monospacedDigits: true)
        }
        return request.italic ? italic(font) : font
    }

    // A custom font takes the registered faces of its family and nothing synthesized (memo R4).
    // Which of several bold faces iOS takes is not observed; the first by PostScript name serves.
    private static func variant(of font: UIFont, request: Request) -> UIFont {
        let wantsBold = request.weight.map { $0.value >= Weight.medium.value } ?? (request.emphasis ? true : nil)
        guard wantsBold != nil || request.italic, let face = fontRegistry.lookup(font.fontName) else { return font }
        let subfamily = face.subfamily.lowercased()
        let isBold = subfamily.contains("bold"), isItalic = subfamily.contains("italic")
        let bold = wantsBold ?? isBold, italic = request.italic || isItalic
        for italic in [italic, isItalic] {
            if bold == isBold && italic == isItalic { return font }
            if let found = fontRegistry.variants(of: face, bold: bold, italic: italic).first {
                return UIFont(name: found.postScript, size: font.pointSize) ?? font
            }
        }
        return font
    }
}

/// What a text or the views around it ask of its font; nil leaves it to the one further out.
@usableFromInline internal struct TextStyling: Equatable, Sendable {
    @usableFromInline init(bold: Bool? = nil, italic: Bool? = nil, monospacedDigit: Bool = false,
                          weight: Font.Weight? = nil) {
        (self.bold, self.italic, self.monospacedDigit, self.weight) = (bold, italic, monospacedDigit, weight)
    }
    /// Set by the views around a text; a text's own weight is its `weight`.
    var weight: Font.Weight?
    var bold: Bool?
    var italic: Bool?
    var monospacedDigit: Bool

    func over(_ outer: TextStyling) -> TextStyling {
        // Of `bold` and a weight, whichever is set nearer decides.
        TextStyling(bold: bold ?? (weight == nil ? outer.bold : nil), italic: italic ?? outer.italic,
                    monospacedDigit: monospacedDigit || outer.monospacedDigit,
                    weight: weight ?? (bold == nil ? outer.weight : nil))
    }

    /// The font with this styling; a weight of the text's own comes after `bold`.
    func applied(to font: Font, weight: Font.Weight?) -> Font {
        var font = font
        if bold == true { font = font.bold() }
        if let weight = weight ?? self.weight { font = font.weight(weight) }
        if italic == true { font = font.italic() }
        if monospacedDigit { font = font.monospacedDigit() }
        return font
    }
}

private enum TextStylingKey: EnvironmentKey {
    static let defaultValue = TextStyling()
}

extension EnvironmentValues {
    internal var textStyling: TextStyling {
        get { self[TextStylingKey.self] }
        set { self[TextStylingKey.self] = newValue }
    }
}

extension Text {
    // The first of two settings on one text wins (SwiftUI/CustomFonts/custom_inner_and_outer_bold).
    private nonisolated func styled(_ change: (inout TextStyling) -> Void) -> Text {
        var added = TextStyling()
        change(&added)
        var result = self
        result.styling = styling.over(added)
        return result
    }
    public nonisolated func bold() -> Text { weight == nil ? styled { $0.bold = true } : self }
    public nonisolated func bold(_ isActive: Bool) -> Text { weight == nil ? styled { $0.bold = isActive } : self }
    public nonisolated func italic() -> Text { styled { $0.italic = true } }
    public nonisolated func italic(_ isActive: Bool) -> Text { styled { $0.italic = isActive } }
    public nonisolated func monospacedDigit() -> Text { styled { $0.monospacedDigit = true } }
}

public extension View {
    nonisolated func bold(_ isActive: Bool = true) -> some View {
        transformEnvironment(\.textStyling) {
            $0.bold = isActive
            if isActive { $0.weight = nil }
        }
    }
    nonisolated func fontWeight(_ weight: Font.Weight?) -> some View {
        transformEnvironment(\.textStyling) {
            $0.weight = weight
            if weight != nil { $0.bold = nil }
        }
    }
    nonisolated func italic(_ isActive: Bool = true) -> some View { environment(\.textStyling.italic, isActive) }
    nonisolated func monospacedDigit() -> some View { environment(\.textStyling.monospacedDigit, true) }
}

extension VerticalAlignment {
    public static var firstTextBaseline: VerticalAlignment { VerticalAlignment(fraction: 1, baselineValue: TextBaseline.first.rawValue) }
    public static var lastTextBaseline: VerticalAlignment { VerticalAlignment(fraction: 1, baselineValue: TextBaseline.last.rawValue) }
}

extension Alignment {
    public static var leadingFirstTextBaseline: Alignment { Alignment(horizontal: .leading, vertical: .firstTextBaseline) }
    public static var centerFirstTextBaseline: Alignment { Alignment(horizontal: .center, vertical: .firstTextBaseline) }
    public static var trailingFirstTextBaseline: Alignment { Alignment(horizontal: .trailing, vertical: .firstTextBaseline) }
    public static var leadingLastTextBaseline: Alignment { Alignment(horizontal: .leading, vertical: .lastTextBaseline) }
    public static var centerLastTextBaseline: Alignment { Alignment(horizontal: .center, vertical: .lastTextBaseline) }
    public static var trailingLastTextBaseline: Alignment { Alignment(horizontal: .trailing, vertical: .lastTextBaseline) }
}
