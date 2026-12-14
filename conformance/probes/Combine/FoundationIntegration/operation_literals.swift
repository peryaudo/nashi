// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R5.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_literals(_ r: Recorder) {
    let integer: OperationQueue.SchedulerTimeType.Stride = 2
    let decimal: OperationQueue.SchedulerTimeType.Stride = 0.5
    r.record("integer", integer.timeInterval)
    r.record("decimal", decimal.timeInterval)
}
