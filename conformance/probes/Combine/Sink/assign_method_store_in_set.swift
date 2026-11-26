// SPDX-License-Identifier: Apache-2.0
// The result of assign(to:on:) stored in a set keeps the assignment until the set lets it go.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_method_store_in_set(_ r: Recorder) {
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
    final class Target {
        var number = 0 { didSet { sets += 1 } }
        var label = "" { didSet { sets += 1 } }
        var maybe: Int? = nil
        var sets = 0
    }
    let log = Log()
    let manual = Manual<Int, Never>(log)
    let target = Target()
    var bag = Set<AnyCancellable>()
    manual.assign(to: \Target.number, on: target).store(in: &bag)
    manual.send(4)
    r.record("stored", bag.count)
    bag.removeAll()
    manual.send(9)
    r.record("events", log.events)
    r.record("value", target.number)
    r.record("sets", target.sets)
}
