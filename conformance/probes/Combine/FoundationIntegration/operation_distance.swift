// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R2.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_distance(_ r: Recorder) {
    typealias Time = OperationQueue.SchedulerTimeType
    let a = Time(Date(timeIntervalSinceReferenceDate: 1000))
    let b = Time(Date(timeIntervalSinceReferenceDate: 1002.5))
    r.record("forward", a.distance(to: b).timeInterval)
    r.record("reverse", b.distance(to: a).timeInterval)
    r.record("advanced", a.advanced(by: 1.5).date.timeIntervalSinceReferenceDate)
}
