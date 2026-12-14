// SPDX-License-Identifier: Apache-2.0
// Spec memo R22.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_run_loop_negative_exact(_ r: Recorder) {
    r.record("interval", RunLoop.SchedulerTimeType.Stride(exactly: -5)?.timeInterval)
}
