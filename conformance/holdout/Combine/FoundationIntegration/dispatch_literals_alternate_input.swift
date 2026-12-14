// SPDX-License-Identifier: Apache-2.0
// Spec memo D4.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_literals_alternate_input(_ r: Recorder) {
    let integer: DispatchQueue.SchedulerTimeType.Stride = 3
    let decimal: DispatchQueue.SchedulerTimeType.Stride = 0.75
    r.record("integer", integer.magnitude)
    r.record("decimal", decimal.magnitude)
}
