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
func probe_QuartzCore_AnimationObjects_kvc_nil_for_scalar(_ r: Recorder) {
    let a = CABasicAnimation()
    a.duration = 4
    a.setValue(nil, forKey: "duration")
    r.record("typed", a.duration)
    r.record("keyed", seen(a.value(forKey: "duration")))
    let b = CABasicAnimation()
    b.speed = 3
    b.setValue(nil, forKey: "speed")
    r.record("speedKeyed", seen(b.value(forKey: "speed")))
    r.record("speedTyped", b.speed)
    b.fillMode = .both
    b.setValue(nil, forKey: "fillMode")
    r.record("fillModeKeyed", seen(b.value(forKey: "fillMode")))
    r.record("fillModeTyped", b.fillMode.rawValue)
    b.isRemovedOnCompletion = false
    b.setValue(nil, forKey: "removedOnCompletion")
    r.record("removedKeyed", seen(b.value(forKey: "removedOnCompletion")))
    r.record("removedTyped", b.isRemovedOnCompletion)
    let c = CABasicAnimation()
    c.setValue(false, forKey: "isRemovedOnCompletion")
    r.record("prefixedTyped", c.isRemovedOnCompletion)
    r.record("prefixedKeys", [seen(c.value(forKey: "removedOnCompletion")),
                              seen(c.value(forKey: "isRemovedOnCompletion"))])
    let s = CASpringAnimation()
    s.mass = 2
    s.stiffness = 200
    s.damping = 5
    for key in ["mass", "stiffness", "damping"] {
        s.setValue(nil, forKey: key)
        r.record(key + "Keyed", seen(s.value(forKey: key)))
    }
    r.record("springTyped", [s.mass, s.stiffness, s.damping])
    let k = CAKeyframeAnimation()
    k.calculationMode = .paced
    k.setValue(nil, forKey: "calculationMode")
    r.record("calculationModeKeyed", seen(k.value(forKey: "calculationMode")))
    r.record("calculationModeTyped", k.calculationMode.rawValue)
    let t = CATransition()
    t.type = .push
    t.setValue(nil, forKey: "type")
    r.record("typeKeyed", seen(t.value(forKey: "type")))
    r.record("typeTyped", t.type.rawValue)
}
