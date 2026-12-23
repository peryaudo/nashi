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
func probe_QuartzCore_AnimationObjects_perceptual_of_key_path_spring(_ r: Recorder) {
    let a = CASpringAnimation(keyPath: "opacity")
    r.record("new", perceptual(a))
    a.mass = 2
    r.record("mass", perceptual(a))
    a.stiffness = 250
    r.record("stiffness", perceptual(a))
    a.damping = 12
    r.record("damping", perceptual(a))
    for damping: CGFloat in [40, 100] {
        let other = CASpringAnimation()
        other.damping = damping
        other.allowsOverdamping = false
        r.record("disallowed\(Double(damping))", perceptual(other))
    }
}
