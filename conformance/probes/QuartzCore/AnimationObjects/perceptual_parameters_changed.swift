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
func probe_QuartzCore_AnimationObjects_perceptual_parameters_changed(_ r: Recorder) {
    let a = CASpringAnimation(perceptualDuration: 0.8, bounce: 0.25)
    r.record("new", perceptual(a))
    a.damping = 30
    r.record("damping", perceptual(a))
    a.stiffness = 90
    r.record("stiffness", perceptual(a))
    a.mass = 3
    r.record("mass", perceptual(a))
}
