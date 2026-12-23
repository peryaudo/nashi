// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_settling_beside_timing_and_values(_ r: Recorder) {
    let a = CASpringAnimation(keyPath: "position.x")
    a.fromValue = 0
    a.toValue = 640
    a.damping = 5
    r.record("lightly", a.settlingDuration)
    a.damping = 15
    r.record("heavier", a.settlingDuration)
    a.duration = 9
    r.record("afterDuration", a.settlingDuration)
    r.record("duration", a.duration)
    a.speed = 4
    r.record("afterSpeed", a.settlingDuration)
    a.toValue = 2
    r.record("afterValue", a.settlingDuration)
    a.allowsOverdamping = true
    r.record("afterAllowing", a.settlingDuration)
    for speed: Float in [0.5, 0, -1] {
        let other = CASpringAnimation()
        other.speed = speed
        r.record("speed\(speed)", [Double(other.speed), other.settlingDuration, other.duration])
    }
    let made = CASpringAnimation(perceptualDuration: 0.6, bounce: 0.2)
    r.record("madeBefore", [made.settlingDuration, made.duration])
    made.speed = 2
    r.record("madeAtSpeedTwo", [made.settlingDuration, made.duration])
    for speed: Float in [-2, -0.5] {
        let other = CASpringAnimation()
        other.speed = speed
        r.record("speed\(speed)", [Double(other.speed), other.settlingDuration, other.duration])
    }
}
