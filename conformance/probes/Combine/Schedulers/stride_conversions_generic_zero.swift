// SPDX-License-Identifier: Apache-2.0
// Probe of SchedulerTimeIntervalConvertible, SchedulerTimeIntervalConvertible.seconds(_:), SchedulerTimeIntervalConvertible.milliseconds(_:), SchedulerTimeIntervalConvertible.microseconds(_:), SchedulerTimeIntervalConvertible.nanoseconds(_:), ImmediateScheduler.SchedulerTimeType.Stride:SchedulerTimeIntervalConvertible: the five conversions called through a function generic over SchedulerTimeIntervalConvertible with zero and with negative counts.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_conversions_generic_zero(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func convert<T: SchedulerTimeIntervalConvertible>(_: T.Type, _ n: Int) -> [T] {
        return [T.seconds(n), T.seconds(Double(n)), T.milliseconds(n * 1000), T.microseconds(n * 1_000_000), T.nanoseconds(n * 1_000_000_000)]
    }
    r.record("zero", convert(Stride.self, 0).map { $0.magnitude })
    r.record("negative", convert(Stride.self, -2).map { $0.magnitude })
}
