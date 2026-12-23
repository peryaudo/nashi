// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func timing(_ a: any CAMediaTiming) -> [String: Any] {
    ["beginTime": a.beginTime, "timeOffset": a.timeOffset, "repeatCount": a.repeatCount,
     "repeatDuration": a.repeatDuration, "duration": a.duration, "speed": a.speed,
     "autoreverses": a.autoreverses, "fillMode": a.fillMode.rawValue]
}

@MainActor
func probe_QuartzCore_AnimationObjects_birch_harbor_odd_numbers(_ r: Recorder) {
    let a = CAAnimationGroup()
    a.duration = -0.5
    a.speed = -8
    a.repeatCount = -0.25
    a.timeOffset = -2
    r.record("timing", timing(a))
    let t = CATransition()
    t.startProgress = 1.5
    t.endProgress = -0.5
    r.record("progress", [t.startProgress, t.endProgress])
}
