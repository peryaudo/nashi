// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_settling_by_mass_and_stiffness(_ r: Recorder) {
    var rows: [[Double]] = []
    for mass: CGFloat in [0.5, 1, 2, 4] {
        for stiffness: CGFloat in [50, 100, 300] {
            let a = CASpringAnimation()
            a.mass = mass
            a.stiffness = stiffness
            rows.append([Double(mass), Double(stiffness), a.settlingDuration])
        }
    }
    r.record("rows", rows)
}
