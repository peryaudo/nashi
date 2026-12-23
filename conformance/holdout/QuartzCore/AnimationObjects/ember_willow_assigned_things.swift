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
func probe_QuartzCore_AnimationObjects_ember_willow_assigned_things(_ r: Recorder) {
    let a = CAKeyframeAnimation(keyPath: "zPosition")
    let function = CAMediaTimingFunction(controlPoints: 0.5, 0, 0.5, 1)
    a.timingFunction = function
    a.timingFunctions = [function]
    a.values = [4, 8, 15, 16]
    a.keyTimes = [0, 0.75, 0.5, 1]
    a.calculationMode = .discrete
    a.rotationMode = .rotateAuto
    a.biasValues = [2]
    a.isCumulative = true
    r.record("values", (a.values ?? []).map { seen($0) })
    r.record("keyTimes", a.keyTimes?.map { $0.doubleValue } ?? [])
    r.record("same", [a.timingFunction === function, a.timingFunctions?.first === function])
    r.record("modes", [a.calculationMode.rawValue, a.rotationMode?.rawValue ?? "nil"])
    r.record("cubic", [a.tensionValues?.count ?? -1, a.continuityValues?.count ?? -1,
                       a.biasValues?.count ?? -1])
    r.record("cumulative", a.isCumulative)
}
