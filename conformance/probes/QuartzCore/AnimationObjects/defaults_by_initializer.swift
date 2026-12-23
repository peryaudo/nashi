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
func probe_QuartzCore_AnimationObjects_defaults_by_initializer(_ r: Recorder) {
    func state(_ a: CAAnimation) -> [String: Any] {
        var result = base(a)
        result["keyPath"] = (a as? CAPropertyAnimation)?.keyPath ?? "nil"
        if let s = a as? CASpringAnimation { result["spring"] = spring(s) }
        return result
    }
    r.record("basicNil", state(CABasicAnimation(keyPath: nil)))
    r.record("basicPath", state(CABasicAnimation(keyPath: "opacity")))
    r.record("keyframeNil", state(CAKeyframeAnimation(keyPath: nil)))
    r.record("keyframePath", state(CAKeyframeAnimation(keyPath: "position")))
    r.record("springNil", state(CASpringAnimation(keyPath: nil)))
    r.record("springPath", state(CASpringAnimation(keyPath: "bounds")))
}
