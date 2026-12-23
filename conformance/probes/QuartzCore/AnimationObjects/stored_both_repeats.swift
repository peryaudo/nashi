// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_stored_both_repeats(_ r: Recorder) {
    let a = CABasicAnimation()
    a.repeatCount = 3
    a.repeatDuration = 7
    r.record("countThenDuration", [Double(a.repeatCount), a.repeatDuration])
    a.repeatCount = .greatestFiniteMagnitude
    r.record("forever", a.repeatCount == .greatestFiniteMagnitude)
    r.record("durationAfter", a.repeatDuration)
}
