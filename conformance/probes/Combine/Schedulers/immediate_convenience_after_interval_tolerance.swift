// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: schedule(after:interval:tolerance:_:) of Scheduler called on ImmediateScheduler.shared: the order and the count (memo item I6).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_convenience_after_interval_tolerance(_ r: Recorder) {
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
    let cancellable = shared.schedule(after: shared.now, interval: .seconds(1), tolerance: .seconds(1)) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
