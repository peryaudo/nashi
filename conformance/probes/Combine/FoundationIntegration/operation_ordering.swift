// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R8.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_ordering(_ r: Recorder) {
    typealias Time = OperationQueue.SchedulerTimeType
    typealias Stride = Time.Stride
    let a = Time(Date(timeIntervalSinceReferenceDate: 1000))
    let b = Time(Date(timeIntervalSinceReferenceDate: 1001))
    r.record("stride order", Stride(-1) < Stride(0))
    r.record("stride equality", Stride(1) == Stride(1.0))
    r.record("time order", a < b)
}
