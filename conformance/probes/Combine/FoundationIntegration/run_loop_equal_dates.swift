// SPDX-License-Identifier: Apache-2.0
// Spec memo R24.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_equal_dates(_ r: Recorder) {
    let a = RunLoop.SchedulerTimeType(Date(timeIntervalSinceReferenceDate: 1000))
    let b = RunLoop.SchedulerTimeType(a.date)
    r.record("less", a < b)
    r.record("greater", b < a)
    r.record("equal", a == b)
}
