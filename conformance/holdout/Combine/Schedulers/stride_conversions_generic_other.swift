// SPDX-License-Identifier: Apache-2.0
// Probe of SchedulerTimeIntervalConvertible, SchedulerTimeIntervalConvertible.seconds(_:), SchedulerTimeIntervalConvertible.milliseconds(_:), SchedulerTimeIntervalConvertible.microseconds(_:), SchedulerTimeIntervalConvertible.nanoseconds(_:), ImmediateScheduler.SchedulerTimeType.Stride:SchedulerTimeIntervalConvertible: the five conversions of SchedulerTimeIntervalConvertible called through a function generic over the protocol, for the stride of ImmediateScheduler, against the direct calls.
// The public set observes the same behavior with other inputs in stride_conversions_generic.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_conversions_generic_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func convert<T: SchedulerTimeIntervalConvertible>(_: T.Type) -> [T] {
        return [T.seconds(9), T.seconds(1.5), T.milliseconds(2500), T.microseconds(3_500_000), T.nanoseconds(4_500_000_000)]
    }
    let generic = convert(Stride.self)
    let direct = [Stride.seconds(9), Stride.seconds(1.5), Stride.milliseconds(2500), Stride.microseconds(3_500_000), Stride.nanoseconds(4_500_000_000)]
    r.record("magnitudes", generic.map { $0.magnitude })
    r.record("equal to direct", zip(generic, direct).map { $0.0 == $0.1 })
}
