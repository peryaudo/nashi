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
func probe_QuartzCore_AnimationObjects_granite_heron_private_pocket(_ r: Recorder) {
    let a = CATransition()
    a.setValue([10, 20, 30], forKey: "shelf")
    a.setValue(["deep": ["deeper": 5]], forKey: "cabinet")
    r.record("shelf", seen(a.value(forKey: "shelf")))
    r.record("nested", seen(a.value(forKeyPath: "cabinet.deep.deeper")))
    a.setValue(false, forKey: "shelf")
    r.record("replaced", seen(a.value(forKey: "shelf")))
    a.setValue(nil, forKey: "shelf")
    r.record("removed", seen(a.value(forKey: "shelf")))
    r.record("never", seen(a.value(forKey: "drawer")))
}
