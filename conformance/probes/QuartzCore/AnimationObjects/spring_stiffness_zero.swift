// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func spring(_ a: CASpringAnimation) -> [String: Any] {
    ["mass": a.mass, "stiffness": a.stiffness, "damping": a.damping,
     "initialVelocity": a.initialVelocity, "settlingDuration": a.settlingDuration]
}

@MainActor
func probe_QuartzCore_AnimationObjects_spring_stiffness_zero(_ r: Recorder) {
    let a = CASpringAnimation()
    a.stiffness = 0
    r.record("spring", spring(a))
    let held = CASpringAnimation()
    held.stiffness = 200
    held.stiffness = 0
    r.record("afterHeld", spring(held))
    let infinite = CASpringAnimation()
    infinite.stiffness = .infinity
    r.record("infiniteStiffness", spring(infinite))
}
