// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride(exactly:) for Int8(-77), UInt8(13), and UInt64(Int.max): non-nil and magnitude (memo item S5).
// The public set observes the same behavior with other inputs in stride_init_exactly.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_exactly_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let a = Stride(exactly: Int8(-77))
    let b = Stride(exactly: UInt8(13))
    let c = Stride(exactly: UInt64(Int.max))
    r.record("Int8 is nil", a == nil)
    r.record("Int8 magnitude", a?.magnitude ?? 0)
    r.record("UInt8 is nil", b == nil)
    r.record("UInt8 magnitude", b?.magnitude ?? 0)
    r.record("UInt64(Int.max) is nil", c == nil)
    r.record("UInt64(Int.max) magnitude", c?.magnitude ?? 0)
}
