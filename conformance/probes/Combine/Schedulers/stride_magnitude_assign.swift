// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude assigned on a var from 1 to 9 and then to -9: the value read back and equality with Stride(9) and Stride(-9) (memo item S9).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_magnitude_assign(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    var stride = Stride(1)
    stride.magnitude = 9
    r.record("after 9", stride.magnitude)
    r.record("equals Stride(9)", stride == Stride(9))
    stride.magnitude = -9
    r.record("after -9", stride.magnitude)
    r.record("equals Stride(-9)", stride == Stride(-9))
    r.record("equals Stride(9) after -9", stride == Stride(9))
}
