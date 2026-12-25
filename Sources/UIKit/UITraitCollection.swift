// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UITraitCollection.md.
import Foundation
import NashiUIKitTypes
internal import NashiRuntime

public typealias UITrait = any UITraitDefinition.Type

public typealias UIUserInterfaceStyle = NashiUIKitTypes.UIUserInterfaceStyle
public typealias UIUserInterfaceSizeClass = NashiUIKitTypes.UIUserInterfaceSizeClass
public typealias UIDisplayGamut = NashiUIKitTypes.UIDisplayGamut
public typealias UIUserInterfaceIdiom = NashiUIKitTypes.UIUserInterfaceIdiom
public typealias UIUserInterfaceLevel = NashiUIKitTypes.UIUserInterfaceLevel
public typealias UITraitEnvironmentLayoutDirection = NashiUIKitTypes.UITraitEnvironmentLayoutDirection
public typealias UIAccessibilityContrast = NashiUIKitTypes.UIAccessibilityContrast
public typealias UILegibilityWeight = NashiUIKitTypes.UILegibilityWeight
public typealias UIUserInterfaceActiveAppearance = NashiUIKitTypes.UIUserInterfaceActiveAppearance
public typealias UINSToolbarItemPresentationSize = NashiUIKitTypes.UINSToolbarItemPresentationSize
public typealias UIHDRHeadroomUsageLimit = NashiUIKitTypes.UIHDRHeadroomUsageLimit
public typealias UIForceTouchCapability = NashiUIKitTypes.UIForceTouchCapability
public typealias UIListEnvironment = NashiUIKitTypes.UIListEnvironment
public typealias UISceneCaptureState = NashiUIKitTypes.UISceneCaptureState

public protocol UITraitDefinition {
    associatedtype Value

    static var defaultValue: Value { get }
    static var affectsColorAppearance: Bool { get }
    static var identifier: String { get }
    static var name: String { get }
}

extension UITraitDefinition {
    // The defaults are the oracle's (docs/spec/UIKit/UITraitCollection.md, U15).
    public static var affectsColorAppearance: Bool { false }
    // docs/spec/UIKit/UITraitCollection.md, U15.
    public static var identifier: String { "" }
    public static var name: String { String(describing: Self.self) }
}

public protocol UIMutableTraits {
    var accessibilityContrast: UIAccessibilityContrast { get set }
    var activeAppearance: UIUserInterfaceActiveAppearance { get set }
    var displayGamut: UIDisplayGamut { get set }
    var displayScale: CGFloat { get set }
    var forceTouchCapability: UIForceTouchCapability { get set }
    var horizontalSizeClass: UIUserInterfaceSizeClass { get set }
    var imageDynamicRange: UIImage.DynamicRange { get set }
    var layoutDirection: UITraitEnvironmentLayoutDirection { get set }
    var legibilityWeight: UILegibilityWeight { get set }
    var listEnvironment: UIListEnvironment { get set }
    var preferredContentSizeCategory: UIContentSizeCategory { get set }
    var resolvesNaturalAlignmentWithBaseWritingDirection: Bool { get set }
    var sceneCaptureState: UISceneCaptureState { get set }
    var toolbarItemPresentationSize: UINSToolbarItemPresentationSize { get set }
    var typesettingLanguage: Locale.Language? { get set }
    var userInterfaceIdiom: UIUserInterfaceIdiom { get set }
    var userInterfaceLevel: UIUserInterfaceLevel { get set }
    var userInterfaceStyle: UIUserInterfaceStyle { get set }
    var verticalSizeClass: UIUserInterfaceSizeClass { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value == Bool { get set }
    subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Int { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value == CGFloat? { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value : RawRepresentable { get set }
    subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == CGFloat { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value == Double { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value == Int { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value == Double? { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value == Int? { get set }
    subscript<T>(trait: T.Type) -> T.Value where T : UITraitDefinition, T.Value == CGFloat { get set }
    subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Double { get set }
}

private protocol SharedInstance {}

extension SharedInstance {
    // A class initializer cannot return another object; an initializer of a protocol can.
    init(sharing instance: Self) { self = instance }
}

extension UITraitCollection: SharedInstance {}

@objc(UITraitCollection)
open class UITraitCollection: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    internal let values: TraitValues

    internal init(values: TraitValues) {
        self.values = values
        super.init()
    }

    public override convenience init() { self.init(shared: TraitValues()) }

    /// The one living collection of `values` that the initializers without a closure or a merge give.
    internal convenience init(shared values: TraitValues) {
        if Self.self == UITraitCollection.self {
            self.init(sharing: UITraitCollection.shared(values) as! Self)
        } else {
            self.init(values: values)
        }
    }

    private convenience init<V>(_ path: WritableKeyPath<TraitValues, V>, _ value: V) {
        var values = TraitValues()
        values[keyPath: path] = value
        self.init(shared: values)
    }

    private struct Weak { weak var collection: UITraitCollection? }
    nonisolated(unsafe) private static var instances: [TraitValues: Weak] = [:]
    private static let instancesLock = NSLock()

    private static func shared(_ values: TraitValues) -> UITraitCollection {
        instancesLock.withLock {
            if let collection = instances[values]?.collection { return collection }
            instances = instances.filter { $0.value.collection != nil }
            let collection = UITraitCollection(values: values)
            instances[values] = Weak(collection: collection)
            return collection
        }
    }

    public required init?(coder: NSCoder) {
        var values = TraitValues()
        for field in TraitField.all {
            guard field.decode(coder, &values) else { return nil }
        }
        self.values = values
        super.init()
    }

    // https://developer.apple.com/documentation/foundation/nssecurecoding/supportssecurecoding
    public static var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        // A custom trait's value has no archived form here.
        guard values.custom.isEmpty else { nashiUnimplemented("UITraitCollection.encode(with:) of custom traits") }
        for field in TraitField.all { field.encode(values, coder) }
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UITraitCollection else { return false }
        return other === self || other.values == values
    }

    open override var hash: Int { values.hashValue }

    open override var description: String {
        let traits = TraitField.all.filter { $0.isSpecified(values) }.map { field -> String in
            guard field.trait == SystemTraits.UserInterfaceStyle.self else { return field.trait.name }
            return "UserInterfaceStyle = " + (values.userInterfaceStyle == .dark ? "Dark" : "Light")
        }
        let address = Unmanaged.passUnretained(self).toOpaque()
        return "<UITraitCollection: \(address); " + traits.joined(separator: ", ") + ">"
    }
}

extension UITraitCollection {
    public typealias TraitMutations = (inout any UIMutableTraits) -> Void

    private static let currentKey = "NashiCurrentTraitCollection"

    private static var assigned: UITraitCollection? {
        get { Thread.current.threadDictionary[currentKey] as? UITraitCollection }
        set { Thread.current.threadDictionary[currentKey] = newValue }
    }

    public class var current: UITraitCollection {
        get { UITraitCollection(values: assigned?.values ?? .device) }
        set {
            assigned = UITraitCollection(values: newValue.values.filling(from: .filled))
        }
    }
    public static var systemTraitsAffectingColorAppearance: [UITrait] {
        [SystemTraits.UserInterfaceIdiom.self, SystemTraits.UserInterfaceStyle.self, SystemTraits.DisplayGamut.self,
         SystemTraits.AccessibilityContrast.self, SystemTraits.UserInterfaceLevel.self, SystemTraits.Vibrancy.self,
         SystemTraits.UserInterfaceRenderingMode.self, SystemTraits.SelectionIsKey.self]
    }
    public static var systemTraitsAffectingImageLookup: [UITrait] {
        [SystemTraits.UserInterfaceIdiom.self, SystemTraits.UserInterfaceStyle.self, SystemTraits.LayoutDirection.self,
         SystemTraits.DisplayScale.self, SystemTraits.HorizontalSizeClass.self, SystemTraits.VerticalSizeClass.self,
         SystemTraits.PreferredContentSizeCategory.self, SystemTraits.DisplayGamut.self,
         SystemTraits.AccessibilityContrast.self, SystemTraits.LegibilityWeight.self, SystemTraits.ArtworkSubtype.self]
    }
    public convenience init(mutations: UITraitCollection.TraitMutations) { self.init(values: Self.mutated(TraitValues(), mutations)) }
    public func modifyingTraits(_ mutations: UITraitCollection.TraitMutations) -> UITraitCollection { UITraitCollection(values: Self.mutated(values, mutations)) }
    public func changedTraits(from traitCollection: UITraitCollection?) -> [UITrait] { values.changedTraits(from: traitCollection?.values ?? TraitValues()) }
    public func hasDifferentColorAppearance(comparedTo traitCollection: UITraitCollection?) -> Bool {
        guard let other = traitCollection?.values else { return true }
        return values.changedTraits(from: other).contains { $0.affectsColorAppearance }
    }
    public func performAsCurrent(_ actions: () -> Void) {
        let previous = Self.assigned
        Self.current = self
        defer { Self.assigned = previous }
        actions()
    }
    public var userInterfaceStyle: UIUserInterfaceStyle { values.userInterfaceStyle }
    public var preferredContentSizeCategory: UIContentSizeCategory { values.preferredContentSizeCategory }
    public var horizontalSizeClass: UIUserInterfaceSizeClass { values.horizontalSizeClass }
    public var verticalSizeClass: UIUserInterfaceSizeClass { values.verticalSizeClass }
    public var displayScale: CGFloat { values.displayScale }
    public var displayGamut: UIDisplayGamut { values.displayGamut }
    public var userInterfaceIdiom: UIUserInterfaceIdiom { values.userInterfaceIdiom }
    public var userInterfaceLevel: UIUserInterfaceLevel { values.userInterfaceLevel }
    public var layoutDirection: UITraitEnvironmentLayoutDirection { values.layoutDirection }
    public var resolvesNaturalAlignmentWithBaseWritingDirection: Bool { values.resolvesNaturalAlignmentWithBaseWritingDirection ?? true }
    public var accessibilityContrast: UIAccessibilityContrast { values.accessibilityContrast }
    public var legibilityWeight: UILegibilityWeight { values.legibilityWeight }
    public var activeAppearance: UIUserInterfaceActiveAppearance { values.activeAppearance }
    public var toolbarItemPresentationSize: UINSToolbarItemPresentationSize { values.toolbarItemPresentationSize }
    public var hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit { values.hdrHeadroomUsageLimit }
    public var forceTouchCapability: UIForceTouchCapability { values.forceTouchCapability }
    public var listEnvironment: UIListEnvironment { values.listEnvironment }
    public var sceneCaptureState: UISceneCaptureState { values.sceneCaptureState }
    public var imageDynamicRange: UIImage.DynamicRange { values.imageDynamicRange }
    public var typesettingLanguage: Locale.Language? { values.typesettingLanguage }
    public var imageConfiguration: UIImage.Configuration { UIImage.Configuration(traitCollection: self) }
    public convenience init(userInterfaceIdiom idiom: UIUserInterfaceIdiom) { self.init(\.userInterfaceIdiom, idiom) }
    public convenience init(horizontalSizeClass: UIUserInterfaceSizeClass) { self.init(\.horizontalSizeClass, horizontalSizeClass) }
    public convenience init(verticalSizeClass: UIUserInterfaceSizeClass) { self.init(\.verticalSizeClass, verticalSizeClass) }
    public convenience init(accessibilityContrast: UIAccessibilityContrast) { self.init(\.accessibilityContrast, accessibilityContrast) }
    public convenience init(userInterfaceLevel: UIUserInterfaceLevel) { self.init(\.userInterfaceLevel, userInterfaceLevel) }
    public convenience init(legibilityWeight: UILegibilityWeight) { self.init(\.legibilityWeight, legibilityWeight) }
    public convenience init(forceTouchCapability capability: UIForceTouchCapability) { self.init(\.forceTouchCapability, capability) }
    public convenience init(userInterfaceStyle: UIUserInterfaceStyle) {
        self.init(\.userInterfaceStyle, userInterfaceStyle)
    }
    public convenience init(preferredContentSizeCategory: UIContentSizeCategory) {
        let known = UIContentSizeCategory.sized.contains(preferredContentSizeCategory)
        self.init(\.preferredContentSizeCategory, known ? preferredContentSizeCategory : .unspecified)
    }
    public convenience init(displayScale scale: CGFloat) { self.init(\.displayScale, scale) }
    public convenience init(displayGamut: UIDisplayGamut) { self.init(\.displayGamut, displayGamut) }
    public convenience init(layoutDirection: UITraitEnvironmentLayoutDirection) { self.init(\.layoutDirection, layoutDirection) }
    public convenience init(activeAppearance userInterfaceActiveAppearance: UIUserInterfaceActiveAppearance) { self.init(\.activeAppearance, userInterfaceActiveAppearance) }
    public convenience init(toolbarItemPresentationSize: UINSToolbarItemPresentationSize) { self.init(\.toolbarItemPresentationSize, toolbarItemPresentationSize) }
    public convenience init(hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit) { self.init(\.hdrHeadroomUsageLimit, hdrHeadroomUsageLimit) }
    public convenience init(imageDynamicRange: UIImage.DynamicRange) { self.init(\.imageDynamicRange, imageDynamicRange) }
    public convenience init(listEnvironment: UIListEnvironment) { self.init(\.listEnvironment, listEnvironment) }
    public convenience init(resolvesNaturalAlignmentWithBaseWritingDirection: Bool) {
        self.init(\.resolvesNaturalAlignmentWithBaseWritingDirection, resolvesNaturalAlignmentWithBaseWritingDirection)
    }
    public convenience init(sceneCaptureState: UISceneCaptureState) { self.init(\.sceneCaptureState, sceneCaptureState) }
    public convenience init(typesettingLanguage: Locale.Language?) { self.init(\.typesettingLanguage, typesettingLanguage) }
    public func containsTraits(in trait: UITraitCollection?) -> Bool {
        guard let other = trait?.values else { return true }
        return TraitField.all.allSatisfy { !$0.isSpecified(other) || $0.equal(values, other) }
    }
    public convenience init(traitsFrom traitCollections: [UITraitCollection]) {
        if traitCollections.count == 1, Self.self == UITraitCollection.self {
            self.init(sharing: traitCollections[0] as! Self)
            return
        }
        var values = traitCollections.first?.values ?? TraitValues()
        for collection in traitCollections.dropFirst() { values.merge(collection.values) }
        if traitCollections.isEmpty { self.init(shared: values) } else { self.init(values: values) }
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Bool {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Int {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Int? {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Double? {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == CGFloat {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Double {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Double {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == CGFloat {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == CGFloat? {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Int {
        var values = TraitValues()
        values[custom: trait] = value
        self.init(values: values)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == CGFloat {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Double {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Int {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Double {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Double? {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == CGFloat {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Int {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Int? {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Bool {
        replacingCustom(trait, value)
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == CGFloat? {
        replacingCustom(trait, value)
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == CGFloat {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Double? {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Double {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Int {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Bool {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Int {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == CGFloat {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Double {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Int? {
        values[custom: trait]
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == CGFloat? {
        values[custom: trait]
    }

    private static func mutated(_ values: TraitValues, _ mutations: TraitMutations) -> TraitValues {
        var traits: any UIMutableTraits = MutableTraits(values: values)
        mutations(&traits)
        // The protocol is public: a closure can put its own conformance in place of what it was handed.
        guard let result = traits as? MutableTraits else {
            nashiUnimplemented("UITraitCollection mutations that replace the traits")
        }
        return result.values
    }

    private func replacingCustom<T: UITraitDefinition>(_ trait: T.Type, _ value: T.Value) -> UITraitCollection {
        var replaced = values
        replaced[custom: trait] = value
        return UITraitCollection(values: replaced)
    }
}

/// The traits written on a view or a view controller. Only the interface level is declared
/// (docs/spec/UIKit/ElevatedLevel.md, U5).
public struct UITraitOverrides {
    internal var level: UIUserInterfaceLevel?

    public var userInterfaceLevel: UIUserInterfaceLevel {
        get {
            guard let level else { nashiUnimplemented("UITraitOverrides.userInterfaceLevel") }
            return level
        }
        set {
            guard newValue != .unspecified else { nashiUnimplemented("UITraitOverrides.userInterfaceLevel") }
            level = newValue
        }
    }
}
