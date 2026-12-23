// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func spring(_ a: CASpringAnimation) -> [String: Any] {
    ["mass": a.mass, "stiffness": a.stiffness, "damping": a.damping,
     "initialVelocity": a.initialVelocity, "settlingDuration": a.settlingDuration]
}

private func perceptual(_ a: CASpringAnimation) -> [String: Any] {
    var result = spring(a)
    result["duration"] = a.duration
    result["allowsOverdamping"] = a.allowsOverdamping
    result["perceptualDuration"] = a.perceptualDuration
    result["bounce"] = a.bounce
    return result
}

@MainActor
func probe_QuartzCore_AnimationObjects_perceptual_zero_duration(_ r: Recorder) {
    r.record("spring", perceptual(CASpringAnimation(perceptualDuration: 0, bounce: 0.2)))
    r.record("negativeDuration", perceptual(CASpringAnimation(perceptualDuration: -1, bounce: 0.2)))
    r.record("negativeBoth", perceptual(CASpringAnimation(perceptualDuration: -1, bounce: -0.5)))
}
