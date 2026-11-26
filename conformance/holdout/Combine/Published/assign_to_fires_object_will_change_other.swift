// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a value assigned by assign(to:) makes the object emit objectWillChange, in which order with the publication, and what the property reads then.
// The public set observes the same behavior with other inputs in assign_to_fires_object_will_change.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_fires_object_will_change_other(_ r: Recorder) {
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
    final class Model: ObservableObject {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let log = Log()
    let manual = Manual<String>(Log())
    let model = Model("x")
    let changes = model.objectWillChange.sink { [unowned model] _ in
        log.events.append("objectWillChange, property \(model.number)")
    }
    let values = model.$number.sink { [unowned model] in
        log.events.append("received \($0), property \(model.number)")
    }
    manual.assign(to: &model.$number)
    log.events.append("send")
    manual.send("y")
    r.record("events", log.events)
    r.record("property", model.number)
    withExtendedLifetime((changes, values)) {}
}
