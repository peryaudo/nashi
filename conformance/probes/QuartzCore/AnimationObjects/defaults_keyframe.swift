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

private func range(_ value: CAFrameRateRange) -> [String: Any] {
    ["minimum": value.minimum, "maximum": value.maximum,
     "preferred": value.preferred.map { [$0] } ?? []]
}

private func base(_ a: CAAnimation) -> [String: Any] {
    var result = timing(a)
    result["timingFunctionIsNil"] = a.timingFunction == nil
    result["delegateIsNil"] = a.delegate == nil
    result["isRemovedOnCompletion"] = a.isRemovedOnCompletion
    result["preferredFrameRateRange"] = range(a.preferredFrameRateRange)
    return result
}

@MainActor
func probe_QuartzCore_AnimationObjects_defaults_keyframe(_ r: Recorder) {
    let a = CAKeyframeAnimation()
    r.record("base", base(a))
    r.record("flags", [a.isAdditive, a.isCumulative, a.valueFunction == nil, a.keyPath == nil])
    r.record("valuesCount", a.values?.count ?? -1)
    r.record("pathIsNil", a.path == nil)
    r.record("keyTimesCount", a.keyTimes?.count ?? -1)
    r.record("timingFunctionsCount", a.timingFunctions?.count ?? -1)
    r.record("calculationMode", a.calculationMode.rawValue)
    r.record("rotationMode", a.rotationMode?.rawValue ?? "nil")
    r.record("cubicCounts", [a.tensionValues?.count ?? -1, a.continuityValues?.count ?? -1,
                             a.biasValues?.count ?? -1])
}
