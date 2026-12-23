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
func probe_QuartzCore_AnimationObjects_stored_inconsistent_keyframes_and_values(_ r: Recorder) {
    let k = CAKeyframeAnimation()
    k.values = [1, 2, 3]
    k.keyTimes = [0.9, 0.1]
    r.record("keyTimes", k.keyTimes?.map { $0.doubleValue } ?? [])
    r.record("valuesCount", k.values?.count ?? -1)
    let b = CABasicAnimation()
    b.fromValue = 1
    b.byValue = 2
    b.toValue = 9
    r.record("three", [seen(b.fromValue), seen(b.byValue), seen(b.toValue)])
}
