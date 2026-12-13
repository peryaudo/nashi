// SPDX-License-Identifier: Apache-2.0
// A1: the raw value of each of the eleven ActivityOptions constants.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a1_option_raw_values(_ r: Recorder) {
    typealias O = ProcessInfo.ActivityOptions
    r.record("raw", [O.idleDisplaySleepDisabled, O.idleSystemSleepDisabled, O.suddenTerminationDisabled, O.automaticTerminationDisabled, O.userInitiated, O.userInitiatedAllowingIdleSystemSleep, O.userInteractive, O.background, O.latencyCritical, O.trackingEnabled, O.animationTrackingEnabled].map { String($0.rawValue) })
}
