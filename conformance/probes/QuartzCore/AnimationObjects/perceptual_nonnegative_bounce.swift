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
func probe_QuartzCore_AnimationObjects_perceptual_nonnegative_bounce(_ r: Recorder) {
    for duration in [0.3, 0.5, 2.0] {
        for bounce: CGFloat in [0, 0.3, 1] {
            let a = CASpringAnimation(perceptualDuration: duration, bounce: bounce)
            r.record("d\(duration)_b\(Double(bounce))", perceptual(a))
        }
    }
}
