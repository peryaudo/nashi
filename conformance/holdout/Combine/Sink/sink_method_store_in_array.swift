// SPDX-License-Identifier: Apache-2.0
// The result of sink(receiveCompletion:receiveValue:) stored in a set keeps the stream until the set lets it go.
// The public set observes the same behavior with other inputs in sink_method_store_in_set.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_method_store_in_array(_ r: Recorder) {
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
    struct Failed: Error, Equatable {
        var code: Int
    }
    final class Manual<Output, Failure: Error>: Publisher {
        let log: Log
        var subscribers: [AnySubscriber<Output, Failure>] = []
        var types: [String] = []
        init(_ log: Log) {
            self.log = log
        }
        func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
            types.append("\(S.self)")
            subscribers.append(AnySubscriber(subscriber))
            subscriber.receive(subscription: Sn(log, "upstream"))
        }
        func send(_ value: Output) {
            for subscriber in subscribers { _ = subscriber.receive(value) }
        }
        func send(completion: Subscribers.Completion<Failure>) {
            for subscriber in subscribers { subscriber.receive(completion: completion) }
        }
    }
    func name<Failure: Error>(_ completion: Subscribers.Completion<Failure>) -> String {
        switch completion {
        case .finished: return "finished"
        case .failure(let error): return "failure \(error)"
        }
    }
    let log = Log()
    let manual = Manual<String, Failed>(log)
    var bag = [AnyCancellable]()
    manual.sink(receiveCompletion: { log.events.append(name($0)) }, receiveValue: { log.events.append("value \($0)") }).store(in: &bag)
    manual.send("a")
    log.events.append("stored \(bag.count)")
    bag.removeAll()
    log.events.append("emptied")
    manual.send("b")
    r.record("events", log.events)
}
