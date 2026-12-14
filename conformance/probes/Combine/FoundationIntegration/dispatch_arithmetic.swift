// SPDX-License-Identifier: Apache-2.0
// Spec memo D9 / OSS-DQ.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_arithmetic(_ r: Recorder) {
    typealias Stride = DispatchQueue.SchedulerTimeType.Stride
    let a = Stride.nanoseconds(7)
    let b = Stride.nanoseconds(3)
    var compound = a
    compound += b
    let sum = compound.magnitude
    compound -= b
    let difference = compound.magnitude
    compound *= b
    r.record("binary", [(a + b).magnitude, (a - b).magnitude])
    r.record("compound", [sum, difference, compound.magnitude])
    r.record("negation and zero", [(-a).magnitude, Stride.zero.magnitude])
    r.record("order", b < a)
}
