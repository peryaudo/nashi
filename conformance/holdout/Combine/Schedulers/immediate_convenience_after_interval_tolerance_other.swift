// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: schedule(after:interval:tolerance:_:) of Scheduler called on ImmediateScheduler.shared: the order and the count (memo item I6).
// The public set observes the same behavior with other inputs in immediate_convenience_after_interval_tolerance.
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_convenience_after_interval_tolerance_other(_ r: Recorder) {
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
    let cancellable = shared.schedule(after: shared.now, interval: .seconds(4), tolerance: .seconds(1)) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
