// SPDX-License-Identifier: Apache-2.0
// Bounds the end of the process of memo item S4: Stride(floatLiteral:) with the largest Double below 2^63, which an Int holds.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_float_literal_largest_below_2_63(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let value: Double = 9_223_372_036_854_774_784.0
    r.record("before", true)
    let stride = Stride(floatLiteral: value)
    r.record("returned", true)
    r.record("magnitude", stride.magnitude)
    r.record("is Int(value)", stride.magnitude == 9_223_372_036_854_774_784)
}
