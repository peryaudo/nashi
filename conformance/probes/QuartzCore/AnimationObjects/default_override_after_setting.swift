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
func probe_QuartzCore_AnimationObjects_default_override_after_setting(_ r: Recorder) {
    let a = Custom()
    a.setValue("fig", forKey: "flavor")
    r.record("set", seen(a.value(forKey: "flavor")))
    a.setValue(nil, forKey: "flavor")
    r.record("cleared", seen(a.value(forKey: "flavor")))
    a.duration = 0
    r.record("zeroDuration", seen(a.value(forKey: "duration")))
    a.duration = 2
    r.record("twoDuration", seen(a.value(forKey: "duration")))
}
