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
func probe_QuartzCore_AnimationObjects_kvc_struct_values(_ r: Recorder) {
    let a = CAAnimationGroup()
    a.setValue(CGPoint(x: 3, y: 4), forKey: "spot")
    a.setValue(CGSize(width: 5, height: 6), forKey: "extent")
    a.setValue(CGRect(x: 1, y: 2, width: 3, height: 4), forKey: "area")
    a.setValue(CATransform3DMakeScale(2, 3, 4), forKey: "matrix")
    for key in ["spot", "extent", "area", "matrix"] {
        r.record(key, seen(a.value(forKey: key)))
    }
    r.record("spotValue", (a.value(forKey: "spot") as? CGPoint) ?? CGPoint(x: -1, y: -1))
}
