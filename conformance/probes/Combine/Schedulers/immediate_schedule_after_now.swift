// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: schedule(after: now, tolerance: 0, options: nil) of ImmediateScheduler.shared: the order and the count (memo item I3).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_schedule_after_now(_ r: Recorder) {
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
    shared.schedule(after: shared.now, tolerance: 0, options: nil) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
}
