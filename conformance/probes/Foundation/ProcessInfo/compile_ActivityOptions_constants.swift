// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_ActivityOptions_constants(_ r: Recorder) {
    let all: [ProcessInfo.ActivityOptions] = [.idleDisplaySleepDisabled, .idleSystemSleepDisabled, .suddenTerminationDisabled, .automaticTerminationDisabled, .userInitiated, .userInitiatedAllowingIdleSystemSleep, .userInteractive, .background, .latencyCritical, .trackingEnabled, .animationTrackingEnabled]
    _ = all
    r.record("compiled", true)
}
