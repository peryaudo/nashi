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

private final class Orchard: CAAnimationGroup, @unchecked Sendable {
    override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "tint": return "olive"
        case "repeatCount": return Float(11)
        default: return super.defaultValue(forKey: key)
        }
    }
}

@MainActor
func probe_QuartzCore_AnimationObjects_hazel_river_fallback_answers(_ r: Recorder) {
    r.record("duration", seen(Orchard.defaultValue(forKey: "duration")))
    r.record("speed", seen(CAKeyframeAnimation.defaultValue(forKey: "speed")))
    r.record("damping", seen(CASpringAnimation.defaultValue(forKey: "damping")))
    r.record("endProgress", seen(CATransition.defaultValue(forKey: "endProgress")))
    let a = Orchard()
    r.record("color", seen(a.value(forKey: "tint")))
    r.record("keyedRepeat", seen(a.value(forKey: "repeatCount")))
    r.record("typedRepeat", a.repeatCount)
    a.setValue("kiwi", forKey: "tint")
    r.record("overridden", seen(a.value(forKey: "tint")))
    a.setValue(nil, forKey: "tint")
    r.record("restored", seen(a.value(forKey: "tint")))
}
