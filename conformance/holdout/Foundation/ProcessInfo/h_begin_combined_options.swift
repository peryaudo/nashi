// SPDX-License-Identifier: Apache-2.0
// Holdout: an activity of several options together begins and ends.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_begin_combined_options(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let token = p.beginActivity(options: [.idleDisplaySleepDisabled, .trackingEnabled, .animationTrackingEnabled], reason: "combined")
    p.endActivity(token)
    r.record("ended", true)
}
