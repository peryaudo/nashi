// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(floatLiteral:) and of strides written as floating-point literals for 1.25, 1.5, 4.5, 0.75, -1.5, -4.5, -0.25 (memo item S3).
// The public set observes the same behavior with other inputs in stride_float_literal.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_float_literal_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Double] = [1.25, 1.5, 4.5, 0.75, -1.5, -4.5, -0.25]
    let literals: [Stride] = [1.25, 1.5, 4.5, 0.75, -1.5, -4.5, -0.25]
    r.record("init", values.map { Stride(floatLiteral: $0).magnitude })
    r.record("literals", literals.map { $0.magnitude })
}
