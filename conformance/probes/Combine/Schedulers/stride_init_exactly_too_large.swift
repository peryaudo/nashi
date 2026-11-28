// SPDX-License-Identifier: Apache-2.0
// Documented: Stride(exactly:) for UInt64(Int.max) + 1 and UInt64.max (memo item S5).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_exactly_too_large(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("UInt64(Int.max) + 1 is nil", Stride(exactly: UInt64(Int.max) + 1) == nil)
    r.record("UInt64.max is nil", Stride(exactly: UInt64.max) == nil)
}
