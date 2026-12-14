// SPDX-License-Identifier: Apache-2.0
// Spec memo R21.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_run_loop_infinity(_ r: Recorder) {
    let value = RunLoop.SchedulerTimeType.Stride.seconds(Double.infinity)
    r.record("positive infinity", value.timeInterval == .infinity)
}
