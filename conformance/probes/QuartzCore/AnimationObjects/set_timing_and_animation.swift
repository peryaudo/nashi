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

private final class Watcher: NSObject, CAAnimationDelegate {}

@MainActor
func probe_QuartzCore_AnimationObjects_set_timing_and_animation(_ r: Recorder) {
    let a = CABasicAnimation()
    a.beginTime = 1.5
    a.timeOffset = 0.25
    a.repeatCount = 2.5
    a.repeatDuration = 8
    a.duration = 0.75
    a.speed = 3
    a.autoreverses = true
    a.fillMode = .backwards
    a.isRemovedOnCompletion = false
    let function = CAMediaTimingFunction(name: .easeIn)
    a.timingFunction = function
    let watcher = Watcher()
    a.delegate = watcher
    r.record("timing", timing(a))
    r.record("isRemovedOnCompletion", a.isRemovedOnCompletion)
    r.record("sameFunction", a.timingFunction === function)
    r.record("sameDelegate", a.delegate === watcher)
    a.timingFunction = nil
    a.delegate = nil
    r.record("cleared", [a.timingFunction == nil, a.delegate == nil])
}
