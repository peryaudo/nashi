// SPDX-License-Identifier: Apache-2.0
// Spec memo R3.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_run_loop_magnitude(_ r: Recorder) {
    let value = RunLoop.SchedulerTimeType.Stride(-2)
    r.record("magnitude", value.magnitude)
    r.record("interval", value.timeInterval)
}
