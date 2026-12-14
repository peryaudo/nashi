// SPDX-License-Identifier: Apache-2.0
// Spec memo R23.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_distant_dates(_ r: Recorder) {
    let a = RunLoop.SchedulerTimeType(.distantPast)
    let b = RunLoop.SchedulerTimeType(.distantFuture)
    let distance = a.distance(to: b).timeInterval
    r.record("finite", distance.isFinite)
    r.record("seconds", String(distance))
}
