// SPDX-License-Identifier: Apache-2.0
// Probe of SchedulerTimeIntervalConvertible, SchedulerTimeIntervalConvertible.seconds(_:), SchedulerTimeIntervalConvertible.milliseconds(_:), SchedulerTimeIntervalConvertible.microseconds(_:), SchedulerTimeIntervalConvertible.nanoseconds(_:), ImmediateScheduler.SchedulerTimeType.Stride:SchedulerTimeIntervalConvertible, Scheduler.SchedulerTimeType, ImmediateScheduler:Scheduler: the conversions of the stride of a scheduler's time type called through a function generic over Scheduler, given ImmediateScheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_conversions_through_scheduler(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func strides<S: Scheduler>(_: S) -> [S.SchedulerTimeType.Stride] {
        return [.seconds(2), .seconds(0.25), .milliseconds(750), .microseconds(1_250_000), .nanoseconds(2_000_000_000)]
    }
    let found = strides(ImmediateScheduler.shared)
    r.record("magnitudes", found.map { $0.magnitude })
    r.record("equal to Stride(_:)", found.map { $0 == Stride(2) })
}
