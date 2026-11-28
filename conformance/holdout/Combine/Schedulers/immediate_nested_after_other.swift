// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an action that schedules two actions after a date on ImmediateScheduler.shared from inside itself: the order (memo item I7).
// The public set observes the same behavior with other inputs in immediate_nested_after.
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_nested_after_other(_ r: Recorder) {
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
    shared.schedule(after: shared.now, tolerance: 0, options: nil) {
        log.add("outer begins")
        shared.schedule(after: shared.now.advanced(by: .seconds(9)), tolerance: 0, options: nil) {
            log.add("first inner")
        }
        shared.schedule(after: shared.now, tolerance: 0, options: nil) {
            log.add("second inner")
        }
        log.add("outer ends")
    }
    log.add("after")
    r.record("order", log.events)
}
