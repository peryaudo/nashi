// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two upstream publishers assigned to one property both set it, and whether both are cancelled with the object.
// The public set observes the same behavior with other inputs in assign_to_two_upstreams.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_two_upstreams_other(_ r: Recorder) {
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
    let first = Manual<String>(log, "first")
    let second = Manual<String>(log, "second")
    var model: Model? = Model("x")
    first.assign(to: &model!.$number)
    second.assign(to: &model!.$number)
    first.send("y")
    r.record("after first", model?.number)
    second.send("z")
    r.record("after second", model?.number)
    first.send("w")
    r.record("after first again", model?.number)
    model = nil
    r.record("sorted events", log.events.sorted())
}
