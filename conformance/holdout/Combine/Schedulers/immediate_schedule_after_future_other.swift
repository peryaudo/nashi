// SPDX-License-Identifier: Apache-2.0
// Documented: schedule(after:tolerance:options:) with a date 50 seconds after now and a tolerance of 50 seconds: the order and the count (memo item I3).
// The public set observes the same behavior with other inputs in immediate_schedule_after_future.
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_schedule_after_future_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let log = Log()
    let shared = ImmediateScheduler.shared
    var count = 0
    log.add("before")
    shared.schedule(after: shared.now.advanced(by: .seconds(50)), tolerance: .seconds(50), options: nil) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
}
