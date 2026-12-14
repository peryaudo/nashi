// SPDX-License-Identifier: Apache-2.0
// Spec memo R5.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_run_loop_literals(_ r: Recorder) {
    let integer: RunLoop.SchedulerTimeType.Stride = 2
    let decimal: RunLoop.SchedulerTimeType.Stride = 0.5
    r.record("integer", integer.timeInterval)
    r.record("decimal", decimal.timeInterval)
}
