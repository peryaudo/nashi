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

private final class Tagged: CABasicAnimation, @unchecked Sendable {
    var note = "initial"
}

@MainActor
func probe_QuartzCore_AnimationObjects_copy_app_subclass(_ r: Recorder) {
    let a = Tagged(keyPath: "opacity")
    a.note = "written"
    a.duration = 2
    a.setValue("kept", forKey: "probeToken")
    let c = a.copy()
    r.record("isSubclass", c is Tagged)
    r.record("note", (c as? Tagged)?.note ?? "none")
    r.record("duration", (c as? Tagged)?.duration ?? -1)
    r.record("arbitrary", seen((c as? Tagged)?.value(forKey: "probeToken")))
}
