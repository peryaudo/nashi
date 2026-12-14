// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R7.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_arithmetic(_ r: Recorder) {
    typealias Stride = OperationQueue.SchedulerTimeType.Stride
    let a = Stride(2)
    let b = Stride(3)
    var compound = a
    compound += b
    let sum = compound.timeInterval
    compound -= b
    let difference = compound.timeInterval
    compound *= b
    r.record("binary", [(a + b).timeInterval, (a - b).timeInterval, (a * b).timeInterval])
    r.record("compound", [sum, difference, compound.timeInterval])
    r.record("negation and zero", [(-a).timeInterval, Stride.zero.timeInterval])
}
