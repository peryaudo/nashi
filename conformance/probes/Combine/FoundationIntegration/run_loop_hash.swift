// SPDX-License-Identifier: Apache-2.0
// Spec memo R10.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_hash(_ r: Recorder) {
    let a = RunLoop.SchedulerTimeType(Date(timeIntervalSinceReferenceDate: 1000))
    let b = RunLoop.SchedulerTimeType(a.date)
    r.record("equal hashes", a.hashValue == b.hashValue)
}
