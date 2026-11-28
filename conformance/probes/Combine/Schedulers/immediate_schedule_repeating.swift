// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: schedule(after:interval:tolerance:options:) with an interval of 1 seconds: how often the action has run when the call returns, and the order (memo item I4).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_schedule_repeating(_ r: Recorder) {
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
    let cancellable = shared.schedule(after: shared.now, interval: .seconds(1), tolerance: .seconds(0), options: nil) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
