// SPDX-License-Identifier: Apache-2.0
// Letting go of the result of sink(receiveValue:) cancels the upstream subscription.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_value_method_release_cancels(_ r: Recorder) {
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
    let log = Log()
    let manual = Manual<Int, Never>(log)
    var cancellable: AnyCancellable? = manual.sink(receiveValue: { log.events.append("value \($0)") })
    manual.send(3)
    withExtendedLifetime(cancellable) { log.events.append("held") }
    cancellable = nil
    log.events.append("released")
    manual.send(4)
    r.record("events", log.events)
}
