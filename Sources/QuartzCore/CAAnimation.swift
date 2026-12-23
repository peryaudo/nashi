// SPDX-License-Identifier: Apache-2.0

// The animation objects of Core Animation: docs/spec/QuartzCore/AnimationObjects.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

public struct CAMediaTimingFillMode: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static var removed: CAMediaTimingFillMode { .init(rawValue: "removed") }
    public static var forwards: CAMediaTimingFillMode { .init(rawValue: "forwards") }
    public static var backwards: CAMediaTimingFillMode { .init(rawValue: "backwards") }
    public static var both: CAMediaTimingFillMode { .init(rawValue: "both") }
}

public protocol CAMediaTiming {
    var beginTime: CFTimeInterval { get set }
    var timeOffset: CFTimeInterval { get set }
    var repeatCount: Float { get set }
    var repeatDuration: CFTimeInterval { get set }
    var duration: CFTimeInterval { get set }
    var speed: Float { get set }
    var autoreverses: Bool { get set }
    var fillMode: CAMediaTimingFillMode { get set }
}

@objc public protocol CAAction {
    func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?)
}

@objc public protocol CAAnimationDelegate: NSObjectProtocol {
    @objc optional func animationDidStart(_ anim: CAAnimation)
    @objc optional func animationDidStop(_ anim: CAAnimation, finished flag: Bool)
}

public struct CAFrameRateRange: Equatable, Sendable, BitwiseCopyable {
    public var minimum: Float
    public var maximum: Float
    // Zero stands for no preference, so a range that states 0 equals one that states none.
    private var preference: Float
    public var preferred: Float? {
        get { preference == 0 ? nil : preference }
        set { preference = newValue ?? 0 }
    }

    public init() { self.init(minimum: 0, maximum: 0) }
    public init(minimum: Float, maximum: Float, preferred: Float? = nil) {
        self.minimum = minimum
        self.maximum = maximum
        preference = preferred ?? 0
    }

    public static var `default`: CAFrameRateRange { CAFrameRateRange() }
}

private let frameRateRangeEncoding = "{CAFrameRateRange=fff}"

// The number a stored or default value stands for; nil for anything else.
private func number(_ value: Any?) -> Double? {
    switch value {
    case let value as Bool: return value ? 1 : 0
    case let value as Float: return Double(value)
    case let value as Double: return value
    case let value as CGFloat: return Double(value)
    case let value as Int: return Double(value)
    case let value as NSNumber: return value.doubleValue
    default: return nil
    }
}

// What a key holds after nil was written to it: no value, and not the default either.
private struct NoValue {}

@objc(CAAnimation)
open class CAAnimation: NSObject, NSSecureCoding, NSCopying, CAMediaTiming, CAAction {
    // The values set so far, by the key that names them. A property with no value here
    // answers its class's default, and nil or zero without one.
    private var storage: [String: Any] = [:]

    // A convenience initializer, so that `init()` stays the inherited one.
    public required convenience init?(coder: NSCoder) { nashiUnimplemented("CAAnimation.init(coder:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("CAAnimation.encode(with:)") }
    // https://developer.apple.com/documentation/foundation/nssecurecoding/supportssecurecoding
    open class var supportsSecureCoding: Bool { true }

    open func copy(with zone: NSZone? = nil) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! CAAnimation
        copy.storage = storage
        return copy
    }

    open class func defaultValue(forKey key: String) -> Any? { classDefault(key) }
    // What each class states of its own, apart from what an app's subclass overrides.
    class func classDefault(_ key: String) -> Any? {
        switch key {
        case "removedOnCompletion": return NSNumber(value: true)
        case "speed": return NSNumber(value: Float(1))
        case "fillMode": return CAMediaTimingFillMode.removed.rawValue
        default: return nil
        }
    }

    open func shouldArchiveValue(forKey key: String) -> Bool { storage[key] != nil }
    open func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?) {
        nashiUnimplemented("CAAnimation.run(forKey:object:arguments:)")
    }

    // What Foundation's key-value coding asks of an object that holds keys it has no property for.
    @objc(nashiValueForUndefinedKey:) private func keyedValue(_ key: String) -> Any? { storage[key] }
    @objc(nashiSetValue:forUndefinedKey:) private func setKeyedValue(_ value: Any?, _ key: String) {
        storage[key] = value
    }
    // Nil for a scalar property writes zero.
    @objc(nashiSetNilValueForKey:) private func setKeyedZero(_ key: String) {
        setValue(NSNumber(value: 0), forKey: key)
    }

    fileprivate func object(_ key: String) -> Any? {
        guard let value = storage[key] else { return type(of: self).defaultValue(forKey: key) }
        return value is NoValue ? nil : value
    }
    // A cast of no value to Any would give an Any holding nil, so `object` serves those.
    fileprivate func stored<T>(_ key: String) -> T? { object(key) as? T }
    fileprivate func storedNumber(_ key: String) -> Double { number(object(key)) ?? 0 }
    fileprivate func store(_ value: Any?, _ key: String) { storage[key] = value }
    fileprivate func storeString(_ value: String?, _ key: String) { storage[key] = value ?? NoValue() as Any }

    @objc open var beginTime: CFTimeInterval {
        get { storedNumber("beginTime") }
        set { store(newValue, "beginTime") }
    }
    @objc open var timeOffset: CFTimeInterval {
        get { storedNumber("timeOffset") }
        set { store(newValue, "timeOffset") }
    }
    @objc open var repeatCount: Float {
        get { Float(storedNumber("repeatCount")) }
        set { store(newValue, "repeatCount") }
    }
    @objc open var repeatDuration: CFTimeInterval {
        get { storedNumber("repeatDuration") }
        set { store(newValue, "repeatDuration") }
    }
    @objc open var duration: CFTimeInterval {
        get { storedNumber("duration") }
        set { store(newValue, "duration") }
    }
    @objc open var speed: Float {
        get { Float(storedNumber("speed")) }
        set { store(newValue, "speed") }
    }
    @objc open var autoreverses: Bool {
        get { storedNumber("autoreverses") != 0 }
        set { store(newValue, "autoreverses") }
    }
    open var fillMode: CAMediaTimingFillMode {
        get { CAMediaTimingFillMode(rawValue: stored("fillMode") ?? "") }
        set { store(newValue.rawValue, "fillMode") }
    }
    @objc(fillMode) private func keyedFillMode() -> String? { stored("fillMode") }
    @objc(setFillMode:) private func setKeyedFillMode(_ value: String?) { storeString(value, "fillMode") }

    @objc open var timingFunction: CAMediaTimingFunction? {
        get { stored("timingFunction") }
        set { store(newValue, "timingFunction") }
    }
    @objc open var delegate: (any CAAnimationDelegate)? {
        get { stored("delegate") }
        set { store(newValue, "delegate") }
    }
    @objc open var isRemovedOnCompletion: Bool {
        @objc(isRemovedOnCompletion) get { storedNumber("removedOnCompletion") != 0 }
        @objc(setRemovedOnCompletion:) set { store(newValue, "removedOnCompletion") }
    }
    open var preferredFrameRateRange: CAFrameRateRange {
        get { stored("preferredFrameRateRange") ?? .default }
        set {
            precondition(!(newValue.maximum < newValue.minimum), "Invalid frame rate range")
            store(newValue, "preferredFrameRateRange")
        }
    }
    @objc(preferredFrameRateRange) private func keyedFrameRateRange() -> NSValue {
        let range = preferredFrameRateRange
        var fields = (range.minimum, range.maximum, range.preferred ?? 0)
        return NSValue(bytes: &fields, objCType: frameRateRangeEncoding)
    }
    @objc(setPreferredFrameRateRange:) private func setKeyedFrameRateRange(_ value: NSValue?) {
        guard let value, String(cString: value.objCType) == frameRateRangeEncoding else {
            nashiUnimplemented("CAAnimation.setValue(_:forKey:)")
        }
        var fields: (Float, Float, Float) = (0, 0, 0)
        value.getValue(&fields, size: MemoryLayout.size(ofValue: fields))
        preferredFrameRateRange = CAFrameRateRange(minimum: fields.0, maximum: fields.1, preferred: fields.2)
    }
}

public struct CAValueFunctionName: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static var rotateX: CAValueFunctionName { .init(rawValue: "rotateX") }
    public static var rotateY: CAValueFunctionName { .init(rawValue: "rotateY") }
    public static var rotateZ: CAValueFunctionName { .init(rawValue: "rotateZ") }
    public static var scale: CAValueFunctionName { .init(rawValue: "scale") }
    public static var scaleX: CAValueFunctionName { .init(rawValue: "scaleX") }
    public static var scaleY: CAValueFunctionName { .init(rawValue: "scaleY") }
    public static var scaleZ: CAValueFunctionName { .init(rawValue: "scaleZ") }
    public static var translate: CAValueFunctionName { .init(rawValue: "translate") }
    public static var translateX: CAValueFunctionName { .init(rawValue: "translateX") }
    public static var translateY: CAValueFunctionName { .init(rawValue: "translateY") }
    public static var translateZ: CAValueFunctionName { .init(rawValue: "translateZ") }
}

@objc(CAValueFunction)
open class CAValueFunction: NSObject, NSSecureCoding, SharedByName {
    private let functionName: String

    private init(function: CAValueFunctionName) {
        functionName = function.rawValue
        super.init()
    }

    nonisolated(unsafe) private static let instances: [CAValueFunctionName: CAValueFunction] = Dictionary(
        uniqueKeysWithValues: [
            CAValueFunctionName.rotateX, .rotateY, .rotateZ, .scale, .scaleX, .scaleY, .scaleZ,
            .translate, .translateX, .translateY, .translateZ,
        ].map { ($0, CAValueFunction(function: $0)) })

    public convenience init?(name: CAValueFunctionName) {
        guard let instance = Self.instances[name] else { return nil }
        self.init(shared: instance)
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("CAValueFunction.init(coder:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("CAValueFunction.encode(with:)") }
    // https://developer.apple.com/documentation/foundation/nssecurecoding/supportssecurecoding
    open class var supportsSecureCoding: Bool { true }

    open var name: CAValueFunctionName { CAValueFunctionName(rawValue: functionName) }
}

@objc(CAPropertyAnimation)
open class CAPropertyAnimation: CAAnimation {
    public convenience init(keyPath path: String?) {
        self.init()
        keyPath = path
    }

    @objc open var keyPath: String? {
        get { stored("keyPath") }
        set { store(newValue, "keyPath") }
    }
    @objc open var isAdditive: Bool {
        @objc(isAdditive) get { storedNumber("additive") != 0 }
        @objc(setAdditive:) set { store(newValue, "additive") }
    }
    @objc open var isCumulative: Bool {
        @objc(isCumulative) get { storedNumber("cumulative") != 0 }
        @objc(setCumulative:) set { store(newValue, "cumulative") }
    }
    @objc open var valueFunction: CAValueFunction? {
        get { stored("valueFunction") }
        set { store(newValue, "valueFunction") }
    }
}

@objc(CABasicAnimation)
open class CABasicAnimation: CAPropertyAnimation {
    @objc open var fromValue: Any? {
        get { object("fromValue") }
        set { store(newValue, "fromValue") }
    }
    @objc open var toValue: Any? {
        get { object("toValue") }
        set { store(newValue, "toValue") }
    }
    @objc open var byValue: Any? {
        get { object("byValue") }
        set { store(newValue, "byValue") }
    }
}

public struct CAAnimationCalculationMode: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static var linear: CAAnimationCalculationMode { .init(rawValue: "linear") }
    public static var discrete: CAAnimationCalculationMode { .init(rawValue: "discrete") }
    public static var paced: CAAnimationCalculationMode { .init(rawValue: "paced") }
    public static var cubic: CAAnimationCalculationMode { .init(rawValue: "cubic") }
    public static var cubicPaced: CAAnimationCalculationMode { .init(rawValue: "cubicPaced") }
}

public struct CAAnimationRotationMode: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static var rotateAuto: CAAnimationRotationMode { .init(rawValue: "auto") }
    public static var rotateAutoReverse: CAAnimationRotationMode { .init(rawValue: "autoReverse") }
}

@objc(CAKeyframeAnimation)
open class CAKeyframeAnimation: CAPropertyAnimation {
    override class func classDefault(_ key: String) -> Any? {
        key == "calculationMode" ? CAAnimationCalculationMode.linear.rawValue : super.classDefault(key)
    }

    @objc open var values: [Any]? {
        get { stored("values") }
        set { store(newValue, "values") }
    }
    open var path: CGPath? {
        get { stored("path") }
        set { store(newValue, "path") }
    }
    @objc(path) private func keyedPath() -> Any? { path }
    @objc(setPath:) private func setKeyedPath(_ value: Any?) { store(value, "path") }

    @objc open var keyTimes: [NSNumber]? {
        get { stored("keyTimes") }
        set { store(newValue, "keyTimes") }
    }
    @objc open var timingFunctions: [CAMediaTimingFunction]? {
        get { stored("timingFunctions") }
        set { store(newValue, "timingFunctions") }
    }
    open var calculationMode: CAAnimationCalculationMode {
        get { CAAnimationCalculationMode(rawValue: stored("calculationMode") ?? "") }
        set { store(newValue.rawValue, "calculationMode") }
    }
    @objc(calculationMode) private func keyedCalculationMode() -> String? { stored("calculationMode") }
    @objc(setCalculationMode:) private func setKeyedCalculationMode(_ value: String?) {
        storeString(value, "calculationMode")
    }
    open var rotationMode: CAAnimationRotationMode? {
        get { (stored("rotationMode") as String?).map(CAAnimationRotationMode.init(rawValue:)) }
        set { store(newValue?.rawValue, "rotationMode") }
    }
    @objc(rotationMode) private func keyedRotationMode() -> String? { rotationMode?.rawValue }
    @objc(setRotationMode:) private func setKeyedRotationMode(_ value: String?) { store(value, "rotationMode") }

    @objc open var tensionValues: [NSNumber]? {
        get { stored("tensionValues") }
        set { store(newValue, "tensionValues") }
    }
    @objc open var continuityValues: [NSNumber]? {
        get { stored("continuityValues") }
        set { store(newValue, "continuityValues") }
    }
    @objc open var biasValues: [NSNumber]? {
        get { stored("biasValues") }
        set { store(newValue, "biasValues") }
    }
}

@objc(CASpringAnimation)
open class CASpringAnimation: CABasicAnimation {
    override class func classDefault(_ key: String) -> Any? {
        switch key {
        case "mass": return NSNumber(value: 1.0)
        case "stiffness": return NSNumber(value: 100.0)
        case "damping": return NSNumber(value: 10.0)
        case "allowsOverdamping": return NSNumber(value: false)
        default: return super.classDefault(key)
        }
    }

    public convenience init(perceptualDuration: CFTimeInterval, bounce: CGFloat) {
        self.init()
        guard !perceptualDuration.isNaN else {
            nashiUnimplemented("CASpringAnimation.init(perceptualDuration:bounce:)")
        }
        // The stiffness takes a negative duration as 0; the damping takes it as given.
        let frequency = 2 * Double.pi / max(perceptualDuration, 0)
        let bounce = Double(bounce)
        allowsOverdamping = true
        stiffness = CGFloat(frequency * frequency)
        // A damping the setter refuses, as a bounce above 1 gives, leaves the default.
        // A NaN bounce gives a NaN damping, which the setter takes.
        damping = CGFloat(bounce < 0
            ? 4 * Double.pi / (perceptualDuration * (1 + bounce))
            : (1 - bounce) * 4 * Double.pi / perceptualDuration)
        duration = settlingDuration
    }

    // The setters of the three parameters return to the default when offered a value out of range.
    @objc open var mass: CGFloat {
        get { CGFloat(storedNumber("mass")) }
        set { store(newValue <= 0 ? nil : newValue, "mass") }
    }
    @objc open var stiffness: CGFloat {
        get { CGFloat(storedNumber("stiffness")) }
        set { store(newValue <= 0 ? nil : newValue, "stiffness") }
    }
    @objc open var damping: CGFloat {
        get { CGFloat(storedNumber("damping")) }
        set { store(newValue < 0 ? nil : newValue, "damping") }
    }
    @objc open var initialVelocity: CGFloat {
        get { CGFloat(storedNumber("initialVelocity")) }
        set { store(newValue, "initialVelocity") }
    }
    @objc open var settlingDuration: CFTimeInterval {
        let rate = abs(Double(speed))
        guard !rate.isNaN else { nashiUnimplemented("CASpringAnimation.settlingDuration") }
        let atSpeedOne = nashiSettlingDuration(
            mass: Double(mass), stiffness: Double(stiffness), damping: Double(damping),
            initialVelocity: Double(initialVelocity), allowsOverdamping: allowsOverdamping)
        return atSpeedOne == 0 ? 0 : min(atSpeedOne / rate, Double(Float.greatestFiniteMagnitude))
    }
    @objc open var allowsOverdamping: Bool {
        get { storedNumber("allowsOverdamping") != 0 }
        set { store(newValue, "allowsOverdamping") }
    }
    @objc open var perceptualDuration: CFTimeInterval {
        2 * Double.pi * (Double(mass) / Double(stiffness)).squareRoot()
    }
    @objc open var bounce: CGFloat {
        let ratio = Double(damping) / (2 * (Double(stiffness) * Double(mass)).squareRoot())
        return CGFloat(ratio <= 1 ? 1 - ratio : 1 / ratio - 1)
    }
}

@objc(CAAnimationGroup)
open class CAAnimationGroup: CAAnimation {
    @objc open var animations: [CAAnimation]? {
        get { stored("animations") }
        set { store(newValue, "animations") }
    }
}

public struct CATransitionType: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static var fade: CATransitionType { .init(rawValue: "fade") }
    public static var moveIn: CATransitionType { .init(rawValue: "moveIn") }
    public static var push: CATransitionType { .init(rawValue: "push") }
    public static var reveal: CATransitionType { .init(rawValue: "reveal") }
}

public struct CATransitionSubtype: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static var fromRight: CATransitionSubtype { .init(rawValue: "fromRight") }
    public static var fromLeft: CATransitionSubtype { .init(rawValue: "fromLeft") }
    public static var fromTop: CATransitionSubtype { .init(rawValue: "fromTop") }
    public static var fromBottom: CATransitionSubtype { .init(rawValue: "fromBottom") }
}

@objc(CATransition)
open class CATransition: CAAnimation {
    override class func classDefault(_ key: String) -> Any? {
        switch key {
        case "type": return CATransitionType.fade.rawValue
        case "endProgress": return NSNumber(value: Float(1))
        default: return super.classDefault(key)
        }
    }

    open var type: CATransitionType {
        get { CATransitionType(rawValue: stored("type") ?? "") }
        set { store(newValue.rawValue, "type") }
    }
    @objc(type) private func keyedType() -> String? { stored("type") }
    @objc(setType:) private func setKeyedType(_ value: String?) { storeString(value, "type") }

    open var subtype: CATransitionSubtype? {
        get { (stored("subtype") as String?).map(CATransitionSubtype.init(rawValue:)) }
        set { store(newValue?.rawValue, "subtype") }
    }
    @objc(subtype) private func keyedSubtype() -> String? { subtype?.rawValue }
    @objc(setSubtype:) private func setKeyedSubtype(_ value: String?) { store(value, "subtype") }

    @objc open var startProgress: Float {
        get { Float(storedNumber("startProgress")) }
        set { store(newValue, "startProgress") }
    }
    @objc open var endProgress: Float {
        get { Float(storedNumber("endProgress")) }
        set { store(newValue, "endProgress") }
    }
}

// A matrix that becomes an object is an NSValue
// (https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/Key-ValueCodingExtensions/Key-ValueCodingExtensions.html).
private let transformEncoding = "{CATransform3D=dddddddddddddddd}"

extension CATransform3D: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSValue {
        withUnsafeBytes(of: self) { NSValue(bytes: $0.baseAddress!, objCType: transformEncoding) }
    }
    public static func _forceBridgeFromObjectiveC(_ source: NSValue, result: inout CATransform3D?) {
        result = _unconditionallyBridgeFromObjectiveC(source)
    }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSValue, result: inout CATransform3D?) -> Bool {
        guard String(cString: source.objCType) == transformEncoding else { return false }
        var item = CATransform3D()
        withUnsafeMutableBytes(of: &item) { source.getValue($0.baseAddress!, size: $0.count) }
        result = item
        return true
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSValue?) -> CATransform3D {
        var result: CATransform3D?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            fatalError("CATransform3D: the object must be an NSValue holding a CATransform3D")
        }
        return result
    }
}
