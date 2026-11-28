// SPDX-License-Identifier: Apache-2.0
// Documented: receive(on: ImmediateScheduler.shared) followed by map delivers each element before the subject send returns.
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_receive_on_order(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let log = Log()
    let subject = PassthroughSubject<Int, Never>()
    let cancellable = subject.receive(on: ImmediateScheduler.shared).map { $0 * 10 }.sink { log.add("sink \($0)") }
    log.add("before")
    subject.send(1)
    subject.send(2)
    log.add("after")
    r.record("order", log.events)
    withExtendedLifetime(cancellable) {}
}
