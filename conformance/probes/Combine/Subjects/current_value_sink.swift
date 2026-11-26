// SPDX-License-Identifier: Apache-2.0
// sink(receiveCompletion:receiveValue:) on a CurrentValueSubject runs its closures for values and the completion.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_sink(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    let cancellable = subject.sink(
        receiveCompletion: { _ in log.events.append("completion") },
        receiveValue: { log.events.append("value \($0)") })
    subject.send(1)
    subject.send(2)
    subject.send(completion: .finished)
    r.record("events", log.events)
    withExtendedLifetime(cancellable) {}
}
