// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R1.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_date(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 1000)
    r.record("date", OperationQueue.SchedulerTimeType(date).date == date)
}
