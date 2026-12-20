// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontTextStyles.md.
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

@objc(UIFont)
open class UIFont: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    internal let size: CGFloat
    internal let weight: Weight
    internal let face: FontFace
    internal let isSystem: Bool
    internal let style: TextStyle?
    internal let boldFactory: Bool

    private init(size: CGFloat, weight: Weight, face: FontFace, isSystem: Bool,
                 style: TextStyle? = nil, boldFactory: Bool = false) {
        self.face = face
        self.isSystem = isSystem
        self.size = size
        self.weight = weight
        self.style = style
        self.boldFactory = boldFactory
        super.init()
    }

    public convenience init?(name fontName: String, size fontSize: CGFloat) {
        guard let face = FontRegistry.shared.lookup(fontName) else { return nil }
        self.init(size: fontSize < 0 ? 12 : fontSize,
                  weight: face.subfamily.lowercased() == "bold" ? .bold : .regular, face: face, isSystem: false)
    }
    public convenience init(descriptor: UIFontDescriptor, size pointSize: CGFloat) {
        let font = descriptor.font
        self.init(size: pointSize > 0 ? pointSize : font.pointSize,
                  weight: font.weight, face: font.face, isSystem: font.isSystem, style: font.style, boldFactory: font.boldFactory)
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIFont.init(coder:)") }

    open class func preferredFont(forTextStyle style: UIFont.TextStyle) -> UIFont {
        guard let metrics = style.metricsAtDefaultSize else { return system(size: 12, weight: .regular, style: style) }
        return system(size: metrics.size, weight: style == .headline || style == .extraLargeTitle2 ? .semibold : .regular, style: style)
    }
    open class func preferredFont(
        forTextStyle style: UIFont.TextStyle, compatibleWith traitCollection: UITraitCollection?
    ) -> UIFont {
        guard traitCollection == nil else { nashiUnimplemented("UIFont.preferredFont(forTextStyle:compatibleWith:)") }
        return preferredFont(forTextStyle: style)
    }
    open class func systemFont(ofSize fontSize: CGFloat) -> UIFont {
        system(size: fontSize >= 0 ? fontSize : 12, weight: .regular)
    }
    open class func systemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        system(size: fontSize <= 0 ? 12 : fontSize, weight: weight)
    }
    open class func systemFont(
        ofSize fontSize: CGFloat, weight: UIFont.Weight, width: UIFont.Width
    ) -> UIFont { nashiUnimplemented("UIFont.systemFont(ofSize:weight:width:)") }
    open class func boldSystemFont(ofSize fontSize: CGFloat) -> UIFont { system(size: fontSize >= 0 ? fontSize : 12, weight: .semibold, boldFactory: true) }

    internal static func system(size: CGFloat, weight: Weight, style: TextStyle? = nil, boldFactory: Bool = false) -> UIFont {
        let effectiveWeight = weight.clampedToSystemRange
        let face = effectiveWeight >= .semibold ? systemBoldFace : systemRegularFace
        return UIFont(size: size, weight: effectiveWeight, face: face, isSystem: true, style: style, boldFactory: boldFactory)
    }
    private static let systemRegularFace = installedFace(variant: "Regular")
    private static let systemBoldFace = installedFace(variant: "Bold")

    private static func installedFace(variant: String) -> FontFace {
        for directory in ["/usr/share/fonts/truetype/liberation", "/usr/share/fonts/truetype/liberation2"] {
            if let face = FontFace(path: directory + "/LiberationSans-" + variant + ".ttf") {
                return face
            }
        }
        nashiUnimplemented("UIFont.systemFont(ofSize:weight:)")
    }

    internal func withBoldTrait(_ bold: Bool) -> UIFont? {
        if bold == (weight >= .semibold) { return self }
        if isSystem {
            // The title1 descriptor width agrees with bold in S9; body agrees with semibold.
            let newWeight: Weight = bold ? (style == .title1 ? .bold : .semibold) : .regular
            return Self.system(size: size, weight: newWeight, style: style)
        }
        guard let variant = FontRegistry.shared.variant(of: face, bold: bold) else { return nil }
        return UIFont(size: size, weight: bold ? .bold : .regular, face: variant, isSystem: false)
    }

    open class func italicSystemFont(ofSize fontSize: CGFloat) -> UIFont { nashiUnimplemented("UIFont.italicSystemFont(ofSize:)") }
    open class func monospacedSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        nashiUnimplemented("UIFont.monospacedSystemFont(ofSize:weight:)")
    }
    open class func monospacedDigitSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        nashiUnimplemented("UIFont.monospacedDigitSystemFont(ofSize:weight:)")
    }
    open func withSize(_ fontSize: CGFloat) -> UIFont {
        return UIFont(size: fontSize > 0 ? fontSize : pointSize, weight: weight,
                      face: face, isSystem: isSystem, style: style, boldFactory: boldFactory)
    }

    open class var familyNames: [String] { nashiUnimplemented("UIFont.familyNames") }
    open class func fontNames(forFamilyName familyName: String) -> [String] { nashiUnimplemented("UIFont.fontNames(forFamilyName:)") }
    open var familyName: String {
        guard !isSystem else { nashiUnimplemented("UIFont.familyName") }
        return face.family
    }
    open var fontName: String {
        guard !isSystem else { nashiUnimplemented("UIFont.fontName") }
        return face.postScript
    }

    open var pointSize: CGFloat { size }

    private var scale: CGFloat { size / CGFloat(face.units) }
    private var isUnknownStyle: Bool { style != nil && style?.metricsAtDefaultSize == nil }

    open var ascender: CGFloat {
        if !isSystem { return face.ascender * scale }
        if isUnknownStyle { return pointSize * 11.040234 / 12 }
        return pointSize * 1950 / 2048
    }
    open var descender: CGFloat {
        if !isSystem { return face.descender * scale }
        if isUnknownStyle { return -pointSize * 2.759766 / 12 }
        return -pointSize * 494 / 2048
    }
    open var leading: CGFloat {
        if !isSystem { return face.leading * scale }
        guard let metrics = style?.metricsAtDefaultSize else { return 0 * pointSize }
        return metrics.leading * pointSize / metrics.size
    }
    open var capHeight: CGFloat {
        if !isSystem { return face.capHeight * scale }
        if isUnknownStyle { return pointSize * 8.607422 / 12 }
        return pointSize * 1443 / 2048
    }
    open var xHeight: CGFloat {
        guard pointSize.isFinite else { return .nan }
        if !isSystem { return face.xHeight * scale }
        if isUnknownStyle { return pointSize * 6.275391 / 12 }
        if let metrics = style?.metricsAtDefaultSize {
            let originalWeight: Weight = style == .headline || style == .extraLargeTitle2 ? .semibold : .regular
            if weight == originalWeight { return pointSize * metrics.xUnits / 2048 }
        }
        return pointSize * weight.xUnitsAtDefaultSize / 2048
    }
    open var lineHeight: CGFloat {
        if !isSystem && pointSize.isFinite { return ascender - descender + leading }
        return ascender - descender
    }

    open class var labelFontSize: CGFloat { 17 }
    open class var buttonFontSize: CGFloat { 18 }
    open class var smallSystemFontSize: CGFloat { 12 }
    open class var systemFontSize: CGFloat { 14 }
    open var fontDescriptor: UIFontDescriptor { UIFontDescriptor(font: self) }

    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIFont.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIFont.encode(with:)") }
    open func copy(with zone: NSZone? = nil) -> Any { self }
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIFont else { return false }
        return size == other.size && face.postScript == other.face.postScript && isSystem == other.isSystem && weight == other.weight && style == other.style && boldFactory == other.boldFactory
    }
    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(size)
        hasher.combine(face.postScript)
        hasher.combine(isSystem)
        hasher.combine(weight)
        hasher.combine(style)
        hasher.combine(boldFactory)
        return hasher.finalize()
    }
}

extension UIFont {
    public struct TextStyle: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String

        public static var extraLargeTitle: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleExtraLargeTitle") }
        public static var extraLargeTitle2: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleExtraLargeTitle2") }
        public static var largeTitle: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleTitle0") }
        public static var title1: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleTitle1") }
        public static var title2: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleTitle2") }
        public static var title3: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleTitle3") }
        public static var headline: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleHeadline") }
        public static var subheadline: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleSubhead") }
        public static var body: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleBody") }
        public static var callout: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleCallout") }
        public static var footnote: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleFootnote") }
        public static var caption1: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleCaption1") }
        public static var caption2: UIFont.TextStyle { TextStyle(rawValue: "UICTFontTextStyleCaption2") }
        // Complete default-style domain, from preferred_* public records.
        internal var metricsAtDefaultSize: (size: CGFloat, leading: CGFloat, xUnits: CGFloat)? {
            switch self {
            case .largeTitle: return (34, 0.425781, 1040)
            case .title1: return (28, 0.585937, 1040)
            case .title2: return (22, 1.746094, 1058)
            case .title3: return (20, 1.132813, 1069)
            case .headline: return (17, 1.712891, 1093)
            case .subheadline: return (15, 2.099609, 1078)
            case .body: return (17, 1.712891, 1078)
            case .callout: return (16, 1.90625, 1078)
            case .footnote: return (13, 2.486328, 1078)
            case .caption1: return (12, 1.679687, 1078)
            case .caption2: return (11, -0.126953, 1078)
            case .extraLargeTitle: return (36, -0.960937, 1072)
            case .extraLargeTitle2: return (28, 0.585937, 1072)
            default: return nil
            }
        }

    }

    @frozen public struct Weight: RawRepresentable, Hashable, Comparable, Sendable, BitwiseCopyable {
        public init(_ rawValue: CGFloat) { self.rawValue = rawValue }
        public init(rawValue: CGFloat) { self.rawValue = rawValue }
        public let rawValue: CGFloat
        public static func < (lhs: UIFont.Weight, rhs: UIFont.Weight) -> Bool { lhs.rawValue < rhs.rawValue }

        public static var ultraLight: UIFont.Weight { Weight(CGFloat(Float(-0.8))) }
        public static var thin: UIFont.Weight { Weight(CGFloat(Float(-0.6))) }
        public static var light: UIFont.Weight { Weight(CGFloat(Float(-0.4))) }
        public static var regular: UIFont.Weight { Weight(CGFloat(Float(0))) }
        public static var medium: UIFont.Weight { Weight(CGFloat(Float(0.23))) }
        public static var semibold: UIFont.Weight { Weight(CGFloat(Float(0.3))) }
        public static var bold: UIFont.Weight { Weight(CGFloat(Float(0.4))) }
        public static var heavy: UIFont.Weight { Weight(CGFloat(Float(0.56))) }
        public static var black: UIFont.Weight { Weight(CGFloat(Float(0.62))) }
        // The system factory saturates weights outside its supported range.
        internal var clampedToSystemRange: Weight {
            if rawValue.isNaN || self < .ultraLight { return .ultraLight }
            if self > .black { return .black }
            return self
        }

        internal var xUnitsAtDefaultSize: CGFloat {
            let metrics: [(Weight, CGFloat)] = [
                (.ultraLight, 1076), (.thin, 1077), (.light, 1077),
                (.regular, 1078), (.medium, 1086), (.semibold, 1093),
                (.bold, 1101), (.heavy, 1113), (.black, 1124),
            ]
            return metrics.min { abs($0.0.rawValue - rawValue) < abs($1.0.rawValue - rawValue) }!.1
        }

    }

    @frozen public struct Width: RawRepresentable, Hashable, Comparable, Sendable, BitwiseCopyable {
        public init(_ rawValue: CGFloat) { self.rawValue = rawValue }
        public init(rawValue: CGFloat) { self.rawValue = rawValue }
        public let rawValue: CGFloat
        public static func < (lhs: UIFont.Width, rhs: UIFont.Width) -> Bool { lhs.rawValue < rhs.rawValue }

        public static var compressed: UIFont.Width { Width(CGFloat(Float(-0.3))) }
        public static var condensed: UIFont.Width { Width(CGFloat(Float(-0.2))) }
        public static var standard: UIFont.Width { Width(CGFloat(Float(0))) }
        public static var expanded: UIFont.Width { Width(CGFloat(Float(0.2))) }
    }
}

extension NSAttributedString.Key {
    public static var font: NSAttributedString.Key { NSAttributedString.Key("NSFont") }
}

extension NSString {
    public func size(withAttributes attrs: [NSAttributedString.Key: Any]? = nil) -> CGSize {
        guard let attrs, attrs.count == 1, let font = attrs[.font] as? UIFont else {
            nashiUnimplemented("NSString.size(withAttributes:)")
        }
        let lines = (self as String).split(omittingEmptySubsequences: false, whereSeparator: { $0.isNewline })
        let width = lines.map { line -> CGFloat in
            let text = String(line)
            guard font.face.supports(text) else { nashiUnimplemented("NSString.size(withAttributes:)") }
            return font.face.measure(text, member: "NSString.size(withAttributes:)").0
                * font.pointSize / CGFloat(font.face.units)
        }.max() ?? 0
        return CGSize(width: width, height: CGFloat(max(1, lines.count)) * font.lineHeight)
    }
}
