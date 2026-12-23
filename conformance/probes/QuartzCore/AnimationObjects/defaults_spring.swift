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

private func spring(_ a: CASpringAnimation) -> [String: Any] {
    ["mass": a.mass, "stiffness": a.stiffness, "damping": a.damping,
     "initialVelocity": a.initialVelocity, "settlingDuration": a.settlingDuration]
}

@MainActor
func probe_QuartzCore_AnimationObjects_defaults_spring(_ r: Recorder) {
    let a = CASpringAnimation()
    r.record("base", base(a))
    r.record("flags", [a.isAdditive, a.isCumulative, a.valueFunction == nil, a.keyPath == nil])
    r.record("values", [a.fromValue == nil, a.toValue == nil, a.byValue == nil])
    r.record("spring", spring(a))
    r.record("allowsOverdamping", a.allowsOverdamping)
    r.record("perceptualDuration", a.perceptualDuration)
    r.record("bounce", a.bounce)
}
