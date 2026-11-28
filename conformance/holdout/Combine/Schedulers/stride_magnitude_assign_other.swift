// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude assigned on a var from 1 to 14 and then to -14: the value read back and equality with Stride(14) and Stride(-14) (memo item S9).
// The public set observes the same behavior with other inputs in stride_magnitude_assign.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_magnitude_assign_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    var stride = Stride(1)
    stride.magnitude = 14
    r.record("after 14", stride.magnitude)
    r.record("equals Stride(14)", stride == Stride(14))
    stride.magnitude = -14
    r.record("after -14", stride.magnitude)
    r.record("equals Stride(-14)", stride == Stride(-14))
    r.record("equals Stride(14) after -14", stride == Stride(14))
}
