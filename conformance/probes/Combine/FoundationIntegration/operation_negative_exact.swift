// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R22.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_negative_exact(_ r: Recorder) {
    r.record("interval", OperationQueue.SchedulerTimeType.Stride(exactly: -5)?.timeInterval)
}
