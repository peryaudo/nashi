// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_settling_by_initial_velocity(_ r: Recorder) {
    var rows: [[Double]] = []
    for damping: CGFloat in [5, 20, 40] {
        for velocity: CGFloat in [-100, -10, 0, 5, 10, 100] {
            let a = CASpringAnimation()
            a.damping = damping
            a.initialVelocity = velocity
            rows.append([Double(damping), Double(velocity), a.settlingDuration])
        }
    }
    r.record("rows", rows)
    var overdamped: [[Double]] = []
    let crossing: [(CGFloat, [CGFloat])] = [(25, [-100, -5, 5, 100]), (100, [-100, -5, 5, 100]),
        (20, [15, 20, 30]), (20.01, [0, 15, 20, 30]), (20.1, [0, 15, 20, 30])]
    for (damping, velocities) in crossing {
        for velocity in velocities {
            let a = CASpringAnimation()
            a.allowsOverdamping = true
            a.damping = damping
            a.initialVelocity = velocity
            overdamped.append([Double(damping), Double(velocity), a.settlingDuration])
        }
    }
    r.record("overdampingAllowed", overdamped)
}
