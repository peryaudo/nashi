// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two upstream publishers assigned to one property both set it, and whether both are cancelled with the object.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_two_upstreams(_ r: Recorder) {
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
    let first = Manual<Int>(log, "first")
    let second = Manual<Int>(log, "second")
    var model: Model? = Model(1)
    first.assign(to: &model!.$number)
    second.assign(to: &model!.$number)
    first.send(2)
    r.record("after first", model?.number)
    second.send(3)
    r.record("after second", model?.number)
    first.send(4)
    r.record("after first again", model?.number)
    model = nil
    r.record("sorted events", log.events.sorted())
}
