// SPDX-License-Identifier: Apache-2.0
// sink on an AnyPublisher runs its closures for the wrapped publisher's value and completion.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_sink(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let erased = AnyPublisher<Int, Never>(Just<Int>(1))
    let cancellable = erased.sink(
        receiveCompletion: { _ in log.events.append("completion") },
        receiveValue: { log.events.append("value \($0)") })
    r.record("events", log.events)
    withExtendedLifetime(cancellable) {}
}
