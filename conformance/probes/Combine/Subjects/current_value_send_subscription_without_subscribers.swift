// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a CurrentValueSubject without subscribers asks of a subscription it is sent.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_send_subscription_without_subscribers(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sn: Subscription {
        let log: Log
        let name: String
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func request(_ demand: Subscribers.Demand) {
            log.events.append("\(name) request \(demand.max.map { String($0) } ?? "unlimited")")
        }
        func cancel() {
            log.events.append("\(name) cancel")
        }
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    subject.send(subscription: Sn(log, "upstream"))
    r.record("events", log.events)
    withExtendedLifetime(subject) {}
}
