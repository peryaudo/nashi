// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_stored_progress_out_of_range(_ r: Recorder) {
    let a = CATransition()
    a.startProgress = -1
    a.endProgress = 2
    r.record("outside", [a.startProgress, a.endProgress])
    a.startProgress = 0.75
    a.endProgress = 0.25
    r.record("reversed", [a.startProgress, a.endProgress])
}
