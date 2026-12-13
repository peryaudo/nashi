// SPDX-License-Identifier: Apache-2.0
// A1: which flags userInitiated contains, and the relation to the sleep-allowing variant.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a1_user_initiated_contains(_ r: Recorder) {
    typealias O = ProcessInfo.ActivityOptions
    r.record("idle_system_sleep", O.userInitiated.contains(.idleSystemSleepDisabled))
    r.record("sudden", O.userInitiated.contains(.suddenTerminationDisabled))
    r.record("automatic", O.userInitiated.contains(.automaticTerminationDisabled))
    r.record("allowing_equals_minus", O.userInitiatedAllowingIdleSystemSleep == O.userInitiated.subtracting(.idleSystemSleepDisabled))
}
