// SPDX-License-Identifier: Apache-2.0

// docs/spec/UIKit/UIFontDescriptor.md. A descriptor is either a dictionary of attributes or a system font
// with what was asked of it; no attribute names of a system font are known.
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

@objc(UIFontDescriptor)
open class UIFontDescriptor: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    private enum Source {
        case attributes([AttributeName: Any])
        case system(System)
    }

    private struct System {
        var font: UIFont
        /// Made by preferredFontDescriptor, which no font's descriptor equals.
        var preferred = false
        var traits: SymbolicTraits
        var size: CGFloat?
        var family: String?
        var design: SystemDesign?
        /// The simulator tells a design followed by traits from the other order.
        var traitsFollowDesign = false
        /// The requested traits other than bold and italic.
        var requested: SymbolicTraits = []
    }

    /// What the attributes name among the fonts of the target.
    private enum Resolution {
        case face(FontFace)
        /// A name, family or face that no font has.
        case none
        /// Nothing names a font.
        case unnamed
        /// A known text style, which outranks a name: its system font.
        case style(UIFont)
    }

    private let source: Source

    private init(source: Source) {
        self.source = source
        super.init()
    }

    internal convenience init(font: UIFont) {
        if font.isSystem {
            var traits = font.traits
            // SystemFont/monospaced_factory_traits.
            if font.design == .monospaced { traits.insert(.systemDescriptor) }
            var requested: SymbolicTraits = []
            if font.adjustment.leading != 0 {
                requested = font.adjustment.leading < 0 ? .traitTightLeading : .traitLooseLeading
                traits.formUnion(requested)
            }
            self.init(source: .system(System(font: font, traits: traits, requested: requested)))
            return
        }
        var attributes: [AttributeName: Any] = [.name: font.face.postScript, .size: font.pointSize]
        if let matrix = font.adjustment.matrix {
            attributes[.matrix] = matrix
            attributes[.coreTextMatrix] = matrix
        }
        if let advance = font.adjustment.fixedAdvance { attributes[.fixedAdvance] = advance }
        if let settings = font.adjustment.featureSettings { attributes[.featureSettings] = settings.value }
        if let cascade = font.adjustment.cascadeList { attributes[.cascadeList] = cascade.value }
        self.init(source: .attributes(attributes))
    }

    public init(fontAttributes attributes: [UIFontDescriptor.AttributeName: Any] = [:]) {
        source = .attributes(attributes)
        super.init()
    }
    public override convenience init() { self.init(fontAttributes: [:]) }
    public convenience init(name fontName: String, size: CGFloat) {
        self.init(fontAttributes: [.name: fontName, .size: size])
    }
    public convenience init(name fontName: String, matrix: CGAffineTransform) {
        self.init(fontAttributes: [.name: fontName, .matrix: matrix, .coreTextMatrix: matrix])
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIFontDescriptor.init(coder:)") }

    open class func preferredFontDescriptor(withTextStyle style: UIFont.TextStyle) -> UIFontDescriptor {
        guard style.metricsAtDefaultSize != nil else {
            return UIFontDescriptor(fontAttributes: [.textStyle: style.rawValue])
        }
        let font = UIFont.preferredFont(forTextStyle: style)
        return UIFontDescriptor(source: .system(System(
            font: font, preferred: true, traits: font.traits.union(.systemDescriptor))))
    }
    open class func preferredFontDescriptor(
        withTextStyle style: UIFont.TextStyle, compatibleWith traitCollection: UITraitCollection?
    ) -> UIFontDescriptor {
        guard traitCollection == nil else {
            nashiUnimplemented("UIFontDescriptor.preferredFontDescriptor(withTextStyle:compatibleWith:)")
        }
        return preferredFontDescriptor(withTextStyle: style)
    }

    open var pointSize: CGFloat {
        switch source {
        case .attributes(let attributes):
            let member = "UIFontDescriptor.pointSize"
            return requiredNumber(attributes[.size], member) ?? 0
        case .system(let system): return system.size ?? system.font.pointSize
        }
    }

    open var postscriptName: String {
        switch source {
        case .system(let system): return system.font.fontName
        case .attributes(let attributes):
            let member = "UIFontDescriptor.postscriptName"
            if textStyle(attributes, member) == nil, let name = string(attributes[.name], member) { return fontRegistry.lookup(name)?.postScript ?? name }
            switch resolve(attributes, member) {
            case .face(let face): return face.postScript
            case .none: return ""
            case .unnamed: return SystemFontFaces.regular.postScript
            case .style: nashiUnimplemented(member)
            }
        }
    }

    open var symbolicTraits: UIFontDescriptor.SymbolicTraits {
        switch source {
        case .system(let system): return system.traits
        case .attributes(let attributes):
            switch resolve(attributes, "UIFontDescriptor.symbolicTraits") {
            case .face(let face): return traits(of: face)
            case .none: return []
            case .unnamed: return .classSansSerif
            case .style(let font): return font.traits
            }
        }
    }

    open func withSymbolicTraits(_ symbolicTraits: UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? {
        let member = "UIFontDescriptor.withSymbolicTraits(_:)"
        let style = symbolicTraits.intersection([.traitBold, .traitItalic])
        let other = symbolicTraits.subtracting(style)
        switch source {
        case .system(let system):
            return UIFontDescriptor(source: .system(variant(of: system, style: style, other: other)))
        case .attributes(var attributes):
            guard other.isSubset(of: SymbolicTraits.classMask.union([
                .traitExpanded, .traitCondensed, .traitMonoSpace, .traitVertical, .traitUIOptimized])),
                  case .face(let face) = resolve(attributes, member) else { nashiUnimplemented(member) }
            let present = traits(of: face)
            // No face here can gain a width it lacks.
            guard other.intersection([.traitExpanded, .traitCondensed]).isSubset(of: present) else { return nil }
            let selected: FontFace
            if style == present.intersection([.traitBold, .traitItalic]) {
                selected = face
            } else {
                let variants = fontRegistry.variants(
                    of: face, bold: style.contains(.traitBold), italic: style.contains(.traitItalic))
                guard let found = only(variants, member) else { return nil }
                selected = found
            }
            attributes[.face] = nil
            attributes[.traits] = other.contains(.traitVertical)
                ? [TraitKey.symbolic: SymbolicTraits.traitVertical.rawValue] as [TraitKey: Any] : nil
            attributes[.name] = selected.postScript
            return UIFontDescriptor(fontAttributes: attributes)
        }
    }

    private func variant(of system: System, style: SymbolicTraits, other: SymbolicTraits) -> System {
        let member = "UIFontDescriptor.withSymbolicTraits(_:)"
        let leading: SymbolicTraits = [.traitTightLeading, .traitLooseLeading]
        if !other.isEmpty {
            // Only one other trait at a time, without bold or italic, has been observed.
            let single = [.traitTightLeading, .traitLooseLeading, .traitExpanded, .traitCondensed, .traitMonoSpace,
                          .traitVertical, .traitUIOptimized].contains(other) || other.isSubset(of: .classMask)
            guard style.isEmpty, single, other.isDisjoint(with: leading) || system.font.style != nil else {
                nashiUnimplemented(member)
            }
        }
        let font = system.font.adjusted(size: system.font.pointSize, leading: 0)
        let variant = font.withTraits(style)
        var traits = variant.traits
        // S21/S23: an intermediate system descriptor normally carries
        // bit 14. The complete style domain also records these exceptions.
        let combined: SymbolicTraits = [.traitBold, .traitItalic]
        switch (font.style, style) {
        case (.largeTitle, .traitItalic):
            traits = .traitItalic
        case (.largeTitle, combined),
             (.footnote, combined),
             (.subheadline, combined):
            traits = .traitItalic
        default:
            traits.formUnion(.systemDescriptor)
        }
        if other == .traitVertical {
            traits = .traitVertical
        } else {
            traits.formUnion(other.intersection(leading.union([.traitCondensed, .traitMonoSpace])))
        }
        var result = system
        result.font = variant
        result.preferred = false
        result.traits = traits
        result.requested = other
        result.traitsFollowDesign = system.design != nil
        return result
    }

    open func addingAttributes(_ attributes: [UIFontDescriptor.AttributeName: Any] = [:]) -> UIFontDescriptor {
        switch source {
        case .attributes(let existing):
            return UIFontDescriptor(fontAttributes: existing.merging(attributes) { _, new in new })
        case .system(var system):
            let member = "UIFontDescriptor.addingAttributes(_:)"
            for (key, value) in attributes {
                if key == .size, let size = requiredNumber(value, member) {
                    resize(&system, to: size)
                } else if key == .family {
                    system.family = string(value, member)
                } else {
                    nashiUnimplemented(member)
                }
            }
            return UIFontDescriptor(source: .system(system))
        }
    }

    open func withDesign(_ design: UIFontDescriptor.SystemDesign) -> UIFontDescriptor? {
        guard case .system(var system) = source else {
            // A text style among the attributes names a system font; its design has not been observed.
            if case .attributes(let attributes) = source,
               textStyle(attributes, "UIFontDescriptor.withDesign(_:)") != nil {
                nashiUnimplemented("UIFontDescriptor.withDesign(_:)")
            }
            return nil
        }
        system.design = design
        system.traitsFollowDesign = false
        system.preferred = false
        // A text style's descriptor reports no traits afterwards; another system font keeps its own.
        system.traits = system.font.style == nil ? system.traits.union(.systemDescriptor) : []
        return UIFontDescriptor(source: .system(system))
    }

    open func withFamily(_ newFamily: String) -> UIFontDescriptor {
        switch source {
        case .attributes(var attributes):
            attributes[.name] = nil
            attributes[.family] = newFamily
            return UIFontDescriptor(fontAttributes: attributes)
        case .system(var system):
            system.family = newFamily
            system.preferred = false
            system.traits.formUnion(.systemDescriptor)
            return UIFontDescriptor(source: .system(system))
        }
    }

    open func withFace(_ newFace: String) -> UIFontDescriptor {
        guard case .attributes(var attributes) = source else { nashiUnimplemented("UIFontDescriptor.withFace(_:)") }
        attributes[.name] = nil
        attributes[.face] = newFace
        return UIFontDescriptor(fontAttributes: attributes)
    }

    open func withMatrix(_ matrix: CGAffineTransform) -> UIFontDescriptor {
        guard case .attributes(var attributes) = source else { nashiUnimplemented("UIFontDescriptor.withMatrix(_:)") }
        attributes[.matrix] = matrix
        attributes[.coreTextMatrix] = matrix
        return UIFontDescriptor(fontAttributes: attributes)
    }

    open func withSize(_ newPointSize: CGFloat) -> UIFontDescriptor {
        switch source {
        case .attributes(var attributes):
            attributes[.size] = newPointSize
            return UIFontDescriptor(fontAttributes: attributes)
        case .system(var system):
            resize(&system, to: newPointSize)
            return UIFontDescriptor(source: .system(system))
        }
    }

    /// A size above 0 is the font's own: the descriptor equals one made at that size.
    private func resize(_ system: inout System, to size: CGFloat) {
        if size > 0 {
            system.font = system.font.adjusted(size: size, leading: system.font.adjustment.leading)
            system.size = nil
        } else {
            system.size = size
        }
    }

    open func matchingFontDescriptors(
        withMandatoryKeys mandatoryKeys: Set<UIFontDescriptor.AttributeName>?
    ) -> [UIFontDescriptor] {
        let member = "UIFontDescriptor.matchingFontDescriptors(withMandatoryKeys:)"
        let identifying: Set<AttributeName> = [.name, .family, .face, .traits]
        guard case .attributes(let attributes) = source, !identifying.isDisjoint(with: attributes.keys),
              (mandatoryKeys ?? []).isSubset(of: identifying.union([.size])
                  .union(AttributeName.all.filter { attributes[$0] == nil })) else { nashiUnimplemented(member) }
        guard textStyle(attributes, member) == nil else { nashiUnimplemented(member) }
        var faces: [FontFace]
        if attributes[.name] != nil {
            switch resolve(attributes, member) {
            case .face(let face): faces = [face]
            case .none: return []
            case .unnamed, .style: nashiUnimplemented(member)
            }
        } else {
            guard let family = string(attributes[.family], member) else { nashiUnimplemented(member) }
            faces = fontRegistry.faces(family: family)
        }
        if let face = string(attributes[.face], member) {
            faces = faces.filter { $0.subfamily.lowercased() == face.lowercased() }
        }
        if let requested = traitDictionary(attributes, member) {
            guard Set(requested.keys) == [.symbolic],
                  let symbolic = symbolicValue(requested[.symbolic], member),
                  symbolic.isSubset(of: [.traitBold, .traitItalic]) else { nashiUnimplemented(member) }
            faces = faces.filter { symbolic.isSubset(of: traits(of: $0)) }
        }
        _ = only(faces, member)
        return faces.map { UIFontDescriptor(fontAttributes: [.name: $0.postScript]) }
    }

    open var fontAttributes: [UIFontDescriptor.AttributeName: Any] {
        guard case .attributes(let attributes) = source else { nashiUnimplemented("UIFontDescriptor.fontAttributes") }
        return attributes
    }

    open var matrix: CGAffineTransform {
        // Without the attribute the simulator gives the zero transform.
        let zero = CGAffineTransform(a: 0, b: 0, c: 0, d: 0, tx: 0, ty: 0)
        guard case .attributes(let attributes) = source, let value = attributes[.matrix] else { return zero }
        guard let matrix = value as? CGAffineTransform else { nashiUnimplemented("UIFontDescriptor.matrix") }
        return matrix
    }

    open func object(forKey anAttribute: UIFontDescriptor.AttributeName) -> Any? {
        let member = "UIFontDescriptor.object(forKey:)"
        switch source {
        case .system(let system):
            if anAttribute == .size { return pointSize }
            if anAttribute == .textStyle, let style = system.font.style { return style.rawValue }
            if anAttribute == .family, let family = system.family { return family }
            // Recorded for the upright fonts of text styles (docs/spec/UIKit/UITraitCollection.md, U11).
            let font = system.font
            if anAttribute == .traits, font.style != nil, font.design == .proportional, !font.boldFactory,
               !system.traits.contains(.traitItalic) {
                return [TraitKey.symbolic: system.traits.rawValue, .weight: font.weight.rawValue,
                        .width: CGFloat(0), .slant: CGFloat(0)] as [TraitKey: Any]
            }
            nashiUnimplemented(member)
        case .attributes(let attributes):
            if let value = attributes[anAttribute] { return value }
            guard [.family, .face, .name, .visibleName, .characterSet, .traits].contains(anAttribute) else { return nil }
            let resolution = resolve(attributes, member)
            if case .style = resolution { nashiUnimplemented(member) }
            guard case .face(let face) = resolution else { return nil }
            switch anAttribute {
            case .family: return face.family
            case .face: return face.subfamily
            case .name: return face.postScript
            case .visibleName: return face.fullName
            case .characterSet:
                var set = CharacterSet()
                for range in face.scalarRanges {
                    guard let first = Unicode.Scalar(range.lowerBound), let last = Unicode.Scalar(range.upperBound) else {
                        nashiUnimplemented(member)
                    }
                    set.insert(charactersIn: first...last)
                }
                return set
            default:
                let subfamily = face.subfamily.lowercased()
                guard ["regular", "bold"].contains(subfamily) else { nashiUnimplemented(member) }
                return [TraitKey.symbolic: traits(of: face).rawValue, .weight: weight(of: face),
                        .width: CGFloat(0), .slant: CGFloat(0)] as [TraitKey: Any]
            }
        }
    }

    // True on the simulator: docs/spec/UIKit/UIFontDescriptor.md, P18.
    open class var supportsSecureCoding: Bool { true }
    open func encode(with coder: NSCoder) {
        nashiUnimplemented("UIFontDescriptor.encode(with:)")
    }
    open func copy(with zone: NSZone? = nil) -> Any { self }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIFontDescriptor else { return false }
        return self === other || identity == other.identity
    }
    open override var hash: Int { identity.hashValue }

    private var identity: [AnyHashable] {
        let member = "UIFontDescriptor.isEqual(_:)"
        switch source {
        case .attributes(let attributes):
            return [canonical(attributes, member)]
        case .system(let system):
            return [system.preferred, system.font, system.traits.rawValue, system.size, system.family,
                    system.design?.rawValue, system.requested.rawValue, system.traitsFollowDesign]
        }
    }

    /// The font of `UIFont(descriptor:size:)`. A size that is not above 0 asks for the descriptor's.
    internal func makeFont(size requested: CGFloat) -> UIFont {
        let member = "UIFont.init(descriptor:size:)"
        switch source {
        case .system(let system):
            let size = requested > 0 ? requested : system.size.map { $0 > 0 ? $0 : 12 } ?? system.font.pointSize
            let leading: CGFloat
            switch system.requested {
            case .traitTightLeading: leading = -2
            case .traitLooseLeading: leading = 2
            // Expanded, UI-optimized and a class make the font without them.
            case [], .traitExpanded, .traitUIOptimized: leading = 0
            default:
                guard system.requested.isSubset(of: .classMask) else { nashiUnimplemented(member) }
                leading = 0
            }
            guard system.design == nil || system.design == .default else { nashiUnimplemented(member) }
            return system.font.adjusted(size: size, leading: leading)
        case .attributes(let attributes):
            let own = requiredNumber(attributes[.size], member) ?? 0
            let size = requested > 0 ? requested : own > 0 ? own : 12
            var adjustment = UIFont.Adjustment()
            if let value = attributes[.matrix] {
                guard let matrix = value as? CGAffineTransform, matrix.b == 0, matrix.a > 0, matrix.d > 0,
                      matrix.a.isFinite, matrix.d.isFinite else { nashiUnimplemented(member) }
                if matrix != .identity { adjustment.matrix = matrix }
            }
            if let advance = requiredNumber(attributes[.fixedAdvance], member), advance != 0 {
                guard advance > 0, advance.isFinite else { nashiUnimplemented(member) }
                adjustment.fixedAdvance = advance
            }
            adjustment.featureSettings = attributes[.featureSettings].map {
                UIFont.Kept(value: $0, canonical: canonical($0, member))
            }
            adjustment.cascadeList = attributes[.cascadeList].map {
                UIFont.Kept(value: $0, canonical: canonical($0, member))
            }
            let face: FontFace
            switch resolve(attributes, member) {
            case .face(let found): face = found
            case .style(let font): return font.withSize(size)
            case .none, .unnamed: face = SystemFontFaces.regular
            }
            return UIFont.custom(face: face, size: size, adjustment: adjustment)
        }
    }

    /// The text style, when the attributes name one the system has.
    private func textStyle(_ attributes: [AttributeName: Any], _ member: String) -> UIFont.TextStyle? {
        guard let value = attributes[.textStyle] else { return nil }
        let style = value as? UIFont.TextStyle ?? string(value, member).map { UIFont.TextStyle(rawValue: $0) }
        return style?.metricsAtDefaultSize == nil ? nil : style
    }

    /// The face a cascade list's entry names.
    internal func listedFace(_ member: String) -> FontFace {
        guard case .attributes(let attributes) = source,
              Set(attributes.keys).isSubset(of: [.name, .size]),
              case .face(let face) = resolve(attributes, member) else { nashiUnimplemented(member) }
        return face
    }

    private func resolve(_ attributes: [AttributeName: Any], _ member: String) -> Resolution {
        _ = traitDictionary(attributes, member)
        if let style = textStyle(attributes, member) {
            // Only a name and a size have been observed beside a text style.
            guard Set(attributes.keys).isSubset(of: [.textStyle, .name, .size]) else { nashiUnimplemented(member) }
            return .style(UIFont.preferredFont(forTextStyle: style))
        }
        let name = string(attributes[.name], member)
        let family = string(attributes[.family], member)
        let subfamily = string(attributes[.face], member)
        let visibleName = string(attributes[.visibleName], member)
        // A family, face or visible name that the found face does not have leaves no font.
        func agrees(_ face: FontFace) -> Bool {
            (family.map { $0.lowercased() == face.family.lowercased() } ?? true)
                && (subfamily.map { $0.lowercased() == face.subfamily.lowercased() } ?? true)
                && (visibleName.map { $0 == face.fullName } ?? true)
        }
        if let name {
            // The font made when nothing else is names the default font, as its descriptor does.
            if fontRegistry.lookup(name) == nil, name == SystemFontFaces.regular.postScript,
               family == nil, subfamily == nil, visibleName == nil {
                return .unnamed
            }
            guard let face = fontRegistry.lookup(name), agrees(face) else { return .none }
            return .face(face)
        }
        if let family {
            let faces = fontRegistry.faces(family: family).filter(agrees)
            guard !faces.isEmpty else { return .none }
            guard subfamily == nil, let requested = traitDictionary(attributes, member) else {
                if subfamily == nil, let regular = faces.first(where: { $0.subfamily.lowercased() == "regular" }) {
                    return .face(regular)
                }
                guard let face = only(faces, member) else { return .none }
                return .face(face)
            }
            guard Set(requested.keys).isSubset(of: [.symbolic, .weight, .width]) else { nashiUnimplemented(member) }
            var candidates = faces
            if requested[.symbolic] != nil {
                guard let symbolic = symbolicValue(requested[.symbolic], member) else { nashiUnimplemented(member) }
                let style = symbolic.intersection([.traitBold, .traitItalic])
                candidates = candidates.filter { traits(of: $0).intersection([.traitBold, .traitItalic]) == style }
            }
            if let wanted = requiredNumber(requested[.weight], member) {
                guard wanted.isFinite else { nashiUnimplemented(member) }
                candidates.sort { abs(weight(of: $0) - wanted) < abs(weight(of: $1) - wanted) }
            }
            guard let face = only(candidates, member) else { nashiUnimplemented(member) }
            return .face(face)
        }
        if let subfamily {
            // Which of the fonts that have a face of this name is meant is not known.
            guard !fontRegistry.hasFace(subfamily: subfamily),
                  !["regular", "bold", "italic", "bold italic"].contains(subfamily.lowercased()) else {
                nashiUnimplemented(member)
            }
            return .none
        }
        guard attributes[.traits] == nil else { nashiUnimplemented(member) }
        return .unnamed
    }

    /// The first of the candidates. Among several, which one the simulator takes is known only of
    /// regular, bold, italic and bold italic faces.
    private func only(_ faces: [FontFace], _ member: String) -> FontFace? {
        guard faces.count < 2 || faces.allSatisfy({
            ["regular", "bold", "italic", "bold italic"].contains($0.subfamily.lowercased())
        }) else { nashiUnimplemented(member) }
        return faces.first
    }

    private func traits(of face: FontFace) -> SymbolicTraits {
        UIFont.custom(face: face, size: 0, adjustment: UIFont.Adjustment()).traits
    }
    private func weight(of face: FontFace) -> CGFloat { face.subfamily.lowercased().contains("bold") ? 0.4 : 0 }

    private func string(_ value: Any?, _ member: String) -> String? {
        guard let value else { return nil }
        guard let text = value as? String else { nashiUnimplemented(member) }
        return text
    }

    private func number(_ value: Any) -> CGFloat? {
        if let n = value as? CGFloat { return n }
        if let n = value as? Double { return CGFloat(n) }
        if let n = value as? Float { return CGFloat(n) }
        if let n = value as? Int { return CGFloat(n) }
        if let n = value as? UInt32 { return CGFloat(n) }
        if let n = value as? UInt { return CGFloat(n) }
        if let n = value as? NSNumber { return CGFloat(n.doubleValue) }
        return nil
    }
    private func requiredNumber(_ value: Any?, _ member: String) -> CGFloat? {
        guard let value else { return nil }
        guard let result = number(value) else { nashiUnimplemented(member) }
        return result
    }
    private func traitDictionary(_ attributes: [AttributeName: Any], _ member: String) -> [TraitKey: Any]? {
        guard let value = attributes[.traits] else { return nil }
        // A value that is no number, a UIFont.Weight among them, ends the simulator's process.
        guard let dictionary = value as? [TraitKey: Any], dictionary.values.allSatisfy({ number($0) != nil }) else {
            nashiUnimplemented(member)
        }
        return dictionary
    }
    private func symbolicValue(_ value: Any?, _ member: String) -> SymbolicTraits? {
        guard let value else { return nil }
        guard let n = number(value), let raw = UInt32(exactly: n) else { nashiUnimplemented(member) }
        return SymbolicTraits(rawValue: raw)
    }

    /// An attribute value as Equatable data: numbers of any type compare by value.
    private func canonical(_ value: Any, _ member: String) -> AnyHashable {
        if let text = value as? String { return text }
        if let style = value as? UIFont.TextStyle { return style.rawValue }
        if let descriptor = value as? UIFontDescriptor { return descriptor as NSObject }
        if let set = value as? CharacterSet { return set }
        if let m = value as? CGAffineTransform { return [m.a, m.b, m.c, m.d, m.tx, m.ty] }
        if let n = number(value) { return n }
        func members<Key: RawRepresentable>(_ dictionary: [Key: Any]) -> AnyHashable where Key.RawValue == String {
            var result: [String: AnyHashable] = [:]
            for (key, item) in dictionary { result[key.rawValue] = canonical(item, member) }
            return result
        }
        if let d = value as? [AttributeName: Any] { return members(d) }
        if let d = value as? [TraitKey: Any], let checked = traitDictionary([.traits: d], member) { return members(checked) }
        if let d = value as? [FeatureKey: Any] { return members(d) }
        if let list = value as? [Any] { return list.map { canonical($0, member) } }
        if let other = value as? AnyHashable { return other }
        nashiUnimplemented(member)
    }
}

extension UIFontDescriptor {
    @frozen public struct SymbolicTraits: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public let rawValue: UInt32

        public static var traitItalic: SymbolicTraits { SymbolicTraits(rawValue: 1) }
        public static var traitBold: SymbolicTraits { SymbolicTraits(rawValue: 2) }
        public static var traitExpanded: SymbolicTraits { SymbolicTraits(rawValue: 1 << 5) }
        public static var traitCondensed: SymbolicTraits { SymbolicTraits(rawValue: 1 << 6) }
        public static var traitMonoSpace: SymbolicTraits { SymbolicTraits(rawValue: 1 << 10) }
        public static var traitVertical: SymbolicTraits { SymbolicTraits(rawValue: 1 << 11) }
        public static var traitUIOptimized: SymbolicTraits { SymbolicTraits(rawValue: 1 << 12) }
        public static var traitTightLeading: SymbolicTraits { SymbolicTraits(rawValue: 1 << 15) }
        public static var traitLooseLeading: SymbolicTraits { SymbolicTraits(rawValue: 1 << 16) }
        public static var classMask: SymbolicTraits { SymbolicTraits(rawValue: 0xF000_0000) }
        public static var classOldStyleSerifs: SymbolicTraits { SymbolicTraits(rawValue: 1 << 28) }
        public static var classTransitionalSerifs: SymbolicTraits { SymbolicTraits(rawValue: 2 << 28) }
        public static var classModernSerifs: SymbolicTraits { SymbolicTraits(rawValue: 3 << 28) }
        public static var classClarendonSerifs: SymbolicTraits { SymbolicTraits(rawValue: 4 << 28) }
        public static var classSlabSerifs: SymbolicTraits { SymbolicTraits(rawValue: 5 << 28) }
        public static var classFreeformSerifs: SymbolicTraits { SymbolicTraits(rawValue: 7 << 28) }
        public static var classSansSerif: SymbolicTraits { SymbolicTraits(rawValue: 8 << 28) }
        public static var classOrnamentals: SymbolicTraits { SymbolicTraits(rawValue: 9 << 28) }
        public static var classScripts: SymbolicTraits { SymbolicTraits(rawValue: 10 << 28) }
        public static var classSymbolic: SymbolicTraits { SymbolicTraits(rawValue: 12 << 28) }
    }

    public typealias Class = Int

    public struct AttributeName: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String

        public static var cascadeList: AttributeName { AttributeName(rawValue: "NSCTFontCascadeListAttribute") }
        public static var characterSet: AttributeName { AttributeName(rawValue: "NSCTFontCharacterSetAttribute") }
        public static var face: AttributeName { AttributeName(rawValue: "NSFontFaceAttribute") }
        public static var family: AttributeName { AttributeName(rawValue: "NSFontFamilyAttribute") }
        public static var featureSettings: AttributeName { AttributeName(rawValue: "NSCTFontFeatureSettingsAttribute") }
        public static var fixedAdvance: AttributeName { AttributeName(rawValue: "NSCTFontFixedAdvanceAttribute") }
        public static var matrix: AttributeName { AttributeName(rawValue: "NSFontMatrixAttribute") }
        public static var name: AttributeName { AttributeName(rawValue: "NSFontNameAttribute") }
        public static var size: AttributeName { AttributeName(rawValue: "NSFontSizeAttribute") }
        public static var textStyle: AttributeName { AttributeName(rawValue: "NSCTFontUIUsageAttribute") }
        public static var traits: AttributeName { AttributeName(rawValue: "NSCTFontTraitsAttribute") }
        public static var visibleName: AttributeName { AttributeName(rawValue: "NSFontVisibleNameAttribute") }
    }

    public struct TraitKey: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String

        public static var slant: TraitKey { TraitKey(rawValue: "NSCTFontSlantTrait") }
        public static var symbolic: TraitKey { TraitKey(rawValue: "NSCTFontSymbolicTrait") }
        public static var weight: TraitKey { TraitKey(rawValue: "NSCTFontWeightTrait") }
        public static var width: TraitKey { TraitKey(rawValue: "NSCTFontProportionTrait") }
    }

    public struct FeatureKey: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String

        public static var type: FeatureKey { FeatureKey(rawValue: "CTFeatureTypeIdentifier") }
        public static var selector: FeatureKey { FeatureKey(rawValue: "CTFeatureSelectorIdentifier") }
        @available(iOS, deprecated: 15.0)
        public static var featureIdentifier: FeatureKey { FeatureKey(rawValue: "CTFeatureTypeIdentifier") }
        @available(iOS, deprecated: 15.0)
        public static var typeIdentifier: FeatureKey { FeatureKey(rawValue: "CTFeatureSelectorIdentifier") }
    }

    public struct SystemDesign: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String

        public static var `default`: SystemDesign { SystemDesign(rawValue: "NSCTFontUIFontDesignDefault") }
        public static var rounded: SystemDesign { SystemDesign(rawValue: "NSCTFontUIFontDesignRounded") }
        public static var monospaced: SystemDesign { SystemDesign(rawValue: "NSCTFontUIFontDesignMonospaced") }
        public static var serif: SystemDesign { SystemDesign(rawValue: "NSCTFontUIFontDesignSerif") }
    }
}

extension UIFontDescriptor.SymbolicTraits {
    /// Bit 14, which no public constant names and the descriptors of system fonts carry.
    fileprivate static var systemDescriptor: UIFontDescriptor.SymbolicTraits { Self(rawValue: 1 << 14) }
}

extension UIFontDescriptor.AttributeName {
    /// The second key under which the simulator holds a matrix.
    fileprivate static var coreTextMatrix: UIFontDescriptor.AttributeName { Self(rawValue: "NSCTFontMatrixAttribute") }
    fileprivate static var all: [UIFontDescriptor.AttributeName] {
        [.cascadeList, .characterSet, .face, .family, .featureSettings, .fixedAdvance, .matrix, .name, .size, .textStyle,
         .traits, .visibleName]
    }
}
