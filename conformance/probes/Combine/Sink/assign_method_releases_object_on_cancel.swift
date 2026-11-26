// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether cancel() on the result of assign(to:on:) lets go of the object while the publisher still holds the subscriber.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_method_releases_object_on_cancel(_ r: Recorder) {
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
    weak var weakTarget: Target?
    func attach() -> AnyCancellable {
        let target = Target()
        weakTarget = target
        return manual.assign(to: \Target.number, on: target)
    }
    let cancellable = attach()
    r.record("alive while attached", weakTarget != nil)
    cancellable.cancel()
    r.record("alive after", weakTarget != nil)
    withExtendedLifetime(cancellable) {}
}
