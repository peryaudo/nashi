// SPDX-License-Identifier: Apache-2.0

// What a trait collection holds (docs/spec/UIKit/UITraitCollection.md, "Oracle answers").

import Foundation
import NashiUIKitTypes
internal import NashiRuntime

/// Every trait of a collection. A trait holding its unspecified value is a trait the collection lacks.
internal struct TraitValues: Hashable {
    var userInterfaceIdiom = UIUserInterfaceIdiom.unspecified
    var userInterfaceStyle = UIUserInterfaceStyle.unspecified
    var layoutDirection = UITraitEnvironmentLayoutDirection.unspecified
    var displayScale: CGFloat = 0 {
        didSet { if displayScale == 0 { displayScale = 0 } }
    }
    var horizontalSizeClass = UIUserInterfaceSizeClass.unspecified
    var verticalSizeClass = UIUserInterfaceSizeClass.unspecified
    var preferredContentSizeCategory = UIContentSizeCategory.unspecified
    var displayGamut = UIDisplayGamut.unspecified
    var accessibilityContrast = UIAccessibilityContrast.unspecified
    var userInterfaceLevel = UIUserInterfaceLevel.unspecified
    var legibilityWeight = UILegibilityWeight.unspecified
    var forceTouchCapability = UIForceTouchCapability.unknown
    var activeAppearance = UIUserInterfaceActiveAppearance.unspecified
    var toolbarItemPresentationSize = UINSToolbarItemPresentationSize.unspecified
    var listEnvironment = UIListEnvironment.unspecified
    var imageDynamicRange = UIImage.DynamicRange.unspecified
    var sceneCaptureState = UISceneCaptureState.unspecified
    var typesettingLanguage: Locale.Language?
    var resolvesNaturalAlignmentWithBaseWritingDirection: Bool?
    var hdrHeadroomUsageLimit = UIHDRHeadroomUsageLimit.unspecified
    var custom: [ObjectIdentifier: CustomTraitValue] = [:]

    static func == (lhs: TraitValues, rhs: TraitValues) -> Bool {
        TraitField.all.allSatisfy { $0.equal(lhs, rhs) } && lhs.custom == rhs.custom
    }

    func hash(into hasher: inout Hasher) {
        for field in TraitField.all { field.hash(self, &hasher) }
        hasher.combine(Set(custom.keys))
    }

    /// Takes the traits a later element of a merge specifies. Of its custom traits only those with an optional
    /// value are taken.
    mutating func merge(_ other: TraitValues) {
        for field in TraitField.all where field.isSpecified(other) { field.copy(other, &self) }
        custom.merge(other.custom.filter { $0.value.isOptional }) { _, later in later }
    }

    /// These traits, with those of `defaults` where they specify none.
    func filling(from defaults: TraitValues) -> TraitValues {
        var values = self
        for field in TraitField.all where !field.isSpecified(self) { field.copy(defaults, &values) }
        return values
    }

    subscript<T: UITraitDefinition>(custom trait: T.Type) -> T.Value {
        get { custom[ObjectIdentifier(trait)].map { $0.value as! T.Value } ?? T.defaultValue }
        set {
            let isDefault = CustomTraitValue.equal(newValue, T.defaultValue)
            custom[ObjectIdentifier(trait)] = isDefault ? nil : CustomTraitValue(
                trait: trait, value: newValue, isOptional: T.Value.self is any OptionalValue.Type)
        }
    }

    /// The traits whose values differ, the system's first.
    func changedTraits(from other: TraitValues) -> [UITrait] {
        let system: [UITrait] = TraitField.all.filter { !$0.equal(self, other) }.map { $0.trait }
        let keys = Set(custom.keys).union(other.custom.keys).filter { custom[$0] != other.custom[$0] }
        let own = keys.compactMap { custom[$0] ?? other.custom[$0] }.sorted { $0.order < $1.order }
        return system + own.map(\.trait)
    }

    /// The device as it stands: what `current` holds before anything sets it.
    static var device: TraitValues {
        var values = filled
        values.horizontalSizeClass = .compact
        values.verticalSizeClass = .regular
        values.activeAppearance = .active
        values.forceTouchCapability = .unavailable
        values.hdrHeadroomUsageLimit = .active
        values.sceneCaptureState = .inactive
        values.imageDynamicRange = .standard
        return values
    }

    /// The traits a collection made current takes from the device when it lacks them.
    static var filled: TraitValues {
        var values = TraitValues()
        values.userInterfaceIdiom = .phone
        values.userInterfaceStyle = DeviceAppearance.style
        values.layoutDirection = .leftToRight
        values.displayScale = 3
        values.preferredContentSizeCategory = .large
        values.displayGamut = .P3
        values.accessibilityContrast = .normal
        values.userInterfaceLevel = .base
        values.legibilityWeight = .regular
        return values
    }
}

private protocol OptionalValue {}
extension Optional: OptionalValue {}

/// The value of a custom trait. A value that is not `Equatable` equals only itself.
internal final class CustomTraitValue: Equatable {
    let trait: UITrait
    let value: Any
    let isOptional: Bool
    /// The place of the trait among the custom traits, in the order they were first given a value.
    let order: Int

    private static let registryLock = NSLock()
    nonisolated(unsafe) private static var registry: [ObjectIdentifier: Int] = [:]

    init(trait: UITrait, value: Any, isOptional: Bool) {
        self.trait = trait
        self.value = value
        self.isOptional = isOptional
        let key = ObjectIdentifier(trait)
        order = Self.registryLock.withLock {
            if let order = Self.registry[key] { return order }
            let order = Self.registry.count
            Self.registry[key] = order
            return order
        }
    }

    static func equal(_ lhs: Any, _ rhs: Any) -> Bool {
        func compare<E: Equatable>(_ lhs: E) -> Bool { (rhs as? E) == lhs }
        guard let lhs = lhs as? any Equatable else { return false }
        return compare(lhs)
    }

    static func == (lhs: CustomTraitValue, rhs: CustomTraitValue) -> Bool {
        lhs === rhs || equal(lhs.value, rhs.value)
    }
}

/// One system trait of `TraitValues`.
internal struct TraitField {
    let trait: any SystemTrait.Type
    let isSpecified: (TraitValues) -> Bool
    let copy: (TraitValues, inout TraitValues) -> Void
    let equal: (TraitValues, TraitValues) -> Bool
    let hash: (TraitValues, inout Hasher) -> Void
    let encode: (TraitValues, NSCoder) -> Void
    /// False when the archive holds the trait in a form that cannot be read.
    let decode: (NSCoder, inout TraitValues) -> Bool

    private init<V: Hashable>(
        _ trait: any SystemTrait.Type, _ path: WritableKeyPath<TraitValues, V>,
        encode: @escaping (V, NSCoder, String) -> Void, decode: @escaping (NSCoder, String) -> V?
    ) {
        let key = trait.identifier
        self.trait = trait
        isSpecified = { $0[keyPath: path] != TraitValues()[keyPath: path] }
        copy = { $1[keyPath: path] = $0[keyPath: path] }
        equal = { $0[keyPath: path] == $1[keyPath: path] }
        hash = { $1.combine($0[keyPath: path]) }
        self.encode = { values, coder in
            if values[keyPath: path] != TraitValues()[keyPath: path] { encode(values[keyPath: path], coder, key) }
        }
        self.decode = { coder, values in
            guard coder.containsValue(forKey: key) else { return true }
            guard let value = decode(coder, key) else { return false }
            values[keyPath: path] = value
            return true
        }
    }

    private static func number<V: Hashable & RawRepresentable>(
        _ trait: any SystemTrait.Type, _ path: WritableKeyPath<TraitValues, V>
    ) -> TraitField where V.RawValue == Int {
        TraitField(trait, path, encode: { $1.encode($0.rawValue, forKey: $2) },
                   decode: { V(rawValue: $0.decodeInteger(forKey: $1)) })
    }

    private static func string(_ coder: NSCoder, _ key: String) -> String? {
        coder.decodeObject(of: NSString.self, forKey: key).map { String($0) }
    }

    // A language equals another by the components it stores, which its identifiers and getters fill in; only
    // its `Codable` form keeps them as they are.
    private static func encodeLanguage(_ language: Locale.Language, _ coder: NSCoder, _ key: String) {
        do {
            coder.encode(try JSONEncoder().encode(language) as NSData, forKey: key)
        } catch {
            preconditionFailure("UITraitCollection.encode(with:): \(error)")
        }
    }

    private static func decodeLanguage(_ coder: NSCoder, _ key: String) -> Locale.Language? {
        coder.decodeObject(of: NSData.self, forKey: key)
            .flatMap { try? JSONDecoder().decode(Locale.Language.self, from: $0 as Data) }
    }

    /// In the order `changedTraits(from:)` lists them.
    static let all: [TraitField] = [
        number(SystemTraits.UserInterfaceIdiom.self, \.userInterfaceIdiom),
        number(SystemTraits.UserInterfaceStyle.self, \.userInterfaceStyle),
        number(SystemTraits.LayoutDirection.self, \.layoutDirection),
        TraitField(SystemTraits.DisplayScale.self, \.displayScale,
                   encode: { $1.encode(Double($0), forKey: $2) },
                   decode: { CGFloat($0.decodeDouble(forKey: $1)) }),
        number(SystemTraits.HorizontalSizeClass.self, \.horizontalSizeClass),
        number(SystemTraits.VerticalSizeClass.self, \.verticalSizeClass),
        number(SystemTraits.ForceTouchCapability.self, \.forceTouchCapability),
        TraitField(SystemTraits.PreferredContentSizeCategory.self, \.preferredContentSizeCategory,
                   encode: { $1.encode($0.rawValue as NSString, forKey: $2) },
                   decode: { string($0, $1).map { UIContentSizeCategory(rawValue: $0) } }),
        number(SystemTraits.DisplayGamut.self, \.displayGamut),
        number(SystemTraits.AccessibilityContrast.self, \.accessibilityContrast),
        number(SystemTraits.UserInterfaceLevel.self, \.userInterfaceLevel),
        number(SystemTraits.LegibilityWeight.self, \.legibilityWeight),
        number(SystemTraits.ActiveAppearance.self, \.activeAppearance),
        number(SystemTraits.ToolbarItemPresentationSize.self, \.toolbarItemPresentationSize),
        number(SystemTraits.ImageDynamicRange.self, \.imageDynamicRange),
        number(SystemTraits.SceneCaptureState.self, \.sceneCaptureState),
        number(SystemTraits.ListEnvironment.self, \.listEnvironment),
        TraitField(SystemTraits.TypesettingLanguage.self, \.typesettingLanguage,
                   encode: { if let language = $0 { encodeLanguage(language, $1, $2) } },
                   decode: { coder, key in decodeLanguage(coder, key).map { Optional($0) } }),
        TraitField(SystemTraits.ResolvesNaturalAlignmentWithBaseWritingDirection.self,
                   \.resolvesNaturalAlignmentWithBaseWritingDirection,
                   encode: { if let flag = $0 { $1.encode(flag, forKey: $2) } },
                   decode: { $0.decodeBool(forKey: $1) }),
        number(SystemTraits.HDRHeadroomUsageLimit.self, \.hdrHeadroomUsageLimit),
    ]
}

/// The system's trait types as far as the trait lists name them. Their public declarations belong to no area yet.
internal protocol SystemTrait: UITraitDefinition where Value == Void {}
internal protocol ColorSystemTrait: SystemTrait {}

extension SystemTrait {
    static var defaultValue: Void { () }
    static var name: String { String(describing: Self.self) }
    static var identifier: String { "UITrait" + name }
}

extension ColorSystemTrait {
    static var affectsColorAppearance: Bool { true }
}

internal enum SystemTraits {
    struct UserInterfaceIdiom: ColorSystemTrait {}
    struct UserInterfaceStyle: ColorSystemTrait {}
    struct LayoutDirection: SystemTrait {}
    struct DisplayScale: SystemTrait {}
    struct HorizontalSizeClass: SystemTrait {}
    struct VerticalSizeClass: SystemTrait {}
    struct PreferredContentSizeCategory: SystemTrait {}
    struct DisplayGamut: ColorSystemTrait {}
    struct AccessibilityContrast: ColorSystemTrait {}
    struct UserInterfaceLevel: ColorSystemTrait {}
    struct LegibilityWeight: SystemTrait {}
    struct ForceTouchCapability: SystemTrait {}
    struct ActiveAppearance: SystemTrait {}
    struct ToolbarItemPresentationSize: SystemTrait {}
    // Changes color appearance, yet is not in `systemTraitsAffectingColorAppearance`.
    struct ListEnvironment: ColorSystemTrait {}
    struct ImageDynamicRange: SystemTrait {}
    struct SceneCaptureState: SystemTrait {}
    struct TypesettingLanguage: SystemTrait {}
    struct ResolvesNaturalAlignmentWithBaseWritingDirection: SystemTrait {}
    struct HDRHeadroomUsageLimit: SystemTrait {}
    struct Vibrancy: ColorSystemTrait {}
    struct UserInterfaceRenderingMode: ColorSystemTrait {}
    struct SelectionIsKey: ColorSystemTrait {}
    struct ArtworkSubtype: SystemTrait {}
}

/// What a mutation closure is handed.
internal struct MutableTraits: UIMutableTraits {
    var values: TraitValues

    var userInterfaceIdiom: UIUserInterfaceIdiom {
        get { values.userInterfaceIdiom }
        set { values.userInterfaceIdiom = newValue }
    }
    var userInterfaceStyle: UIUserInterfaceStyle {
        get { values.userInterfaceStyle }
        set { values.userInterfaceStyle = newValue }
    }
    var layoutDirection: UITraitEnvironmentLayoutDirection {
        get { values.layoutDirection }
        set { values.layoutDirection = newValue }
    }
    var displayScale: CGFloat {
        get { values.displayScale }
        set { values.displayScale = newValue }
    }
    var horizontalSizeClass: UIUserInterfaceSizeClass {
        get { values.horizontalSizeClass }
        set { values.horizontalSizeClass = newValue }
    }
    var verticalSizeClass: UIUserInterfaceSizeClass {
        get { values.verticalSizeClass }
        set { values.verticalSizeClass = newValue }
    }
    var preferredContentSizeCategory: UIContentSizeCategory {
        get { values.preferredContentSizeCategory }
        set { values.preferredContentSizeCategory = newValue }
    }
    var displayGamut: UIDisplayGamut {
        get { values.displayGamut }
        set { values.displayGamut = newValue }
    }
    var accessibilityContrast: UIAccessibilityContrast {
        get { values.accessibilityContrast }
        set { values.accessibilityContrast = newValue }
    }
    var userInterfaceLevel: UIUserInterfaceLevel {
        get { values.userInterfaceLevel }
        set { values.userInterfaceLevel = newValue }
    }
    var legibilityWeight: UILegibilityWeight {
        get { values.legibilityWeight }
        set { values.legibilityWeight = newValue }
    }
    var forceTouchCapability: UIForceTouchCapability {
        get { values.forceTouchCapability }
        set { values.forceTouchCapability = newValue }
    }
    var activeAppearance: UIUserInterfaceActiveAppearance {
        get { values.activeAppearance }
        set { values.activeAppearance = newValue }
    }
    var toolbarItemPresentationSize: UINSToolbarItemPresentationSize {
        get { values.toolbarItemPresentationSize }
        set { values.toolbarItemPresentationSize = newValue }
    }
    var listEnvironment: UIListEnvironment {
        get { values.listEnvironment }
        set { values.listEnvironment = newValue }
    }
    var imageDynamicRange: UIImage.DynamicRange {
        get { values.imageDynamicRange }
        set { values.imageDynamicRange = newValue }
    }
    var sceneCaptureState: UISceneCaptureState {
        get { values.sceneCaptureState }
        set { values.sceneCaptureState = newValue }
    }
    var typesettingLanguage: Locale.Language? {
        get { values.typesettingLanguage }
        set { values.typesettingLanguage = newValue }
    }
    var resolvesNaturalAlignmentWithBaseWritingDirection: Bool {
        get { values.resolvesNaturalAlignmentWithBaseWritingDirection ?? true }
        set { values.resolvesNaturalAlignmentWithBaseWritingDirection = newValue }
    }

    // One subscript satisfies every constrained requirement of the protocol.
    subscript<T: UITraitDefinition>(trait: T.Type) -> T.Value {
        get { values[custom: trait] }
        set { values[custom: trait] = newValue }
    }
}
