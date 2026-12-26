// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontTextStyles.md.
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

// The app's own fonts (docs/spec/UIKit/AppFonts.md), whose paths Foundation reads.
@_silgen_name("_NashiAppFontPaths")
private func nashiAppFontPaths() -> [String]
internal var fontRegistry: FontRegistry { .shared(appFonts: nashiAppFontPaths) }

@objc(UIFont)
open class UIFont: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    internal let size: CGFloat
    internal let weight: Weight
    internal let face: FontFace
    internal let isSystem: Bool
    internal enum Design: Hashable { case proportional, monospacedDigits, monospaced }
    /// Which of the system font's families a system font is.
    internal let design: Design
    internal let style: TextStyle?
    /// The content size category the style was resolved for.
    internal let category: Int
    internal let boldFactory: Bool
    private let isNavigationFont: Bool
    /// Set on the fonts a `UIFontMetrics` returns, which it refuses to scale again.
    private let scaling: Scaling?

    private struct Scaling: Equatable {
        let textStyle: TextStyle
        let basePointSize: CGFloat
        let maximumPointSize: CGFloat?
    }

    private struct WeakFont { weak var font: UIFont? }
    /// The living results of `scaled`, by hash, so that equal requests give one object.
    nonisolated(unsafe) private static var scaledFonts: [Int: [WeakFont]] = [:]
    private static let scaledFontsLock = NSLock()

    /// What a descriptor adds to a face.
    internal let adjustment: Adjustment

    /// An attribute value as given, compared by its canonical form.
    internal struct Kept: Hashable {
        let value: Any
        let canonical: AnyHashable

        static func == (lhs: Kept, rhs: Kept) -> Bool { lhs.canonical == rhs.canonical }
        func hash(into hasher: inout Hasher) { hasher.combine(canonical) }
    }

    internal struct Adjustment: Hashable {
        /// Scales advances by `a` and vertical metrics by `d`.
        var matrix: CGAffineTransform?
        var fixedAdvance: CGFloat?
        /// Kept for the descriptor; nothing here shapes with them.
        var featureSettings: Kept?
        /// The descriptors whose faces serve what the face lacks.
        var cascadeList: Kept?
        /// The points tight or loose leading adds to the style's leading.
        var leading: CGFloat = 0

        static func == (lhs: Adjustment, rhs: Adjustment) -> Bool {
            lhs.matrix == rhs.matrix && lhs.fixedAdvance == rhs.fixedAdvance
                && lhs.featureSettings == rhs.featureSettings && lhs.cascadeList == rhs.cascadeList
                && lhs.leading == rhs.leading
        }
        func hash(into hasher: inout Hasher) {
            hasher.combine(matrix.map { [$0.a, $0.b, $0.c, $0.d, $0.tx, $0.ty] })
            hasher.combine(fixedAdvance)
            hasher.combine(featureSettings)
            hasher.combine(cascadeList)
            hasher.combine(leading)
        }
    }

    private init(size: CGFloat, weight: Weight, face: FontFace, isSystem: Bool, design: Design = .proportional,
                 style: TextStyle? = nil, category: Int = TextStyle.largeCategory,
                 boldFactory: Bool = false, isNavigationFont: Bool = false, scaling: Scaling? = nil,
                 adjustment: Adjustment = Adjustment()) {
        self.adjustment = adjustment
        self.face = face
        self.isSystem = isSystem
        self.design = design
        self.size = size
        self.weight = weight
        self.style = style
        self.category = category
        self.boldFactory = boldFactory
        self.isNavigationFont = isNavigationFont
        self.scaling = scaling
        _ = servesCoreText
        super.init()
    }

    internal var isScaled: Bool { scaling != nil }
    internal var nashiWeight: Weight { weight }
    internal var nashiIsSystem: Bool { isSystem }

    /// This font at `pointSize` as the result of the metrics of `textStyle` with the cap `maximumPointSize`.
    internal func scaled(to pointSize: CGFloat, by textStyle: TextStyle, maximumPointSize: CGFloat?) -> UIFont {
        let made = UIFont(size: pointSize, weight: weight, face: face, isSystem: isSystem, design: design, style: style,
                          category: category, boldFactory: boldFactory, isNavigationFont: isNavigationFont,
                          scaling: Scaling(textStyle: textStyle, basePointSize: size,
                                           maximumPointSize: maximumPointSize),
                          adjustment: adjustment)
        return Self.scaledFontsLock.withLock {
            let hash = made.hash
            var alive = Self.scaledFonts[hash, default: []].filter { $0.font != nil }
            if let earlier = alive.lazy.compactMap(\.font).first(where: { $0.isEqual(made) }) { return earlier }
            alive.append(WeakFont(font: made))
            Self.scaledFonts[hash] = alive
            return made
        }
    }

    public convenience init?(name fontName: String, size fontSize: CGFloat) {
        if let system = Self.nashiSystemFont(named: fontName, size: fontSize) { self.init(descriptor: system.fontDescriptor, size: system.pointSize); return }
        guard let face = fontRegistry.lookup(fontName) else { return nil }
        self.init(size: fontSize < 0 ? 12 : fontSize, weight: Self.weight(of: face), face: face, isSystem: false)
    }
    public convenience init(descriptor: UIFontDescriptor, size pointSize: CGFloat) {
        let font = descriptor.makeFont(size: pointSize)
        self.init(size: font.size,
                  weight: font.weight, face: font.face, isSystem: font.isSystem, design: font.design, style: font.style, category: font.category, boldFactory: font.boldFactory, isNavigationFont: font.isNavigationFont, adjustment: font.adjustment)
    }
    private static func weight(of face: FontFace) -> Weight {
        face.subfamily.lowercased().contains("bold") ? .bold : .regular
    }
    internal static func custom(face: FontFace, size: CGFloat, adjustment: Adjustment) -> UIFont {
        UIFont(size: size, weight: weight(of: face), face: face, isSystem: false, adjustment: adjustment)
    }
    internal func adjusted(size newSize: CGFloat, leading: CGFloat) -> UIFont {
        var adjustment = adjustment
        adjustment.leading = leading
        return UIFont(size: newSize, weight: weight, face: face, isSystem: isSystem, design: design, style: style,
                      category: category,
                      boldFactory: boldFactory, isNavigationFont: isNavigationFont, adjustment: adjustment)
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIFont.init(coder:)") }

    open class func preferredFont(forTextStyle style: UIFont.TextStyle) -> UIFont {
        guard let metrics = style.metricsAtDefaultSize else { return system(size: 12, weight: .regular, style: style) }
        return system(size: metrics.size, weight: style.baseWeight, style: style)
    }
    open class func preferredFont(
        forTextStyle style: UIFont.TextStyle, compatibleWith traitCollection: UITraitCollection?
    ) -> UIFont {
        // Traits without a sized category, or none at all, mean the device's setting, not `current`'s.
        guard let traitCollection, style.metricsAtDefaultSize != nil else { return preferredFont(forTextStyle: style) }
        let category = UIContentSizeCategory.sized.firstIndex(of: traitCollection.preferredContentSizeCategory)
            ?? TextStyle.largeCategory
        guard let metrics = style.metrics(category: category) else {
            nashiUnimplemented("UIFont.preferredFont(forTextStyle:compatibleWith:)")
        }
        // Bold text takes the bolder face; the font still reports its style's weight.
        return system(size: metrics.size, weight: style.baseWeight, style: style, category: category,
                      boldLegibility: traitCollection.legibilityWeight == .bold)
    }
    open class func systemFont(ofSize fontSize: CGFloat) -> UIFont {
        system(size: fontSize >= 0 ? fontSize : 12, weight: .regular)
    }
    open class func systemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        system(size: fontSize <= 0 ? 12 : fontSize, weight: weight)
    }
    open class func systemFont(
        ofSize fontSize: CGFloat, weight: UIFont.Weight, width: UIFont.Width
    ) -> UIFont {
        // The product has no face of another width.
        guard width == .standard else { nashiUnimplemented("UIFont.systemFont(ofSize:weight:width:)") }
        return systemFont(ofSize: fontSize, weight: weight)
    }
    open class func boldSystemFont(ofSize fontSize: CGFloat) -> UIFont { system(size: fontSize >= 0 ? fontSize : 12, weight: .semibold, boldFactory: true) }

    internal static func system(size: CGFloat, weight: Weight, style: TextStyle? = nil,
                                category: Int = TextStyle.largeCategory, boldFactory: Bool = false, italic: Bool = false, isNavigationFont: Bool = false,
                                design: Design = .proportional, boldLegibility: Bool = false) -> UIFont {
        let effectiveWeight = weight.clampedToSystemRange
        let bold = boldLegibility || effectiveWeight >= .semibold
        let face: FontFace
        switch design {
        case .proportional where italic: face = bold ? SystemFontFaces.boldItalic : SystemFontFaces.italic
        case .proportional: face = bold ? SystemFontFaces.bold : SystemFontFaces.regular
        case .monospacedDigits where italic:
            face = bold ? SystemFontFaces.tabularBoldItalic : SystemFontFaces.tabularItalic
        case .monospacedDigits: face = bold ? SystemFontFaces.tabularBold : SystemFontFaces.tabularRegular
        case .monospaced where italic:
            face = bold ? SystemFontFaces.monospacedBoldItalic : SystemFontFaces.monospacedItalic
        case .monospaced:
            face = bold ? SystemFontFaces.monospacedBold : SystemFontFaces.monospacedRegular
        }
        return UIFont(size: size, weight: effectiveWeight, face: face, isSystem: true, design: design, style: style, category: category, boldFactory: boldFactory, isNavigationFont: isNavigationFont)
    }
    // Navigation labels use a distinct font configuration (N35 descriptor observations).
    internal static func navigationFont(ofSize size: CGFloat, weight: Weight) -> UIFont {
        system(size: size, weight: weight, isNavigationFont: true)
    }
    // The faces that draw the text in this font, or nil if a character has none. Only the
    // system font cascades: docs/spec/UIKit/system-font-fallback.md.
    internal func runs(_ text: String) -> [(face: FontFace, text: String)]? {
        // Only NSString.size applies a matrix or a fixed advance to what it measures.
        guard adjustment.matrix == nil, adjustment.fixedAdvance == nil, adjustment.featureSettings == nil else {
            nashiUnimplemented("UIFont.init(descriptor:size:)")
        }
        return faceRuns(text)
    }
    /// The size Japanese text is tracked for. The monospaced design keeps the face's advances.
    internal var trackedSize: CGFloat? { isSystem && design != .monospaced ? pointSize : nil }
    fileprivate func faceRuns(_ text: String) -> [(face: FontFace, text: String)]? {
        let member = "UIFont.init(descriptor:size:)"
        var later = isSystem || face.isStandIn
            ? SystemFontFaces.cascade(bold: weight >= .semibold, systemSize: trackedSize) : []
        if let cascade = adjustment.cascadeList {
            guard let listed = cascade.value as? [UIFontDescriptor] else { nashiUnimplemented(member) }
            later = listed.map { descriptor in { descriptor.listedFace(member) } }
        }
        let runs = face.runs(text, then: later) {
            [$0.precomposedStringWithCanonicalMapping, $0.decomposedStringWithCanonicalMapping]
        }
        // Where a list ends, the simulator goes on to fonts of its own.
        guard runs != nil || adjustment.cascadeList == nil else { nashiUnimplemented(member) }
        return runs
    }

    internal var traits: UIFontDescriptor.SymbolicTraits {
        // An italic system font of size 0 reports the class alone (SystemFont/italic_factory_traits).
        if isSystem && size == 0 && face.subfamily.lowercased().contains("italic") { return .classSansSerif }
        var result: UIFontDescriptor.SymbolicTraits = []
        if weight >= .semibold { result.insert(.traitBold) }
        if face.subfamily.lowercased().contains("italic") { result.insert(.traitItalic) }
        if design == .monospaced || (!isSystem && face.hasFixedLatinAdvance) {
            result.insert(UIFontDescriptor.SymbolicTraits(rawValue: 1 << 10))
        }
        return result
    }

    /// The bold and italic variant of a system font.
    internal func withTraits(_ requested: UIFontDescriptor.SymbolicTraits) -> UIFont {
        let bold = requested.contains(.traitBold)
        let italic = requested.contains(.traitItalic)

        let newWeight: Weight
        if let style {
            // S23: both caption styles retain an existing combined
            // bold/italic face on an empty request.
            if (style == .caption1 || style == .caption2),
               requested.isEmpty, traits.contains([.traitBold, .traitItalic]) {
                return self
            }
            // Preferred styles select their base weight when bold is not requested.
            if bold {
                switch style {
                case .extraLargeTitle, .extraLargeTitle2: newWeight = .black
                case .largeTitle, .title1, .title2: newWeight = .bold
                default: newWeight = .semibold
                }
            } else {
                newWeight = style.baseWeight
            }
        } else if bold {
            // S21: a weighted face other than regular keeps its weight.
            newWeight = weight == .regular ? .semibold : weight
        } else {
            newWeight = weight >= .semibold ? .regular : weight
        }
        if newWeight == weight && italic == traits.contains(.traitItalic) { return self }
        return Self.system(size: size, weight: newWeight, style: style, category: category, italic: italic,
                           isNavigationFont: isNavigationFont, design: design)
    }

    open class func italicSystemFont(ofSize fontSize: CGFloat) -> UIFont {
        system(size: fontSize >= 0 ? fontSize : 12, weight: .regular, italic: true)
    }
    open class func monospacedSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        system(size: fontSize <= 0 ? 12 : fontSize, weight: weight, design: .monospaced)
    }
    open class func monospacedDigitSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        system(size: fontSize <= 0 ? 12 : fontSize, weight: weight, design: .monospacedDigits)
    }
    open func withSize(_ fontSize: CGFloat) -> UIFont {
        adjusted(size: fontSize > 0 ? fontSize : pointSize, leading: adjustment.leading)
    }

    open class var familyNames: [String] { fontRegistry.listedFamilyNames }
    open class func fontNames(forFamilyName familyName: String) -> [String] {
        fontRegistry.listedFaces(family: familyName).map(\.postScript)
    }
    open var familyName: String {
        if let family = nashiSystemFamily { return family }
        guard !isSystem else { nashiUnimplemented("UIFont.familyName") }
        return face.family
    }
    open var fontName: String {
        // Nashi's name for its system font (T7 of docs/spec/UIKit/UIFontTextStyles.md).
        guard !isSystem else {
            let style = face.subfamily.filter { $0 != " " }
            return (design == .monospaced ? "NashiSystemMonospacedFont-" : "NashiSystemFont-") + style
        }
        return face.postScript
    }

    open var pointSize: CGFloat { size }

    private var scale: CGFloat { size / CGFloat(face.units) }
    private var verticalScale: CGFloat { scale * (adjustment.matrix?.d ?? 1) }
    private var isUnknownStyle: Bool { style != nil && style?.metricsAtDefaultSize == nil }

    open var ascender: CGFloat {
        if !isSystem { return face.ascender * verticalScale }
        if isUnknownStyle { return pointSize * 11.040234 / 12 }
        return pointSize * 1950 / 2048
    }
    open var descender: CGFloat {
        if !isSystem { return face.descender * verticalScale }
        if isUnknownStyle { return -pointSize * 2.759766 / 12 }
        return -pointSize * 494 / 2048
    }
    open var leading: CGFloat {
        if !isSystem { return face.leading * verticalScale }
        guard let metrics = style?.metrics(category: category) else { return 0 * pointSize }
        return metrics.leading * pointSize / metrics.size + adjustment.leading
    }
    open var capHeight: CGFloat {
        if !isSystem { return face.capHeight * verticalScale }
        if isUnknownStyle { return pointSize * 8.607422 / 12 }
        return pointSize * 1443 / 2048
    }
    open var xHeight: CGFloat {
        guard pointSize.isFinite else { return .nan }
        if !isSystem { return face.xHeight * verticalScale }
        if isUnknownStyle { return pointSize * 6.275391 / 12 }
        if design == .monospaced {
            // Recorded at the named weights only: SystemFont/monospaced_factory_vertical_metrics.
            guard let units = Weight.monospacedXHeightUnits[weight.rawValue] else { nashiUnimplemented("UIFont.xHeight") }
            return pointSize * units / 2048
        }
        return pointSize * weight.xHeightUnits(at: pointSize) / 2048
    }
    // Without the leading (docs/spec/UIKit/UIFontTextStyles.md S15).
    open var lineHeight: CGFloat { ascender - descender }

    /// Where the system font's underline begins below the baseline and how thick it is, before either
    /// is brought to pixels (docs/spec/SwiftUI/TextModifiers.md, "Underline in the system font").
    internal var systemUnderline: (offset: CGFloat, thickness: CGFloat)? {
        isSystem ? (pointSize * 240 / 2048, pointSize * 117 / 2048) : nil
    }

    open class var labelFontSize: CGFloat { 17 } // docs/spec/UIKit/UIFontTextStyles.md S3
    open class var buttonFontSize: CGFloat { 18 } // docs/spec/UIKit/UIFontTextStyles.md S3
    open class var smallSystemFontSize: CGFloat { 12 } // docs/spec/UIKit/UIFontTextStyles.md S3
    open class var systemFontSize: CGFloat { 14 } // docs/spec/UIKit/UIFontTextStyles.md S3
    open var fontDescriptor: UIFontDescriptor { UIFontDescriptor(font: self) }

    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIFont.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIFont.encode(with:)") }
    open func copy(with zone: NSZone? = nil) -> Any { self }
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIFont else { return false }
        return size == other.size && face.postScript == other.face.postScript && isSystem == other.isSystem && design == other.design && weight == other.weight && style == other.style && category == other.category && boldFactory == other.boldFactory && isNavigationFont == other.isNavigationFont && scaling == other.scaling && adjustment == other.adjustment
    }
    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(size)
        hasher.combine(face.postScript)
        hasher.combine(isSystem)
        hasher.combine(design)
        hasher.combine(weight)
        hasher.combine(style)
        hasher.combine(category)
        hasher.combine(boldFactory)
        hasher.combine(isNavigationFont)
        // Not the base size or a negative maximum: fonts differing in one are unequal and hash alike (U11).
        hasher.combine(scaling?.textStyle)
        hasher.combine(scaling?.maximumPointSize.flatMap { $0 > 0 ? $0 : nil })
        hasher.combine(adjustment)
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
        internal var baseWeight: Weight {
            switch self {
            case .extraLargeTitle, .extraLargeTitle2: return .bold
            case .headline: return .semibold
            default: return .regular
            }
        }

        // Complete default-style domain, from preferred_* public records.
        internal var metricsAtDefaultSize: (size: CGFloat, leading: CGFloat)? {
            switch self {
            case .largeTitle: return (34, 0.425781)
            case .title1: return (28, 0.585937)
            case .title2: return (22, 1.746094)
            case .title3: return (20, 1.132813)
            case .headline: return (17, 1.712891)
            case .subheadline: return (15, 2.099609)
            case .body: return (17, 1.712891)
            case .callout: return (16, 1.90625)
            case .footnote: return (13, 2.486328)
            case .caption1: return (12, 1.679687)
            case .caption2: return (11, -0.126953)
            case .extraLargeTitle: return (36, -0.960937)
            case .extraLargeTitle2: return (28, 0.585937)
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

        // The observed optical transition has two plateaus and changes
        // slope near 19 and 24 points (S16/S22). These fractional anchors
        // satisfy the rounded public records for the full named-weight domain.
        private static let opticalSizes: [CGFloat] = [17, 19, 24, 28]
        private static let opticalMetrics: [(weight: Weight, units: [CGFloat])] = [
            (.ultraLight, [1076.182, 1072.836, 1046.655, 1039.831]),
            (.thin,       [1076.594, 1073.173, 1046.842, 1039.731]),
            (.light,      [1077.491, 1073.891, 1046.982, 1039.812]),
            (.regular,    [1077.941, 1074.547, 1046.873, 1040.039]),
            (.medium,     [1086.483, 1083.257, 1058.081, 1051.665]),
            (.semibold,   [1092.565, 1089.576, 1066.195, 1060.163]),
            (.bold,       [1100.957, 1098.421, 1077.153, 1072.102]),
            (.heavy,      [1113.041, 1111.137, 1093.424, 1089.124]),
            (.black,      [1123.600, 1122.145, 1107.600, 1103.883]),
        ]

        internal static let monospacedXHeightUnits: [CGFloat: CGFloat] = Dictionary(uniqueKeysWithValues: [
            (Weight.ultraLight, 1077), (.thin, 1077), (.light, 1077), (.regular, 1083), (.medium, 1088),
            (.semibold, 1093), (.bold, 1100), (.heavy, 1113), (.black, 1113)
        ].map { ($0.0.rawValue, $0.1) })

        internal func xHeightUnits(at size: CGFloat) -> CGFloat {
            let sizes = Self.opticalSizes
            let profiles = Self.opticalMetrics

            func units(_ profile: [CGFloat]) -> CGFloat {
                if size <= sizes[0] { return profile[0] }
                for i in 1..<sizes.count where size <= sizes[i] {
                    let fraction = (size - sizes[i - 1]) / (sizes[i] - sizes[i - 1])
                    return profile[i - 1] + fraction * (profile[i] - profile[i - 1])
                }
                return profile[profile.count - 1]
            }

            if self <= profiles[0].weight { return units(profiles[0].units).rounded() }
            for i in 1..<profiles.count where self <= profiles[i].weight {
                let lower = profiles[i - 1]
                let upper = profiles[i]
                let fraction = (rawValue - lower.weight.rawValue) / (upper.weight.rawValue - lower.weight.rawValue)
                let lowerUnits = units(lower.units)
                return (lowerUnits + fraction * (units(upper.units) - lowerUnits)).rounded()
            }
            return units(profiles[profiles.count - 1].units).rounded()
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
        let member = "NSString.size(withAttributes:)"
        guard let attrs, attrs.count == 1, let font = attrs[.font] as? UIFont else { nashiUnimplemented(member) }
        let lines = (self as String).split(omittingEmptySubsequences: false, whereSeparator: { $0.isNewline })
        let adjustment = font.adjustment
        let matrix = adjustment.matrix
        guard adjustment.featureSettings == nil, matrix == nil || adjustment.fixedAdvance == nil else {
            nashiUnimplemented(member)
        }
        // TextMeasurement draws with the font's own face at its own advances; text that cascades, or whose
        // advances a descriptor changes, is measured run by run.
        guard matrix != nil || adjustment.fixedAdvance != nil
                || lines.contains(where: { font.faceRuns(String($0))?.contains { $0.face !== font.face } == true }) else {
            return TextMeasurement(self as String, attributes: attrs, member: member).size()
        }
        let width = lines.map { line -> CGFloat in
            guard let runs = font.faceRuns(String(line)) else { nashiUnimplemented(member) }
            return runs.reduce(0) { total, run in
                let (advance, glyphs) = run.face.measure(run.text, member: member)
                if let fixed = adjustment.fixedAdvance { return total + fixed * CGFloat(glyphs) }
                return total + advance * font.pointSize / CGFloat(run.face.units) * (matrix?.a ?? 1)
            }
        }.max() ?? 0
        return CGSize(width: width, height: CGFloat(lines.count) * font.lineHeight)
    }
}
