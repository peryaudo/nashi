// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

/// The values of a symbol configuration; the defaults are the unspecified ones.
struct SymbolValues: Hashable {
    enum ColorChoice: Hashable {
        case hierarchical(UIColor), palette([UIColor]), multicolor, monochrome
        var colors: [UIColor] {
            switch self {
            case .hierarchical(let color): return [color]
            case .palette(let colors): return colors
            case .multicolor, .monochrome: return []
            }
        }
    }
    var pointSize: CGFloat?
    var textStyle: UIFont.TextStyle?
    /// The name of a font other than the system's.
    var fontName: String?
    var weight = UIImage.SymbolWeight.unspecified
    var scale = UIImage.SymbolScale.unspecified
    var color: ColorChoice?
    var colorRenderingMode: UIImage.SymbolColorRenderingMode?
    var variableValueMode: UIImage.SymbolVariableValueMode?

    // Choices with the same first color hash alike, as do those without a color
    // (docs/spec/UIKit/SymbolLookup.md, U10); `==` tells them apart.
    func hash(into hasher: inout Hasher) {
        hasher.combine(pointSize)
        hasher.combine(textStyle)
        hasher.combine(fontName)
        hasher.combine(weight)
        hasher.combine(scale)
        hasher.combine(color?.colors.first)
        hasher.combine(colorRenderingMode)
        hasher.combine(variableValueMode)
    }

    /// These values with what `other` sets on top (memo D4, D8, D12). A point size, font and
    /// text style replace one another, as do the color choices.
    func applying(_ other: SymbolValues) -> SymbolValues {
        var result = self
        if other.pointSize != nil || other.textStyle != nil {
            (result.pointSize, result.textStyle, result.fontName) = (other.pointSize, other.textStyle, other.fontName)
        }
        if other.weight != .unspecified { result.weight = other.weight }
        if other.scale != .unspecified { result.scale = other.scale }
        result.color = other.color ?? color
        result.colorRenderingMode = other.colorRenderingMode ?? colorRenderingMode
        result.variableValueMode = other.variableValueMode ?? variableValueMode
        return result
    }
}

// docs/spec/UIKit/SymbolLookup.md
extension UIImage {
    open class Configuration: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
        fileprivate var storedTraits: UITraitCollection?
        fileprivate var storedLocale: Locale?
        /// Set by `SymbolConfiguration` alone, and only while it is being made.
        fileprivate var values = SymbolValues()

        fileprivate init(traits: UITraitCollection?, locale: Locale?) {
            storedTraits = traits
            storedLocale = locale
            super.init()
        }
        public convenience init(traitCollection: UITraitCollection?) { self.init(traits: traitCollection, locale: nil) }
        public convenience init(locale: Locale?) { self.init(traits: nil, locale: locale) }
        public required init?(coder: NSCoder) { nashiUnimplemented("UIImage.Configuration.init(coder:)") }

        open var traitCollection: UITraitCollection? { storedTraits }
        open var locale: Locale? { storedLocale }

        /// The receiver where nothing changes, else a configuration of its class.
        fileprivate func changed(traits: UITraitCollection?, locale: Locale?, values: SymbolValues) -> Self {
            if traits == storedTraits, locale == storedLocale, values == self.values { return self }
            return made(traits: traits, locale: locale, values: values)
        }
        private func made(traits: UITraitCollection?, locale: Locale?, values: SymbolValues) -> Self {
            let result: Configuration
            if type(of: self) == SymbolConfiguration.self {
                result = SymbolConfiguration(traits: traits, locale: locale)
            } else if type(of: self) == Configuration.self {
                result = Configuration(traits: traits, locale: locale)
            } else {
                nashiUnimplemented("UIImage.Configuration of a subclass")
            }
            result.values = values
            return unsafeDowncast(result, to: Self.self)
        }
        // D4: a trait of the argument wins unless it is unspecified.
        fileprivate static func merged(_ base: UITraitCollection?, _ over: UITraitCollection?) -> UITraitCollection? {
            guard let over else { return base }
            guard let base else { return over }
            return UITraitCollection(traitsFrom: [base, over])
        }

        open func withTraitCollection(_ traitCollection: UITraitCollection?) -> Self {
            changed(traits: Self.merged(storedTraits, traitCollection), locale: storedLocale, values: values)
        }
        open func withLocale(_ locale: Locale?) -> Self {
            changed(traits: storedTraits, locale: locale, values: values)
        }
        open func applying(_ otherConfiguration: Configuration?) -> Self {
            guard let other = otherConfiguration else { return self }
            // A plain configuration has no symbol values to take.
            let values = self is SymbolConfiguration ? values.applying(other.values) : values
            return changed(traits: Self.merged(storedTraits, other.storedTraits),
                           locale: other.storedLocale ?? storedLocale, values: values)
        }
        open func copy(with zone: NSZone? = nil) -> Any {
            made(traits: storedTraits, locale: storedLocale, values: values)
        }
        // https://developer.apple.com/documentation/foundation/nssecurecoding/supportssecurecoding
        open class var supportsSecureCoding: Bool { true }
        open func encode(with coder: NSCoder) { nashiUnimplemented("UIImage.Configuration.encode(with:)") }

        open override func isEqual(_ object: Any?) -> Bool {
            guard let other = object as? Configuration else { return false }
            return self === other || (type(of: self) == type(of: other) && storedTraits == other.storedTraits
                && storedLocale == other.storedLocale && values == other.values)
        }
        open override var hash: Int { values.hashValue }
    }

    open class SymbolConfiguration: Configuration, @unchecked Sendable {
        private static func make(_ set: (inout SymbolValues) -> Void) -> SymbolValues {
            var values = SymbolValues()
            set(&values)
            return values
        }
        private convenience init(_ values: SymbolValues) {
            self.init(traits: nil, locale: nil)
            self.values = values
        }
        /// Zero, negative and NaN point sizes are held as 17.
        private static func held(_ pointSize: CGFloat) -> CGFloat { pointSize > 0 ? pointSize : 17 }
        public convenience init(pointSize: CGFloat) { self.init(Self.make { $0.pointSize = Self.held(pointSize) }) }
        public convenience init(pointSize: CGFloat, weight: SymbolWeight) {
            self.init(Self.make { ($0.pointSize, $0.weight) = (Self.held(pointSize), weight) })
        }
        public convenience init(pointSize: CGFloat, weight: SymbolWeight, scale: SymbolScale) {
            self.init(Self.make { ($0.pointSize, $0.weight, $0.scale) = (Self.held(pointSize), weight, scale) })
        }
        public convenience init(scale: SymbolScale) { self.init(Self.make { $0.scale = scale }) }
        public convenience init(textStyle: UIFont.TextStyle) { self.init(Self.make { $0.textStyle = textStyle }) }
        public convenience init(textStyle: UIFont.TextStyle, scale: SymbolScale) {
            self.init(Self.make { ($0.textStyle, $0.scale) = (textStyle, scale) })
        }
        public convenience init(weight: SymbolWeight) { self.init(Self.make { $0.weight = weight }) }
        public convenience init(font: UIFont) { self.init(font: font, scale: .unspecified) }
        public convenience init(font: UIFont, scale: SymbolScale) {
            self.init(Self.make {
                $0.pointSize = font.pointSize
                $0.weight = font.nashiWeight.symbolWeight()
                $0.fontName = font.nashiIsSystem ? nil : font.fontName
                $0.scale = scale
            })
        }
        public convenience init(hierarchicalColor: UIColor) { self.init(Self.make { $0.color = .hierarchical(hierarchicalColor) }) }
        public convenience init(paletteColors: [UIColor]) { self.init(Self.make { $0.color = .palette(paletteColors) }) }
        public convenience init(colorRenderingMode mode: SymbolColorRenderingMode) {
            self.init(Self.make { $0.colorRenderingMode = mode == .automatic ? nil : mode })
        }
        public convenience init(variableValueMode: SymbolVariableValueMode) {
            self.init(Self.make { $0.variableValueMode = variableValueMode == .automatic ? nil : variableValueMode })
        }

        private static let shared = SymbolConfiguration(SymbolValues())
        open class var unspecified: SymbolConfiguration { shared }

        private static func preferring(_ choice: SymbolValues.ColorChoice, _ member: String) -> Self {
            guard self == SymbolConfiguration.self else { nashiUnimplemented(member) }
            return unsafeDowncast(SymbolConfiguration(make { $0.color = choice }), to: Self.self)
        }
        open class func preferringMulticolor() -> Self {
            preferring(.multicolor, "UIImage.SymbolConfiguration.preferringMulticolor() of a subclass")
        }
        open class func preferringMonochrome() -> Self {
            preferring(.monochrome, "UIImage.SymbolConfiguration.preferringMonochrome() of a subclass")
        }

        private func without(_ remove: (inout SymbolValues) -> Void) -> Self {
            var result = values
            remove(&result)
            return changed(traits: storedTraits, locale: storedLocale, values: result)
        }
        open func configurationWithoutPointSizeAndWeight() -> Self {
            // A text style keeps its own size and weight.
            without { ($0.pointSize, $0.fontName, $0.weight) = (nil, nil, .unspecified) }
        }
        open func configurationWithoutScale() -> Self { without { $0.scale = .unspecified } }
        open func configurationWithoutTextStyle() -> Self {
            // The size the style gave stays (docs/spec/UIKit/SymbolLookup.md, U12).
            without {
                guard let style = $0.textStyle else { return }
                $0.pointSize = style.nashiPointSize(traits: storedTraits)
                if $0.weight == .unspecified { $0.weight = style.baseWeight.symbolWeight() }
                $0.textStyle = nil
            }
        }
        open func configurationWithoutWeight() -> Self { without { $0.weight = .unspecified } }

        open func isEqual(to otherConfiguration: SymbolConfiguration?) -> Bool {
            isEqual(otherConfiguration ?? Self.unspecified)
        }

        // What image lookup and drawing read.
        var symbolValues: SymbolValues { values }
        /// A configuration holding `values` with the screen's traits under the given ones.
        static func nashiImageConfiguration(_ configuration: Configuration?) -> SymbolConfiguration {
            // Traits naming these give the plain lookup's configuration (memo, U5).
            let screen = UITraitCollection(traitsFrom: [
                UITraitCollection(userInterfaceStyle: .light), UITraitCollection(preferredContentSizeCategory: .large),
                UITraitCollection(displayScale: 3), UITraitCollection(horizontalSizeClass: .compact),
                UITraitCollection(layoutDirection: .leftToRight)])
            // The interface level takes no part (memo, U5).
            let traits = merged(screen, configuration?.storedTraits)?
                .modifyingTraits { $0.userInterfaceLevel = .unspecified }
            let result = SymbolConfiguration(traits: traits,
                                             locale: configuration?.storedLocale)
            result.values = configuration?.values ?? SymbolValues()
            return result
        }
    }

    @frozen public struct SymbolScale: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }
        public static let `default` = Self(-1)
        public static let unspecified = Self(0)
        public static let small = Self(1)
        public static let medium = Self(2)
        public static let large = Self(3)
    }

    @frozen public struct SymbolWeight: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }
        public static let unspecified = Self(0)
        public static let ultraLight = Self(1)
        public static let thin = Self(2)
        public static let light = Self(3)
        public static let regular = Self(4)
        public static let medium = Self(5)
        public static let semibold = Self(6)
        public static let bold = Self(7)
        public static let heavy = Self(8)
        public static let black = Self(9)

        static let fontWeights: [UIFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
        public func fontWeight() -> UIFont.Weight {
            if self == .unspecified { return .regular }
            guard (1...9).contains(rawValue) else { nashiUnimplemented("UIImage.SymbolWeight.fontWeight()") }
            return Self.fontWeights[rawValue - 1]
        }
    }

    @frozen public struct SymbolColorRenderingMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }
        public static let automatic = Self(0)
        public static let flat = Self(1)
        public static let gradient = Self(2)
    }

    @frozen public struct SymbolVariableValueMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }
        public static let automatic = Self(0)
        public static let color = Self(1)
        public static let draw = Self(2)
    }
}

extension UIFont.Weight {
    /// The heaviest symbol weight whose font weight is not above this one.
    public func symbolWeight() -> UIImage.SymbolWeight {
        let count = UIImage.SymbolWeight.fontWeights.prefix { $0 <= self }.count
        return UIImage.SymbolWeight(rawValue: count)!
    }
}
