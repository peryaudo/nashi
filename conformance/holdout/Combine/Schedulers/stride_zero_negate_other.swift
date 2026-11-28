// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride.zero.magnitude, (-Stride(21)).magnitude, and negate() on a var (memo item S12).
// The public set observes the same behavior with other inputs in stride_zero_negate.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_zero_negate_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("zero", Stride.zero.magnitude)
    r.record("negated", (-Stride(21)).magnitude)
    var stride = Stride(21)
    stride.negate()
    r.record("negate()", stride.magnitude)
    r.record("negate() equals -Stride(21)", stride == -Stride(21))
}
