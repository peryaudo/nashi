// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a negative stride as the interval and the tolerance of the repeating schedule, as the last step (memo item I9).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_negative_interval(_ r: Recorder) {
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
    r.record("before", log.events)
    let cancellable = shared.schedule(after: shared.now, interval: Stride(-5), tolerance: Stride(-5), options: nil) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
