// SPDX-License-Identifier: Apache-2.0
// A2: an activity of each constant alone begins and ends.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a2_begin_each_option(_ r: Recorder) {
    typealias O = ProcessInfo.ActivityOptions
    let all: [O] = [.idleDisplaySleepDisabled, .idleSystemSleepDisabled, .suddenTerminationDisabled, .automaticTerminationDisabled, .userInitiated, .userInitiatedAllowingIdleSystemSleep, .userInteractive, .background, .latencyCritical, .trackingEnabled, .animationTrackingEnabled]
    var ended = 0
    for option in all {
        let token = ProcessInfo.processInfo.beginActivity(options: option, reason: "each option")
        ProcessInfo.processInfo.endActivity(token)
        ended += 1
    }
    r.record("ended", ended)
}
