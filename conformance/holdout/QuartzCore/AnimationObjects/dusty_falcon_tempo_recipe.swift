// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_dusty_falcon_tempo_recipe(_ r: Recorder) {
    for (duration, bounce): (Double, CGFloat) in [(0.4, 0.15), (1.25, 0.6), (0.7, -0.35), (3, -0.75)] {
        let a = CASpringAnimation(perceptualDuration: duration, bounce: bounce)
        r.record("d\(duration)_b\(Double(bounce))", [a.mass, a.stiffness, a.damping,
            CGFloat(a.duration), CGFloat(a.settlingDuration), CGFloat(a.perceptualDuration), a.bounce])
        a.damping = 9
        r.record("after\(duration)", [CGFloat(a.perceptualDuration), a.bounce])
    }
}
