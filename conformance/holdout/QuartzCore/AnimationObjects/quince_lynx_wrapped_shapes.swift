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
func probe_QuartzCore_AnimationObjects_quince_lynx_wrapped_shapes(_ r: Recorder) {
    let a = CAKeyframeAnimation()
    a.setValue(CGPoint(x: -8.5, y: 2.25), forKey: "corner")
    a.setValue(CGSize(width: 0, height: -1), forKey: "span")
    a.setValue("sideways", forKey: "fillMode")
    a.setValue("paced", forKey: "calculationMode")
    a.setValue("7", forKey: "speed")
    r.record("corner", (a.value(forKey: "corner") as? CGPoint) ?? CGPoint(x: -99, y: -99))
    r.record("span", seen(a.value(forKey: "span")))
    r.record("modes", [a.fillMode.rawValue, a.calculationMode.rawValue])
    r.record("speed", a.speed)
}
