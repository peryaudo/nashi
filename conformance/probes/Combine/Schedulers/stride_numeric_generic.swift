// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride:Numeric, ImmediateScheduler.SchedulerTimeType.Stride.*(_:_:), ImmediateScheduler.SchedulerTimeType.Stride:SignedNumeric: a stride squared and negated by functions generic over Numeric and SignedNumeric.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_numeric_generic(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func square<T: Numeric>(_ value: T) -> T {
        return value * value
    }
    func flip<T: SignedNumeric>(_ value: T) -> T {
        return -value
    }
    r.record("square", square(Stride(6)).magnitude)
    r.record("flip", flip(Stride(6)).magnitude)
    r.record("square of flip", square(flip(Stride(6))).magnitude)
}
