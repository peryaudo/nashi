// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: schedule(options: nil) of ImmediateScheduler.shared runs the action before it returns, exactly once (memo item I2).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_schedule_options(_ r: Recorder) {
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
    shared.schedule(options: nil) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
}
