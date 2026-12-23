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
func probe_QuartzCore_AnimationObjects_spring_damping_negative(_ r: Recorder) {
    let a = CASpringAnimation()
    a.damping = -3
    r.record("spring", spring(a))
    let held = CASpringAnimation()
    held.damping = 5
    held.damping = -1
    r.record("afterHeld", spring(held))
}
