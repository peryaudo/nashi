// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the demand assign(to:) requests from the upstream publisher before it returns.
// The public set observes the same behavior with other inputs in assign_to_requests.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_requests_other(_ r: Recorder) {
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
    final class Manual<Output>: Publisher {
        typealias Failure = Never
        let log: Log
        let name: String
        var logsReturned = false
        var subscribers: [AnySubscriber<Output, Never>] = []
        init(_ log: Log, _ name: String = "upstream") {
            self.log = log
            self.name = name
        }
        func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, Output == S.Input {
            subscribers.append(AnySubscriber(subscriber))
            subscriber.receive(subscription: Sn(log, name))
        }
        func send(_ value: Output) {
            for subscriber in subscribers {
                let demand = subscriber.receive(value)
                if logsReturned { log.events.append("returned \(demand.max.map { String($0) } ?? "unlimited")") }
            }
        }
        func finish() {
            for subscriber in subscribers { subscriber.receive(completion: .finished) }
        }
    }
    final class Model {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let log = Log()
    let manual = Manual<String>(log)
    let model = Model("x")
    manual.assign(to: &model.$number)
    log.events.append("returned from assign")
    r.record("events", log.events)
    withExtendedLifetime(model) {}
}
