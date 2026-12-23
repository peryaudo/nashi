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
func probe_QuartzCore_AnimationObjects_amber_otter_fresh_shapes(_ r: Recorder) {
    let spring = CASpringAnimation(keyPath: "cornerRadius")
    let group = CAAnimationGroup()
    let slide = CATransition()
    r.record("spring", base(spring))
    r.record("group", base(group))
    r.record("slide", base(slide))
    r.record("springKeyPath", spring.keyPath ?? "nil")
    r.record("springNumbers", [spring.mass, spring.stiffness, spring.damping])
    r.record("slideKind", [slide.type.rawValue, slide.subtype?.rawValue ?? "nil"])
}
