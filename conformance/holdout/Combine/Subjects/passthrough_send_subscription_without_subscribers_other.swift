// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a PassthroughSubject without subscribers asks of a subscription it is sent.
// The public set observes the same behavior with other inputs in passthrough_send_subscription_without_subscribers.
import Combine
import ProbeKit

func probe_Combine_Subjects_passthrough_send_subscription_without_subscribers_other(_ r: Recorder) {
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
    let subject = PassthroughSubject<String, Never>()
    subject.send(subscription: Sn(log, "upstream"))
    r.record("events", log.events)
    withExtendedLifetime(subject) {}
}
