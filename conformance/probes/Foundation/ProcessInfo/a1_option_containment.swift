// SPDX-License-Identifier: Apache-2.0
// A1: for each of the eleven constants, which of the eleven it contains, by position.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a1_option_containment(_ r: Recorder) {
    typealias O = ProcessInfo.ActivityOptions
    let all: [O] = [.idleDisplaySleepDisabled, .idleSystemSleepDisabled, .suddenTerminationDisabled, .automaticTerminationDisabled, .userInitiated, .userInitiatedAllowingIdleSystemSleep, .userInteractive, .background, .latencyCritical, .trackingEnabled, .animationTrackingEnabled]
    r.record("contains", all.map { a in all.indices.filter { a.contains(all[$0]) } })
}
