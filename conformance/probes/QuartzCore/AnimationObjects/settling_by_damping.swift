// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_settling_by_damping(_ r: Recorder) {
    var rows: [[Double]] = []
    for damping: CGFloat in [0, 1, 5, 10, 15, 19.999, 20, 20.001, 25, 40, 100] {
        let a = CASpringAnimation()
        a.damping = damping
        let plain = a.settlingDuration
        a.allowsOverdamping = false
        let disallowed = a.settlingDuration
        let kept = Double(a.damping)
        a.allowsOverdamping = true
        rows.append([Double(damping), plain, disallowed, kept, a.settlingDuration, Double(a.damping)])
    }
    r.record("rows", rows)
}
