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
func probe_QuartzCore_AnimationObjects_indigo_badger_twin_making(_ r: Recorder) {
    let a = CASpringAnimation(keyPath: "borderWidth")
    a.mass = 4
    a.damping = 17
    a.autoreverses = true
    a.toValue = 12
    a.setValue(8, forKey: "badge")
    let c = a.copy() as! CASpringAnimation
    a.mass = 6
    a.toValue = 13
    r.record("copy", [c.mass, c.damping])
    r.record("flags", [c.autoreverses, c !== a, c.isEqual(a)])
    r.record("keyPath", c.keyPath ?? "nil")
    r.record("toValue", seen(c.toValue))
    r.record("badge", seen(c.value(forKey: "badge")))
    let t = CATransition()
    t.type = .push
    t.subtype = .fromBottom
    let u = t.copy() as! CATransition
    u.subtype = .fromLeft
    r.record("transition", [u.type.rawValue, u.subtype?.rawValue ?? "nil", t.subtype?.rawValue ?? "nil"])
}
