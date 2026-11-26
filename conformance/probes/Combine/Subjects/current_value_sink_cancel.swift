// SPDX-License-Identifier: Apache-2.0
// cancel() on the result of sink(receiveValue:) stops the values of a CurrentValueSubject.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_sink_cancel(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    let cancellable = subject.sink(receiveValue: { log.events.append("value \($0)") })
    subject.send(1)
    cancellable.cancel()
    subject.send(2)
    r.record("events", log.events)
}
