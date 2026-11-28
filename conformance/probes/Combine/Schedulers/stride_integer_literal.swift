// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(integerLiteral:) and of strides written as the integer literals 7 and -7 (memo item S2).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_integer_literal(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let a: Stride = 7
    let b: Stride = -7
    r.record("init", [Stride(integerLiteral: 7).magnitude, Stride(integerLiteral: -7).magnitude, Stride(integerLiteral: 0).magnitude])
    r.record("literals", [a.magnitude, b.magnitude])
}
