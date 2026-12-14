// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R21.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_infinity(_ r: Recorder) {
    let value = OperationQueue.SchedulerTimeType.Stride.seconds(Double.infinity)
    r.record("positive infinity", value.timeInterval == .infinity)
}
