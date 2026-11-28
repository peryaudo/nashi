// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the repeating schedule of ImmediateScheduler whose result is discarded: the order and the count (memo item I4).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_repeating_discarded(_ r: Recorder) {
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
    shared.schedule(after: shared.now.advanced(by: .seconds(3)), interval: .milliseconds(500), tolerance: .seconds(1), options: nil) {
        count += 1
        log.add("action")
    }
    log.add("after")
    r.record("order", log.events)
    r.record("count", count)
}
