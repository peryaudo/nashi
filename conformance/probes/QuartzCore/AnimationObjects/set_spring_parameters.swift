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

private func spring(_ a: CASpringAnimation) -> [String: Any] {
    ["mass": a.mass, "stiffness": a.stiffness, "damping": a.damping,
     "initialVelocity": a.initialVelocity, "settlingDuration": a.settlingDuration]
}

@MainActor
func probe_QuartzCore_AnimationObjects_set_spring_parameters(_ r: Recorder) {
    let a = CASpringAnimation(keyPath: "position")
    a.mass = 2.5
    a.stiffness = 180
    a.damping = 14
    a.initialVelocity = -3
    a.allowsOverdamping = true
    r.record("spring", spring(a))
    r.record("typedAllowsOverdamping", a.allowsOverdamping)
    r.record("duration", a.duration)
    a.setValue(1.5, forKey: "mass")
    a.setValue(220, forKey: "stiffness")
    a.setValue(9, forKey: "damping")
    a.setValue(4, forKey: "initialVelocity")
    r.record("written", spring(a))
    for key in ["mass", "stiffness", "damping", "initialVelocity", "settlingDuration",
                "allowsOverdamping", "perceptualDuration", "bounce"] {
        r.record(key, seen(a.value(forKey: key)))
    }
}
