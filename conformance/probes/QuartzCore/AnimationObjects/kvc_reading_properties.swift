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
func probe_QuartzCore_AnimationObjects_kvc_reading_properties(_ r: Recorder) {
    let a = CABasicAnimation(keyPath: "opacity")
    a.duration = 2
    a.speed = 0.5
    a.fillMode = .forwards
    a.timingFunction = CAMediaTimingFunction(name: .linear)
    a.isRemovedOnCompletion = false
    a.isAdditive = true
    a.isCumulative = true
    for key in ["removedOnCompletion", "isRemovedOnCompletion", "additive", "isAdditive",
                "cumulative", "isCumulative", "beginTime", "timeOffset", "repeatCount", "repeatDuration", "duration", "speed",
                "autoreverses", "fillMode", "timingFunction", "delegate", "keyPath", "valueFunction",
                "fromValue", "preferredFrameRateRange"] {
        r.record(key, seen(a.value(forKey: key)))
    }
}
