// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_cedar_lagoon_weighted_rest(_ r: Recorder) {
    var rows: [[Double]] = []
    let inputs: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(3, 120, 7, 0), (3, 120, 40, -25),
        (0.25, 400, 20, 15), (1.5, 75, 3, -4), (1, 400, 40, 0), (2, 200, 60, 30)]
    for (mass, stiffness, damping, velocity) in inputs {
        let a = CASpringAnimation()
        a.mass = mass
        a.stiffness = stiffness
        a.damping = damping
        a.initialVelocity = velocity
        let plain = a.settlingDuration
        a.allowsOverdamping = true
        rows.append([plain, a.settlingDuration, Double(a.damping)])
    }
    r.record("rows", rows)
}
