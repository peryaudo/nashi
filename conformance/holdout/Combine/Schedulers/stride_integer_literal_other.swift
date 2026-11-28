// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(integerLiteral:) and of strides written as the integer literals 19 and -19 (memo item S2).
// The public set observes the same behavior with other inputs in stride_integer_literal.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_integer_literal_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let a: Stride = 19
    let b: Stride = -19
    r.record("init", [Stride(integerLiteral: 19).magnitude, Stride(integerLiteral: -19).magnitude, Stride(integerLiteral: 0).magnitude])
    r.record("literals", [a.magnitude, b.magnitude])
}
