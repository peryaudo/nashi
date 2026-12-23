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
func probe_QuartzCore_AnimationObjects_set_keyframe_arrays(_ r: Recorder) {
    let a = CAKeyframeAnimation(keyPath: "opacity")
    a.values = [0, 0.5, "x"]
    a.keyTimes = [0, 0.25, 1]
    a.timingFunctions = [CAMediaTimingFunction(name: .easeIn), CAMediaTimingFunction(name: .easeOut)]
    a.calculationMode = .cubicPaced
    a.rotationMode = .rotateAutoReverse
    a.tensionValues = [1, -1]
    a.continuityValues = [0.5]
    a.biasValues = []
    r.record("values", (a.values ?? []).map { seen($0) })
    r.record("keyTimes", a.keyTimes?.map { $0.doubleValue } ?? [])
    r.record("timingFunctionsCount", a.timingFunctions?.count ?? -1)
    r.record("modes", [a.calculationMode.rawValue, a.rotationMode?.rawValue ?? "nil"])
    r.record("tension", a.tensionValues?.map { $0.doubleValue } ?? [])
    r.record("continuity", a.continuityValues?.map { $0.doubleValue } ?? [])
    r.record("biasCount", a.biasValues?.count ?? -1)
    a.values = []
    a.keyTimes = nil
    r.record("emptied", [a.values?.count ?? -1, a.keyTimes?.count ?? -1])
    let function = CAMediaTimingFunction(name: .linear)
    a.timingFunctions = [function]
    r.record("sameElement", a.timingFunctions?.first === function)
}
