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
func probe_QuartzCore_AnimationObjects_kvc_writing_properties(_ r: Recorder) {
    let a = CABasicAnimation()
    a.setValue(3, forKey: "duration")
    a.setValue(2, forKey: "speed")
    a.setValue(true, forKey: "autoreverses")
    a.setValue(false, forKey: "removedOnCompletion")
    a.setValue("both", forKey: "fillMode")
    a.setValue("opacity", forKey: "keyPath")
    a.setValue(0.25, forKey: "toValue")
    r.record("duration", a.duration)
    r.record("speed", a.speed)
    r.record("autoreverses", a.autoreverses)
    r.record("isRemovedOnCompletion", a.isRemovedOnCompletion)
    r.record("fillMode", a.fillMode.rawValue)
    r.record("keyPath", a.keyPath ?? "nil")
    r.record("toValue", seen(a.toValue))
}
