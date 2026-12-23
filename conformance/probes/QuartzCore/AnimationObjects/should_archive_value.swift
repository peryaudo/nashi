// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_should_archive_value(_ r: Recorder) {
    let animations: [(String, CAAnimation, String)] = [
        ("animation", CAAnimation(), "duration"), ("property", CAPropertyAnimation(), "keyPath"),
        ("basic", CABasicAnimation(), "fromValue"), ("keyframe", CAKeyframeAnimation(), "values"),
        ("spring", CASpringAnimation(), "mass"), ("group", CAAnimationGroup(), "animations"),
        ("transition", CATransition(), "type")]
    for (name, a, property) in animations {
        let unset = a.shouldArchiveValue(forKey: property)
        a.setValue("v", forKey: "probeToken")
        r.record(name, [unset, a.shouldArchiveValue(forKey: "probeToken"),
                        a.shouldArchiveValue(forKey: "neverSet"),
                        a.shouldArchiveValue(forKey: "speed")])
    }
    let explicit = CABasicAnimation()
    explicit.duration = 2
    explicit.speed = 1
    r.record("explicit", [explicit.shouldArchiveValue(forKey: "duration"),
                          explicit.shouldArchiveValue(forKey: "speed")])
}
