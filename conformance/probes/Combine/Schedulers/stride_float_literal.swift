// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(floatLiteral:) and of strides written as floating-point literals for 2.0, 2.25, 2.5, 2.75, 3.5, 0.5, -0.5, -2.5, -2.75 (memo item S3).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_float_literal(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Double] = [2.0, 2.25, 2.5, 2.75, 3.5, 0.5, -0.5, -2.5, -2.75]
    let literals: [Stride] = [2.0, 2.25, 2.5, 2.75, 3.5, 0.5, -0.5, -2.5, -2.75]
    r.record("init", values.map { Stride(floatLiteral: $0).magnitude })
    r.record("literals", literals.map { $0.magnitude })
}
