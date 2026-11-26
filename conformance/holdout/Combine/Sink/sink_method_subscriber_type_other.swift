// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: which subscriber sink(receiveCompletion:receiveValue:) hands to the publisher.
// The public set observes the same behavior with other inputs in sink_method_subscriber_type.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_method_subscriber_type_other(_ r: Recorder) {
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
    let cancellable = manual.sink(receiveCompletion: { log.events.append(name($0)) }, receiveValue: { log.events.append("value \($0)") })
    r.record("types", manual.types)
    r.record("descriptions", manual.subscribers.map { $0.description })
    withExtendedLifetime(cancellable) {}
}
