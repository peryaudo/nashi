// SPDX-License-Identifier: Apache-2.0
// Documented: ImmediateScheduler.shared as an any Scheduler of its time type runs the action before the call returns.
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_any_scheduler(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let log = Log()
    let scheduler: any Scheduler<ImmediateScheduler.SchedulerTimeType> = ImmediateScheduler.shared
    log.add("before")
    scheduler.schedule {
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
}
