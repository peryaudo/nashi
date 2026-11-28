// SPDX-License-Identifier: Apache-2.0
// Documented: ImmediateScheduler.shared used through a function generic over Scheduler runs the action before the call returns.
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_generic(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let log = Log()
    func use<S: Scheduler>(_ scheduler: S, _ log: Log) {
        log.add("before")
        scheduler.schedule(after: scheduler.now.advanced(by: .seconds(5)), tolerance: .milliseconds(10)) {
            log.add("action")
        }
        log.add("after")
    }
    use(ImmediateScheduler.shared, log)
    r.record("order", log.events)
}
