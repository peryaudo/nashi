// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.-(_:_:), ImmediateScheduler.SchedulerTimeType.Stride.*=(_:_:), ImmediateScheduler.SchedulerTimeType.Stride:AdditiveArithmetic, ImmediateScheduler.SchedulerTimeType.Stride:Numeric: strides subtracted and multiplied in place by functions generic over AdditiveArithmetic and Numeric.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_difference_generic(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func difference<T: AdditiveArithmetic>(_ a: T, _ b: T) -> T {
        return a - b
    }
    func scaled<T: Numeric>(_ a: T, _ b: T) -> T {
        var value = a
        value *= b
        return value
    }
    r.record("difference", difference(Stride(4), Stride(10)).magnitude)
    r.record("difference reversed", difference(Stride(10), Stride(4)).magnitude)
    r.record("scaled", scaled(Stride(4), Stride(3)).magnitude)
}
