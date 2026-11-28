// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride(exactly: Int64.min): non-nil and magnitude, as the last step (memo item S5).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_exactly_int64_min(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("before", true)
    let d = Stride(exactly: Int64.min)
    r.record("Int64.min is nil", d == nil)
    r.record("Int64.min magnitude", d?.magnitude ?? 0)
}
