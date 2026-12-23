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
func probe_QuartzCore_AnimationObjects_spring_mass_negative(_ r: Recorder) {
    let a = CASpringAnimation()
    a.mass = -2
    r.record("spring", spring(a))
    let held = CASpringAnimation()
    held.mass = 2
    held.mass = -1
    r.record("afterHeld", spring(held))
    let infinite = CASpringAnimation()
    infinite.initialVelocity = .infinity
    r.record("infiniteVelocity", spring(infinite))
}
