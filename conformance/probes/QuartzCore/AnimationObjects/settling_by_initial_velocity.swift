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
}
