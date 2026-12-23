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
func probe_QuartzCore_AnimationObjects_set_property_and_basic(_ r: Recorder) {
    let a = CABasicAnimation(keyPath: "opacity")
    r.record("keyPath", a.keyPath ?? "nil")
    a.keyPath = "bounds.size"
    a.isAdditive = true
    a.isCumulative = true
    let function = CAValueFunction(name: .scaleY)
    a.valueFunction = function
    a.fromValue = 0.5
    a.toValue = "end"
    a.byValue = [1, 2]
    r.record("changed", a.keyPath ?? "nil")
    r.record("flags", [a.isAdditive, a.isCumulative])
    r.record("valueFunction", a.valueFunction?.name.rawValue ?? "nil")
    r.record("sameFunction", a.valueFunction === function)
    r.record("values", [seen(a.fromValue), seen(a.toValue), seen(a.byValue)])
    a.fromValue = nil
    a.keyPath = nil
    r.record("cleared", [seen(a.fromValue), [a.keyPath == nil]])
}
