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
func probe_QuartzCore_AnimationObjects_stored_negative_timing(_ r: Recorder) {
    let a = CABasicAnimation()
    a.duration = -2
    a.speed = -1.5
    a.repeatCount = -3
    a.repeatDuration = -4
    a.beginTime = -5
    r.record("timing", timing(a))
}
