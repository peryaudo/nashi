// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func number(_ value: Any) -> Double? {
    if let double = value as? Double { return double }
    if let float = value as? Float { return Double(float) }
    if let int = value as? Int { return Double(int) }
    if let cgFloat = value as? CGFloat { return Double(cgFloat) }
    if let bool = value as? Bool { return bool ? 1 : 0 }
    return nil
}

private func seen(_ value: Any?) -> [Any] {
    guard let value else { return ["nil"] }
    if let string = value as? String { return ["string", string] }
    if let numeric = number(value) { return ["number", numeric] }
    if let array = value as? [Any] { return ["array", array.count] }
    if let dictionary = value as? [String: Any] { return ["dictionary", dictionary.count] }
    if value is CAMediaTimingFunction { return ["timingFunction"] }
    if value is NSValue { return ["nsvalue"] }
    return ["object"]
}

private let timingKeys = ["beginTime", "timeOffset", "repeatCount", "repeatDuration", "duration",
    "speed", "autoreverses", "fillMode"]
private let animationKeys = timingKeys + ["timingFunction", "delegate", "removedOnCompletion",
    "isRemovedOnCompletion", "preferredFrameRateRange"]
private let propertyKeys = animationKeys + ["keyPath", "additive", "isAdditive", "cumulative",
    "isCumulative", "valueFunction"]

private let classKeys = ["keyPath", "additive", "isAdditive", "cumulative", "isCumulative",
    "valueFunction", "fromValue", "toValue", "byValue", "values", "path", "keyTimes", "timingFunctions",
    "calculationMode", "rotationMode", "tensionValues", "continuityValues", "biasValues", "mass",
    "stiffness", "damping", "initialVelocity", "settlingDuration", "allowsOverdamping",
    "perceptualDuration", "bounce", "animations", "type", "subtype", "startProgress", "endProgress",
    "filter"]

private func defaults(_ type: CAAnimation.Type, _ keys: [String]) -> [String: Any] {
    var result: [String: Any] = [:]
    for key in keys + ["unsetKey"] { result[key] = seen(type.defaultValue(forKey: key)) }
    return result
}

@MainActor
func probe_QuartzCore_AnimationObjects_default_values_keyframe_and_spring(_ r: Recorder) {
    r.record("keyframe", defaults(CAKeyframeAnimation.self, propertyKeys + ["values", "path",
        "keyTimes", "timingFunctions", "calculationMode", "rotationMode", "tensionValues",
        "continuityValues", "biasValues"]))
    r.record("spring", defaults(CASpringAnimation.self, propertyKeys + ["fromValue", "toValue",
        "byValue", "mass", "stiffness", "damping", "initialVelocity", "settlingDuration",
        "allowsOverdamping", "perceptualDuration", "bounce"]))
    r.record("keyframeOtherKeys", defaults(CAKeyframeAnimation.self, classKeys))
    r.record("springOtherKeys", defaults(CASpringAnimation.self, classKeys))
}
