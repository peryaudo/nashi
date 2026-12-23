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
func probe_QuartzCore_AnimationObjects_perceptual_bounce_beyond_one(_ r: Recorder) {
    r.record("spring", perceptual(CASpringAnimation(perceptualDuration: 0.5, bounce: 1.5)))
    r.record("nanBounce", perceptual(CASpringAnimation(perceptualDuration: 0.5, bounce: .nan)))
}
