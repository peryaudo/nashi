// SPDX-License-Identifier: Apache-2.0
// Spec memo R1.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_run_loop_date(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 1000)
    r.record("date", RunLoop.SchedulerTimeType(date).date == date)
}
