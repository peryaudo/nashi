// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an action scheduled on a copy of ImmediateScheduler.shared runs as on shared (memo item I8).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_copies(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let log = Log()
    let a = ImmediateScheduler.shared
    let b = a
    log.add("before a")
    a.schedule(options: nil) { log.add("action a") }
    log.add("before b")
    b.schedule(options: nil) { log.add("action b") }
    log.add("after")
    r.record("order", log.events)
}
