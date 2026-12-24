// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

func probe_SwiftUI_Animations_pairs_judged_same_or_distinct(_ r: Recorder) {
    r.record("slowStartLengths", Animation.easeIn(duration: 2) == .easeIn(duration: 2))
    r.record("slowFinishAsCurve", Animation.easeOut(duration: 2) == .timingCurve(0, 0, 0.58, 1, duration: 2))
    r.record("springDampings", Animation.spring(response: 1, dampingFraction: 0.5) == .spring(response: 1, dampingFraction: 0.6))
    r.record("springForms", Animation.spring(duration: 1, bounce: 0) == .spring(response: 1, dampingFraction: 1))
    r.record("snappyForms", Animation.snappy(duration: 0.5, extraBounce: 0) == .spring(duration: 0.5, bounce: 0.15))
    r.record("postponedPaced", Animation.easeIn.delay(2).speed(3) == Animation.easeIn.delay(2).speed(3))
    r.record("playCounts", Animation.easeOut.repeatCount(3) == Animation.easeOut.repeatCount(4))
}
