// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func timing(_ a: any CAMediaTiming) -> [String: Any] {
    ["beginTime": a.beginTime, "timeOffset": a.timeOffset, "repeatCount": a.repeatCount,
     "repeatDuration": a.repeatDuration, "duration": a.duration, "speed": a.speed,
     "autoreverses": a.autoreverses, "fillMode": a.fillMode.rawValue]
}

private func range(_ value: CAFrameRateRange) -> [String: Any] {
    ["minimum": value.minimum, "maximum": value.maximum,
     "preferred": value.preferred.map { [$0] } ?? []]
}

private func base(_ a: CAAnimation) -> [String: Any] {
    var result = timing(a)
    result["timingFunctionIsNil"] = a.timingFunction == nil
    result["delegateIsNil"] = a.delegate == nil
    result["isRemovedOnCompletion"] = a.isRemovedOnCompletion
    result["preferredFrameRateRange"] = range(a.preferredFrameRateRange)
    return result
}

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

@MainActor
func probe_QuartzCore_AnimationObjects_defaults_basic(_ r: Recorder) {
    let a = CABasicAnimation()
    r.record("base", base(a))
    r.record("keyPathIsNil", a.keyPath == nil)
    r.record("flags", [a.isAdditive, a.isCumulative, a.valueFunction == nil])
    r.record("values", [seen(a.fromValue), seen(a.toValue), seen(a.byValue)])
}
