// SPDX-License-Identifier: Apache-2.0
// Bounds the end of the process of memo item S4: Stride(floatLiteral:) with -2^63, the least Double an Int holds.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_float_literal_minus_2_63(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let value: Double = -9_223_372_036_854_775_808.0
    r.record("before", true)
    let stride = Stride(floatLiteral: value)
    r.record("returned", true)
    r.record("magnitude", stride.magnitude)
    r.record("is Int.min", stride.magnitude == Int.min)
}
