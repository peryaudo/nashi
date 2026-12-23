// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func timing(_ a: any CAMediaTiming) -> [String: Any] {
    ["beginTime": a.beginTime, "timeOffset": a.timeOffset, "repeatCount": a.repeatCount,
     "repeatDuration": a.repeatDuration, "duration": a.duration, "speed": a.speed,
     "autoreverses": a.autoreverses, "fillMode": a.fillMode.rawValue]
}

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
func probe_QuartzCore_AnimationObjects_copy_classes_and_values(_ r: Recorder) {
    let a = CABasicAnimation(keyPath: "opacity")
    a.duration = 3
    a.fillMode = .both
    a.fromValue = 0.25
    a.setValue("tag", forKey: "probeToken")
    let copy = a.copy() as? CABasicAnimation
    r.record("isBasic", copy != nil)
    r.record("distinct", copy !== a)
    r.record("timing", copy.map { timing($0) } ?? [:])
    r.record("keyPath", copy?.keyPath ?? "nil")
    r.record("fromValue", seen(copy?.fromValue))
    r.record("arbitrary", seen(copy?.value(forKey: "probeToken")))
    r.record("equalToOriginal", copy == a)
    r.record("sameHash", copy?.hash == a.hash)
    let x = CABasicAnimation(keyPath: "opacity")
    let y = CABasicAnimation(keyPath: "opacity")
    r.record("twinsEqual", x == y)
    r.record("twinsSameHash", x.hash == y.hash)
    a.duration = 5
    a.keyPath = "hidden"
    a.setValue("second", forKey: "probeToken")
    copy?.speed = 4
    copy?.setValue("extra", forKey: "onlyCopy")
    r.record("copyAfterChanges", [seen(copy?.duration), seen(copy?.keyPath),
                                  seen(copy?.value(forKey: "probeToken"))])
    r.record("originalAfterChanges", [seen(a.speed), seen(a.value(forKey: "onlyCopy"))])
}
