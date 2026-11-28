// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: == and != of strides made in several ways (memo item S10).
// The public set observes the same behavior with other inputs in stride_equal.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_equal_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [(Stride(11), Stride(11)), (Stride(11), Stride(11 + 1)), (Stride(0), Stride.seconds(0)), (Stride(6), Stride.milliseconds(6000))]
    r.record("==", pairs.map { $0.0 == $0.1 })
    r.record("!=", pairs.map { $0.0 != $0.1 })
}
