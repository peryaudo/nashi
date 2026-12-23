// SPDX-License-Identifier: Apache-2.0

// The animation objects of Core Animation: docs/spec/QuartzCore/AnimationObjects.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

public struct CAMediaTimingFillMode: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { nashiUnimplemented("CAMediaTimingFillMode.init(rawValue:)") }

    public static var removed: CAMediaTimingFillMode { nashiUnimplemented("CAMediaTimingFillMode.removed") }
    public static var forwards: CAMediaTimingFillMode { nashiUnimplemented("CAMediaTimingFillMode.forwards") }
    public static var backwards: CAMediaTimingFillMode { nashiUnimplemented("CAMediaTimingFillMode.backwards") }
    public static var both: CAMediaTimingFillMode { nashiUnimplemented("CAMediaTimingFillMode.both") }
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
    public var preferred: Float? {
        get { nashiUnimplemented("CAFrameRateRange.preferred") }
        set { nashiUnimplemented("CAFrameRateRange.preferred") }
    }

    public init() { nashiUnimplemented("CAFrameRateRange.init()") }
    public init(minimum: Float, maximum: Float, preferred: Float? = nil) {
        nashiUnimplemented("CAFrameRateRange.init(minimum:maximum:preferred:)")
    }

    public static var `default`: CAFrameRateRange { nashiUnimplemented("CAFrameRateRange.default") }
}

@objc(CAAnimation)
open class CAAnimation: NSObject, NSSecureCoding, NSCopying, CAMediaTiming, CAAction {
    public override init() { super.init() }
    public required init?(coder: NSCoder) { nashiUnimplemented("CAAnimation.init(coder:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("CAAnimation.encode(with:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("CAAnimation.supportsSecureCoding") }
    open func copy(with zone: NSZone? = nil) -> Any { nashiUnimplemented("CAAnimation.copy(with:)") }

    open class func defaultValue(forKey key: String) -> Any? { nashiUnimplemented("CAAnimation.defaultValue(forKey:)") }
    open func shouldArchiveValue(forKey key: String) -> Bool { nashiUnimplemented("CAAnimation.shouldArchiveValue(forKey:)") }
    open func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?) {
        nashiUnimplemented("CAAnimation.run(forKey:object:arguments:)")
    }

    open var beginTime: CFTimeInterval {
        get { nashiUnimplemented("CAAnimation.beginTime") }
        set { nashiUnimplemented("CAAnimation.beginTime") }
    }
    open var timeOffset: CFTimeInterval {
        get { nashiUnimplemented("CAAnimation.timeOffset") }
        set { nashiUnimplemented("CAAnimation.timeOffset") }
    }
    open var repeatCount: Float {
        get { nashiUnimplemented("CAAnimation.repeatCount") }
        set { nashiUnimplemented("CAAnimation.repeatCount") }
    }
    open var repeatDuration: CFTimeInterval {
        get { nashiUnimplemented("CAAnimation.repeatDuration") }
        set { nashiUnimplemented("CAAnimation.repeatDuration") }
    }
    open var duration: CFTimeInterval {
        get { nashiUnimplemented("CAAnimation.duration") }
        set { nashiUnimplemented("CAAnimation.duration") }
    }
    open var speed: Float {
        get { nashiUnimplemented("CAAnimation.speed") }
        set { nashiUnimplemented("CAAnimation.speed") }
    }
    open var autoreverses: Bool {
        get { nashiUnimplemented("CAAnimation.autoreverses") }
        set { nashiUnimplemented("CAAnimation.autoreverses") }
    }
    open var fillMode: CAMediaTimingFillMode {
        get { nashiUnimplemented("CAAnimation.fillMode") }
        set { nashiUnimplemented("CAAnimation.fillMode") }
    }
    open var timingFunction: CAMediaTimingFunction? {
        get { nashiUnimplemented("CAAnimation.timingFunction") }
        set { nashiUnimplemented("CAAnimation.timingFunction") }
    }
    open var delegate: (any CAAnimationDelegate)? {
        get { nashiUnimplemented("CAAnimation.delegate") }
        set { nashiUnimplemented("CAAnimation.delegate") }
    }
    open var isRemovedOnCompletion: Bool {
        get { nashiUnimplemented("CAAnimation.isRemovedOnCompletion") }
        set { nashiUnimplemented("CAAnimation.isRemovedOnCompletion") }
    }
    open var preferredFrameRateRange: CAFrameRateRange {
        get { nashiUnimplemented("CAAnimation.preferredFrameRateRange") }
        set { nashiUnimplemented("CAAnimation.preferredFrameRateRange") }
    }
}

public struct CAValueFunctionName: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { nashiUnimplemented("CAValueFunctionName.init(rawValue:)") }

    public static var rotateX: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.rotateX") }
    public static var rotateY: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.rotateY") }
    public static var rotateZ: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.rotateZ") }
    public static var scale: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.scale") }
    public static var scaleX: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.scaleX") }
    public static var scaleY: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.scaleY") }
    public static var scaleZ: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.scaleZ") }
    public static var translate: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.translate") }
    public static var translateX: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.translateX") }
    public static var translateY: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.translateY") }
    public static var translateZ: CAValueFunctionName { nashiUnimplemented("CAValueFunctionName.translateZ") }
}

@objc(CAValueFunction)
open class CAValueFunction: NSObject, NSSecureCoding {
    public convenience init?(name: CAValueFunctionName) { nashiUnimplemented("CAValueFunction.init(name:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("CAValueFunction.init(coder:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("CAValueFunction.encode(with:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("CAValueFunction.supportsSecureCoding") }

    open var name: CAValueFunctionName { nashiUnimplemented("CAValueFunction.name") }
}

@objc(CAPropertyAnimation)
open class CAPropertyAnimation: CAAnimation, @unchecked Sendable {
    public convenience init(keyPath path: String?) { nashiUnimplemented("CAPropertyAnimation.init(keyPath:)") }

    open var keyPath: String? {
        get { nashiUnimplemented("CAPropertyAnimation.keyPath") }
        set { nashiUnimplemented("CAPropertyAnimation.keyPath") }
    }
    open var isAdditive: Bool {
        get { nashiUnimplemented("CAPropertyAnimation.isAdditive") }
        set { nashiUnimplemented("CAPropertyAnimation.isAdditive") }
    }
    open var isCumulative: Bool {
        get { nashiUnimplemented("CAPropertyAnimation.isCumulative") }
        set { nashiUnimplemented("CAPropertyAnimation.isCumulative") }
    }
    open var valueFunction: CAValueFunction? {
        get { nashiUnimplemented("CAPropertyAnimation.valueFunction") }
        set { nashiUnimplemented("CAPropertyAnimation.valueFunction") }
    }
}

@objc(CABasicAnimation)
open class CABasicAnimation: CAPropertyAnimation, @unchecked Sendable {
    open var fromValue: Any? {
        get { nashiUnimplemented("CABasicAnimation.fromValue") }
        set { nashiUnimplemented("CABasicAnimation.fromValue") }
    }
    open var toValue: Any? {
        get { nashiUnimplemented("CABasicAnimation.toValue") }
        set { nashiUnimplemented("CABasicAnimation.toValue") }
    }
    open var byValue: Any? {
        get { nashiUnimplemented("CABasicAnimation.byValue") }
        set { nashiUnimplemented("CABasicAnimation.byValue") }
    }
}

public struct CAAnimationCalculationMode: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { nashiUnimplemented("CAAnimationCalculationMode.init(rawValue:)") }

    public static var linear: CAAnimationCalculationMode { nashiUnimplemented("CAAnimationCalculationMode.linear") }
    public static var discrete: CAAnimationCalculationMode { nashiUnimplemented("CAAnimationCalculationMode.discrete") }
    public static var paced: CAAnimationCalculationMode { nashiUnimplemented("CAAnimationCalculationMode.paced") }
    public static var cubic: CAAnimationCalculationMode { nashiUnimplemented("CAAnimationCalculationMode.cubic") }
    public static var cubicPaced: CAAnimationCalculationMode { nashiUnimplemented("CAAnimationCalculationMode.cubicPaced") }
}

public struct CAAnimationRotationMode: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { nashiUnimplemented("CAAnimationRotationMode.init(rawValue:)") }

    public static var rotateAuto: CAAnimationRotationMode { nashiUnimplemented("CAAnimationRotationMode.rotateAuto") }
    public static var rotateAutoReverse: CAAnimationRotationMode { nashiUnimplemented("CAAnimationRotationMode.rotateAutoReverse") }
}

@objc(CAKeyframeAnimation)
open class CAKeyframeAnimation: CAPropertyAnimation, @unchecked Sendable {
    open var values: [Any]? {
        get { nashiUnimplemented("CAKeyframeAnimation.values") }
        set { nashiUnimplemented("CAKeyframeAnimation.values") }
    }
    open var path: CGPath? {
        get { nashiUnimplemented("CAKeyframeAnimation.path") }
        set { nashiUnimplemented("CAKeyframeAnimation.path") }
    }
    open var keyTimes: [NSNumber]? {
        get { nashiUnimplemented("CAKeyframeAnimation.keyTimes") }
        set { nashiUnimplemented("CAKeyframeAnimation.keyTimes") }
    }
    open var timingFunctions: [CAMediaTimingFunction]? {
        get { nashiUnimplemented("CAKeyframeAnimation.timingFunctions") }
        set { nashiUnimplemented("CAKeyframeAnimation.timingFunctions") }
    }
    open var calculationMode: CAAnimationCalculationMode {
        get { nashiUnimplemented("CAKeyframeAnimation.calculationMode") }
        set { nashiUnimplemented("CAKeyframeAnimation.calculationMode") }
    }
    open var rotationMode: CAAnimationRotationMode? {
        get { nashiUnimplemented("CAKeyframeAnimation.rotationMode") }
        set { nashiUnimplemented("CAKeyframeAnimation.rotationMode") }
    }
    open var tensionValues: [NSNumber]? {
        get { nashiUnimplemented("CAKeyframeAnimation.tensionValues") }
        set { nashiUnimplemented("CAKeyframeAnimation.tensionValues") }
    }
    open var continuityValues: [NSNumber]? {
        get { nashiUnimplemented("CAKeyframeAnimation.continuityValues") }
        set { nashiUnimplemented("CAKeyframeAnimation.continuityValues") }
    }
    open var biasValues: [NSNumber]? {
        get { nashiUnimplemented("CAKeyframeAnimation.biasValues") }
        set { nashiUnimplemented("CAKeyframeAnimation.biasValues") }
    }
}

@objc(CASpringAnimation)
open class CASpringAnimation: CABasicAnimation, @unchecked Sendable {
    public convenience init(perceptualDuration: CFTimeInterval, bounce: CGFloat) {
        nashiUnimplemented("CASpringAnimation.init(perceptualDuration:bounce:)")
    }

    open var mass: CGFloat {
        get { nashiUnimplemented("CASpringAnimation.mass") }
        set { nashiUnimplemented("CASpringAnimation.mass") }
    }
    open var stiffness: CGFloat {
        get { nashiUnimplemented("CASpringAnimation.stiffness") }
        set { nashiUnimplemented("CASpringAnimation.stiffness") }
    }
    open var damping: CGFloat {
        get { nashiUnimplemented("CASpringAnimation.damping") }
        set { nashiUnimplemented("CASpringAnimation.damping") }
    }
    open var initialVelocity: CGFloat {
        get { nashiUnimplemented("CASpringAnimation.initialVelocity") }
        set { nashiUnimplemented("CASpringAnimation.initialVelocity") }
    }
    open var settlingDuration: CFTimeInterval { nashiUnimplemented("CASpringAnimation.settlingDuration") }
    open var allowsOverdamping: Bool {
        get { nashiUnimplemented("CASpringAnimation.allowsOverdamping") }
        set { nashiUnimplemented("CASpringAnimation.allowsOverdamping") }
    }
    open var perceptualDuration: CFTimeInterval { nashiUnimplemented("CASpringAnimation.perceptualDuration") }
    open var bounce: CGFloat { nashiUnimplemented("CASpringAnimation.bounce") }
}

@objc(CAAnimationGroup)
open class CAAnimationGroup: CAAnimation, @unchecked Sendable {
    open var animations: [CAAnimation]? {
        get { nashiUnimplemented("CAAnimationGroup.animations") }
        set { nashiUnimplemented("CAAnimationGroup.animations") }
    }
}

public struct CATransitionType: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { nashiUnimplemented("CATransitionType.init(rawValue:)") }

    public static var fade: CATransitionType { nashiUnimplemented("CATransitionType.fade") }
    public static var moveIn: CATransitionType { nashiUnimplemented("CATransitionType.moveIn") }
    public static var push: CATransitionType { nashiUnimplemented("CATransitionType.push") }
    public static var reveal: CATransitionType { nashiUnimplemented("CATransitionType.reveal") }
}

public struct CATransitionSubtype: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { nashiUnimplemented("CATransitionSubtype.init(rawValue:)") }

    public static var fromRight: CATransitionSubtype { nashiUnimplemented("CATransitionSubtype.fromRight") }
    public static var fromLeft: CATransitionSubtype { nashiUnimplemented("CATransitionSubtype.fromLeft") }
    public static var fromTop: CATransitionSubtype { nashiUnimplemented("CATransitionSubtype.fromTop") }
    public static var fromBottom: CATransitionSubtype { nashiUnimplemented("CATransitionSubtype.fromBottom") }
}

@objc(CATransition)
open class CATransition: CAAnimation, @unchecked Sendable {
    open var type: CATransitionType {
        get { nashiUnimplemented("CATransition.type") }
        set { nashiUnimplemented("CATransition.type") }
    }
    open var subtype: CATransitionSubtype? {
        get { nashiUnimplemented("CATransition.subtype") }
        set { nashiUnimplemented("CATransition.subtype") }
    }
    open var startProgress: Float {
        get { nashiUnimplemented("CATransition.startProgress") }
        set { nashiUnimplemented("CATransition.startProgress") }
    }
    open var endProgress: Float {
        get { nashiUnimplemented("CATransition.endProgress") }
        set { nashiUnimplemented("CATransition.endProgress") }
    }
}
