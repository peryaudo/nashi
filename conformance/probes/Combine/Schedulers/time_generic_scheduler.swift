// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler:Scheduler, ImmediateScheduler.now, Scheduler, Scheduler.SchedulerTimeType, Scheduler.now, Scheduler.minimumTolerance: now and minimumTolerance of ImmediateScheduler read through a function generic over Scheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_generic_scheduler(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func read<S: Scheduler>(_ scheduler: S) -> (Bool, Bool) {
        let now = scheduler.now
        return (now == scheduler.now, now.distance(to: now.advanced(by: .seconds(2))) == scheduler.minimumTolerance)
    }
    let (same, toleranceIsDistance) = read(ImmediateScheduler.shared)
    r.record("now equals now", same)
    r.record("distance equals minimumTolerance", toleranceIsDistance)
}
