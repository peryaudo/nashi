// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether letting go of the result of assign(to:on:) cancels the upstream subscription and ends the assignment.
// The public set observes the same behavior with other inputs in assign_method_release_cancels.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_method_release_cancels_other(_ r: Recorder) {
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
    let manual = Manual<String, Never>(log)
    let target = Target()
    var cancellable: AnyCancellable? = manual.assign(to: \Target.label, on: target)
    manual.send("p")
    withExtendedLifetime(cancellable) { log.events.append("held") }
    cancellable = nil
    log.events.append("released")
    manual.send("q")
    r.record("events", log.events)
    r.record("value", target.label)
    r.record("sets", target.sets)
}
