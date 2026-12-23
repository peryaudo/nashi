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

private final class Custom: CABasicAnimation, @unchecked Sendable {
    override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "flavor": return "plum"
        case "duration": return 6.0
        case "speed": return Float(5)
        case "removedOnCompletion": return false
        default: return super.defaultValue(forKey: key)
        }
    }
}

@MainActor
func probe_QuartzCore_AnimationObjects_default_override_reading(_ r: Recorder) {
    let a = Custom()
    r.record("flavor", seen(a.value(forKey: "flavor")))
    r.record("keyedDuration", seen(a.value(forKey: "duration")))
    r.record("keyedSpeed", seen(a.value(forKey: "speed")))
    r.record("keyedRemoved", seen(a.value(forKey: "removedOnCompletion")))
    r.record("typedDuration", a.duration)
    r.record("typedSpeed", a.speed)
    r.record("typedRemoved", a.isRemovedOnCompletion)
}
