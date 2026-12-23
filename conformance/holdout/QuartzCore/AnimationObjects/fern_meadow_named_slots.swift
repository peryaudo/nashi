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

@MainActor
func probe_QuartzCore_AnimationObjects_fern_meadow_named_slots(_ r: Recorder) {
    let a = CASpringAnimation(keyPath: "shadowRadius")
    a.setValue(9, forKey: "mass")
    a.setValue(333, forKey: "stiffness")
    a.setValue(21, forKey: "damping")
    a.setValue(6, forKey: "initialVelocity")
    a.setValue(1.25, forKey: "beginTime")
    a.setValue(4, forKey: "repeatCount")
    a.setValue(true, forKey: "additive")
    r.record("typed", [a.mass, a.stiffness, a.damping, a.initialVelocity, CGFloat(a.beginTime),
                       CGFloat(a.repeatCount)])
    r.record("typedAdditive", a.isAdditive)
    for key in ["mass", "beginTime", "repeatCount", "additive", "isAdditive", "keyPath",
                "settlingDuration", "allowsOverdamping"] {
        r.record(key, seen(a.value(forKey: key)))
    }
}
