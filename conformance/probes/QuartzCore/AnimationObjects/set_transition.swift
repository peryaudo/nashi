// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_set_transition(_ r: Recorder) {
    let a = CATransition()
    a.type = .reveal
    a.subtype = .fromTop
    a.startProgress = 0.125
    a.endProgress = 0.625
    r.record("set", [a.type.rawValue, a.subtype?.rawValue ?? "nil"])
    r.record("progress", [a.startProgress, a.endProgress])
    a.type = CATransitionType(rawValue: "cube")
    a.subtype = nil
    r.record("custom", [a.type.rawValue, a.subtype?.rawValue ?? "nil"])
}
