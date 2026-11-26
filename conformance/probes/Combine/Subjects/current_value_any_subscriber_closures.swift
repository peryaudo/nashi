// SPDX-License-Identifier: Apache-2.0
// An AnySubscriber made of closures receives the subscription, the values, and the completion of a CurrentValueSubject.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_any_subscriber_closures(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    let subscriber = AnySubscriber<Int, Never>(
        receiveSubscription: {
            log.events.append("subscription")
            $0.request(.unlimited)
        },
        receiveValue: {
            log.events.append("value \($0)")
            return .none
        },
        receiveCompletion: { _ in log.events.append("completion") })
    subject.subscribe(subscriber)
    subject.send(1)
    subject.send(completion: .finished)
    r.record("events", log.events)
}
