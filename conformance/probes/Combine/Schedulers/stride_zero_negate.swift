// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride.zero.magnitude, (-Stride(3)).magnitude, and negate() on a var (memo item S12).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_zero_negate(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("zero", Stride.zero.magnitude)
    r.record("negated", (-Stride(3)).magnitude)
    var stride = Stride(3)
    stride.negate()
    r.record("negate()", stride.magnitude)
    r.record("negate() equals -Stride(3)", stride == -Stride(3))
}
