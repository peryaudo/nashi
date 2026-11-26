// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the completion of the upstream publisher completes the $ publisher, and whether the property still publishes afterwards.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_upstream_finished_keeps_publishing(_ r: Recorder) {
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
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let log = Log()
    let manual = Manual<Int>(log)
    let model = Model(1)
    var events: [String] = []
    let cancellable = model.$number.sink(receiveCompletion: { _ in events.append("finished") }, receiveValue: { events.append("value \($0)") })
    manual.assign(to: &model.$number)
    manual.send(2)
    manual.finish()
    model.number = 3
    r.record("events", events)
    withExtendedLifetime(cancellable) {}
}
