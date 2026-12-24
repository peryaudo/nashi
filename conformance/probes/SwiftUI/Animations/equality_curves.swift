// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

func probe_SwiftUI_Animations_equality_curves(_ r: Recorder) {
    r.record("linearTwice", Animation.linear == Animation.linear)
    r.record("linearDefaultDuration", Animation.linear == .linear(duration: 0.35))
    r.record("easeInDefaultDuration", Animation.easeIn == .easeIn(duration: 0.35))
    r.record("easeOutDefaultDuration", Animation.easeOut == .easeOut(duration: 0.35))
    r.record("easeInOutDefaultDuration", Animation.easeInOut == .easeInOut(duration: 0.35))
    r.record("easeInAgainstOut", Animation.easeIn == .easeOut)
    r.record("easeInAsTimingCurve", Animation.easeIn == .timingCurve(0.42, 0, 1, 1))
    r.record("timingSame", Animation.timingCurve(0.1, 0.2, 0.3, 0.4) == .timingCurve(0.1, 0.2, 0.3, 0.4, duration: 0.35))
    r.record("linearDurationDiffers", Animation.linear(duration: 1) == .linear(duration: 2))
    r.record("linearAsTimingCurve", Animation.linear == .timingCurve(0, 0, 1, 1))
}
