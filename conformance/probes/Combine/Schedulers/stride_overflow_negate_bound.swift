// SPDX-License-Identifier: Apache-2.0
// Bounds the end of the process of memo item S13: prefix - of Stride(Int.min + 1) and of Stride(Int.max), whose negations an Int holds.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_overflow_negate_bound(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("-(Int.min + 1)", (-Stride(Int.min + 1)).magnitude)
    r.record("-(Int.max)", (-Stride(Int.max)).magnitude)
}
