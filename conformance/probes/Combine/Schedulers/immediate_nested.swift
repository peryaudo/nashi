// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an action that schedules a second action on ImmediateScheduler.shared from inside itself: the order (memo item I7).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_nested(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let log = Log()
    let shared = ImmediateScheduler.shared
    log.add("before")
    shared.schedule(options: nil) {
        log.add("outer begins")
        shared.schedule(options: nil) {
            log.add("inner")
        }
        log.add("outer ends")
    }
    log.add("after")
    r.record("order", log.events)
}
