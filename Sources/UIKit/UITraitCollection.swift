// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UITraitCollection.md.
internal import NashiRuntime

public typealias UITrait = any UITraitDefinition.Type

public enum UIUserInterfaceSizeClass: Sendable {
    case unspecified
    case compact
    case regular

    public init?(rawValue: Int) { nashiUnimplemented("UIUserInterfaceSizeClass.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIUserInterfaceSizeClass.rawValue") }
}

public enum UIDisplayGamut: Sendable {
    case unspecified
    case SRGB
    case P3

    public init?(rawValue: Int) { nashiUnimplemented("UIDisplayGamut.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIDisplayGamut.rawValue") }
}

public enum UIUserInterfaceIdiom: Sendable {
    case unspecified
    case phone
    case pad
    case tv
    case carPlay
    case mac
    case vision

    public init?(rawValue: Int) { nashiUnimplemented("UIUserInterfaceIdiom.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIUserInterfaceIdiom.rawValue") }
}

public enum UIUserInterfaceLevel: Sendable {
    case unspecified
    case base
    case elevated

    public init?(rawValue: Int) { nashiUnimplemented("UIUserInterfaceLevel.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIUserInterfaceLevel.rawValue") }
}

public enum UITraitEnvironmentLayoutDirection: Sendable {
    case unspecified
    case leftToRight
    case rightToLeft

    public init?(rawValue: Int) { nashiUnimplemented("UITraitEnvironmentLayoutDirection.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITraitEnvironmentLayoutDirection.rawValue") }
}

public enum UIAccessibilityContrast: Sendable {
    case unspecified
    case normal
    case high

    public init?(rawValue: Int) { nashiUnimplemented("UIAccessibilityContrast.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIAccessibilityContrast.rawValue") }
}

public enum UILegibilityWeight: Sendable {
    case unspecified
    case regular
    case bold

    public init?(rawValue: Int) { nashiUnimplemented("UILegibilityWeight.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UILegibilityWeight.rawValue") }
}

public enum UIUserInterfaceActiveAppearance: Sendable {
    case unspecified
    case inactive
    case active

    public init?(rawValue: Int) { nashiUnimplemented("UIUserInterfaceActiveAppearance.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIUserInterfaceActiveAppearance.rawValue") }
}

public enum UINSToolbarItemPresentationSize: Sendable {
    case regular
    case small
    case large
    case unspecified

    public init?(rawValue: Int) { nashiUnimplemented("UINSToolbarItemPresentationSize.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UINSToolbarItemPresentationSize.rawValue") }
}

public enum UIHDRHeadroomUsageLimit: Sendable {
    case active
    case inactive
    case unspecified

    public init?(rawValue: Int) { nashiUnimplemented("UIHDRHeadroomUsageLimit.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIHDRHeadroomUsageLimit.rawValue") }
}

public enum UIForceTouchCapability: Sendable {
    case unknown
    case available
    case unavailable

    public init?(rawValue: Int) { nashiUnimplemented("UIForceTouchCapability.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIForceTouchCapability.rawValue") }
}

public enum UIListEnvironment: Sendable {
    case unspecified
    case `none`
    case plain
    case grouped
    case insetGrouped
    case sidebar
    case sidebarPlain

    public init?(rawValue: Int) { nashiUnimplemented("UIListEnvironment.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIListEnvironment.rawValue") }
}

public enum UISceneCaptureState: Sendable {
    case active
    case inactive
    case unspecified

    public init?(rawValue: Int) { nashiUnimplemented("UISceneCaptureState.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UISceneCaptureState.rawValue") }
}

public protocol UITraitDefinition {
    associatedtype Value

    static var defaultValue: Value { get }
    static var affectsColorAppearance: Bool { get }
    static var identifier: String { get }
    static var name: String { get }
}

extension UITraitDefinition {
    public static var affectsColorAppearance: Bool { nashiUnimplemented("UITraitDefinition.affectsColorAppearance") }
    public static var identifier: String { nashiUnimplemented("UITraitDefinition.identifier") }
    public static var name: String { nashiUnimplemented("UITraitDefinition.name") }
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

extension UITraitCollection {
    public typealias TraitMutations = (inout any UIMutableTraits) -> Void

    public class var current: UITraitCollection {
        get { nashiUnimplemented("UITraitCollection.current") }
        set { nashiUnimplemented("UITraitCollection.current") }
    }
    public static var systemTraitsAffectingColorAppearance: [UITrait] {
        nashiUnimplemented("UITraitCollection.systemTraitsAffectingColorAppearance")
    }
    public static var systemTraitsAffectingImageLookup: [UITrait] {
        nashiUnimplemented("UITraitCollection.systemTraitsAffectingImageLookup")
    }
    public convenience init(mutations: UITraitCollection.TraitMutations) {
        nashiUnimplemented("UITraitCollection.init(mutations:)")
    }
    public func modifyingTraits(_ mutations: UITraitCollection.TraitMutations) -> UITraitCollection {
        nashiUnimplemented("UITraitCollection.modifyingTraits(_:)")
    }
    public func changedTraits(from traitCollection: UITraitCollection?) -> [UITrait] {
        nashiUnimplemented("UITraitCollection.changedTraits(from:)")
    }
    public func hasDifferentColorAppearance(comparedTo traitCollection: UITraitCollection?) -> Bool {
        nashiUnimplemented("UITraitCollection.hasDifferentColorAppearance(comparedTo:)")
    }
    public func performAsCurrent(_ actions: () -> Void) {
        nashiUnimplemented("UITraitCollection.performAsCurrent(_:)")
    }
    public var horizontalSizeClass: UIUserInterfaceSizeClass {
        nashiUnimplemented("UITraitCollection.horizontalSizeClass")
    }
    public var verticalSizeClass: UIUserInterfaceSizeClass {
        nashiUnimplemented("UITraitCollection.verticalSizeClass")
    }
    public var displayScale: CGFloat { nashiUnimplemented("UITraitCollection.displayScale") }
    public var displayGamut: UIDisplayGamut { nashiUnimplemented("UITraitCollection.displayGamut") }
    public var userInterfaceIdiom: UIUserInterfaceIdiom { nashiUnimplemented("UITraitCollection.userInterfaceIdiom") }
    public var userInterfaceLevel: UIUserInterfaceLevel { nashiUnimplemented("UITraitCollection.userInterfaceLevel") }
    public var layoutDirection: UITraitEnvironmentLayoutDirection {
        nashiUnimplemented("UITraitCollection.layoutDirection")
    }
    public var resolvesNaturalAlignmentWithBaseWritingDirection: Bool {
        nashiUnimplemented("UITraitCollection.resolvesNaturalAlignmentWithBaseWritingDirection")
    }
    public var accessibilityContrast: UIAccessibilityContrast {
        nashiUnimplemented("UITraitCollection.accessibilityContrast")
    }
    public var legibilityWeight: UILegibilityWeight { nashiUnimplemented("UITraitCollection.legibilityWeight") }
    public var activeAppearance: UIUserInterfaceActiveAppearance {
        nashiUnimplemented("UITraitCollection.activeAppearance")
    }
    public var toolbarItemPresentationSize: UINSToolbarItemPresentationSize {
        nashiUnimplemented("UITraitCollection.toolbarItemPresentationSize")
    }
    public var hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit {
        nashiUnimplemented("UITraitCollection.hdrHeadroomUsageLimit")
    }
    public var forceTouchCapability: UIForceTouchCapability {
        nashiUnimplemented("UITraitCollection.forceTouchCapability")
    }
    public var listEnvironment: UIListEnvironment { nashiUnimplemented("UITraitCollection.listEnvironment") }
    public var sceneCaptureState: UISceneCaptureState { nashiUnimplemented("UITraitCollection.sceneCaptureState") }
    public var imageDynamicRange: UIImage.DynamicRange { nashiUnimplemented("UITraitCollection.imageDynamicRange") }
    public var typesettingLanguage: Locale.Language? { nashiUnimplemented("UITraitCollection.typesettingLanguage") }
    public var imageConfiguration: UIImage.Configuration {
        nashiUnimplemented("UITraitCollection.imageConfiguration")
    }
    public convenience init(userInterfaceIdiom idiom: UIUserInterfaceIdiom) {
        nashiUnimplemented("UITraitCollection.init(userInterfaceIdiom:)")
    }
    public convenience init(horizontalSizeClass: UIUserInterfaceSizeClass) {
        nashiUnimplemented("UITraitCollection.init(horizontalSizeClass:)")
    }
    public convenience init(verticalSizeClass: UIUserInterfaceSizeClass) {
        nashiUnimplemented("UITraitCollection.init(verticalSizeClass:)")
    }
    public convenience init(accessibilityContrast: UIAccessibilityContrast) {
        nashiUnimplemented("UITraitCollection.init(accessibilityContrast:)")
    }
    public convenience init(userInterfaceLevel: UIUserInterfaceLevel) {
        nashiUnimplemented("UITraitCollection.init(userInterfaceLevel:)")
    }
    public convenience init(legibilityWeight: UILegibilityWeight) {
        nashiUnimplemented("UITraitCollection.init(legibilityWeight:)")
    }
    public convenience init(forceTouchCapability capability: UIForceTouchCapability) {
        nashiUnimplemented("UITraitCollection.init(forceTouchCapability:)")
    }
    public convenience init(displayScale scale: CGFloat) {
        nashiUnimplemented("UITraitCollection.init(displayScale:)")
    }
    public convenience init(displayGamut: UIDisplayGamut) {
        nashiUnimplemented("UITraitCollection.init(displayGamut:)")
    }
    public convenience init(layoutDirection: UITraitEnvironmentLayoutDirection) {
        nashiUnimplemented("UITraitCollection.init(layoutDirection:)")
    }
    public convenience init(activeAppearance userInterfaceActiveAppearance: UIUserInterfaceActiveAppearance) {
        nashiUnimplemented("UITraitCollection.init(activeAppearance:)")
    }
    public convenience init(toolbarItemPresentationSize: UINSToolbarItemPresentationSize) {
        nashiUnimplemented("UITraitCollection.init(toolbarItemPresentationSize:)")
    }
    public convenience init(hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit) {
        nashiUnimplemented("UITraitCollection.init(hdrHeadroomUsageLimit:)")
    }
    public convenience init(imageDynamicRange: UIImage.DynamicRange) {
        nashiUnimplemented("UITraitCollection.init(imageDynamicRange:)")
    }
    public convenience init(listEnvironment: UIListEnvironment) {
        nashiUnimplemented("UITraitCollection.init(listEnvironment:)")
    }
    public convenience init(resolvesNaturalAlignmentWithBaseWritingDirection: Bool) {
        nashiUnimplemented("UITraitCollection.init(resolvesNaturalAlignmentWithBaseWritingDirection:)")
    }
    public convenience init(sceneCaptureState: UISceneCaptureState) {
        nashiUnimplemented("UITraitCollection.init(sceneCaptureState:)")
    }
    public convenience init(typesettingLanguage: Locale.Language?) {
        nashiUnimplemented("UITraitCollection.init(typesettingLanguage:)")
    }
    public convenience init?(coder: NSCoder) { nashiUnimplemented("UITraitCollection.init(coder:)") }
    public func containsTraits(in trait: UITraitCollection?) -> Bool {
        nashiUnimplemented("UITraitCollection.containsTraits(in:)")
    }
    public convenience init(traitsFrom traitCollections: [UITraitCollection]) {
        nashiUnimplemented("UITraitCollection.init(traitsFrom:)")
    }
    public convenience init(traitsFromCollections traitCollections: [UITraitCollection]) {
        nashiUnimplemented("UITraitCollection.init(traitsFromCollections:)")
    }
    public convenience init(HDRHeadroomUsageLimit hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit) {
        nashiUnimplemented("UITraitCollection.init(HDRHeadroomUsageLimit:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Bool {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Int {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Int? {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Double? {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == CGFloat {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Double {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == Double {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == CGFloat {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value == CGFloat? {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public convenience init<T>(_ trait: T.Type, value: T.Value)
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Int {
        nashiUnimplemented("UITraitCollection.init(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == CGFloat {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Double {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Int {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Double {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Double? {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == CGFloat {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Int {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Int? {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == Bool {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection
        where T : UITraitDefinition, T.Value == CGFloat? {
        nashiUnimplemented("UITraitCollection.replacing(_:value:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == CGFloat {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Double? {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Double {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Int {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Bool {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Int {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == CGFloat {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value : RawRepresentable, T.Value.RawValue == Double {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == Int? {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
    public subscript<T>(trait: T.Type) -> T.Value
        where T : UITraitDefinition, T.Value == CGFloat? {
        nashiUnimplemented("UITraitCollection.subscript(_:)")
    }
}
