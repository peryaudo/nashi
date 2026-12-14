// SPDX-License-Identifier: Apache-2.0
// Spec memo R2, R23.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_epoch_distance(_ r: Recorder) {
    let a = RunLoop.SchedulerTimeType(Date(timeIntervalSinceReferenceDate: -50_000))
    let b = RunLoop.SchedulerTimeType(Date(timeIntervalSinceReferenceDate: 75_000))
    let distance = a.distance(to: b).timeInterval
    r.record("finite", distance.isFinite)
    r.record("seconds", String(distance))
}
