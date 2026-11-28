// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride:AdditiveArithmetic, ImmediateScheduler.SchedulerTimeType.Stride.+(_:_:): strides summed by a function generic over AdditiveArithmetic.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_sum_generic(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func sum<T: AdditiveArithmetic>(_ values: [T]) -> T {
        return values.reduce(.zero, +)
    }
    r.record("sum", sum([Stride(3), Stride(5), Stride(-2)]).magnitude)
    r.record("empty", sum([Stride]()).magnitude)
}
