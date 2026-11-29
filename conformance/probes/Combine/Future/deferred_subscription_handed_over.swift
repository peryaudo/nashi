// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what the downstream receives as its subscription once the inner hands one over: the inner's own or a wrapper (memo item D5).
import Combine
import ProbeKit

func probe_Combine_Future_deferred_subscription_handed_over(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    enum Text {
        static func demand(_ demand: Subscribers.Demand) -> String {
            if demand == .unlimited { return "unlimited" }
            return "max \(demand.max ?? -1)"
        }
        static func completion<F: Error>(_ completion: Subscribers.Completion<F>) -> String {
            switch completion {
            case .finished: return "finished"
            case .failure(let error): return "failure \(error)"
            }
        }
    }
    final class Env {
        var label = "start"
        var entries: [(String, CombineIdentifier)] = []
        func add(_ name: String, _ id: CombineIdentifier) {
            entries.append((name, id))
        }
        func name(_ id: CombineIdentifier) -> String {
            for entry in entries where entry.1 == id {
                return entry.0
            }
            return "other"
        }
    }
    final class Log {
        let env: Env
        var events: [String] = []
        init(_ env: Env) {
            self.env = env
        }
        func add(_ line: String) {
            events.append("[\(env.label)] \(line)")
        }
    }
    final class Counter {
        var value = 0
    }
    final class Flag {
        var value = false
    }
    final class Token {
        let flag: Flag
        init(_ flag: Flag) {
            self.flag = flag
        }
        deinit {
            flag.value = true
        }
    }
    final class Bag<T> {
        var items: [T] = []
    }
    final class Slot<T> {
        var value: T?
    }
    final class WeakRef<T: AnyObject> {
        weak var value: T?
    }
    final class Kept<Output, Failure: Error> {
        var promise: ((Result<Output, Failure>) -> Void)?
        var calls = 0
        var inside: [Result<Output, Failure>] = []
        var keep = true
        func make() -> Future<Output, Failure> {
            return Future { promise in
                self.calls += 1
                for result in self.inside {
                    promise(result)
                }
                if self.keep {
                    self.promise = promise
                }
            }
        }
        func call(_ result: Result<Output, Failure>) {
            promise?(result)
        }
    }
    final class Down<Input, Failure: Error>: Subscriber {
        let log: Log
        let name: String
        var subscription: (any Subscription)?
        var subscriptions = 0
        var initial: Subscribers.Demand?
        var answer: Subscribers.Demand = .none
        var keepSubscription = true
        var onSubscription: ((any Subscription) -> Void)?
        var onValue: ((Input) -> Void)?
        var flag: Flag?
        init(_ env: Env, _ name: String, _ initial: Subscribers.Demand? = nil) {
            self.log = Log(env)
            self.name = name
            self.initial = initial
            env.add(name, combineIdentifier)
        }
        deinit {
            flag?.value = true
        }
        func receive(subscription: any Subscription) {
            subscriptions += 1
            log.add("subscription")
            if keepSubscription {
                self.subscription = subscription
            }
            onSubscription?(subscription)
            if let initial {
                log.add("request \(Text.demand(initial))")
                subscription.request(initial)
            }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.add("value \(input)")
            onValue?(input)
            return answer
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.add(Text.completion(completion))
        }
        func request(_ demand: Subscribers.Demand) {
            guard let subscription else {
                log.add("no subscription to request \(Text.demand(demand)) on")
                return
            }
            log.add("request \(Text.demand(demand))")
            subscription.request(demand)
        }
        func cancel() {
            guard let subscription else {
                log.add("no subscription to cancel")
                return
            }
            log.add("cancel")
            subscription.cancel()
        }
    }
    final class InnerSub: Subscription {
        let log: Log
        let name: String
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func request(_ demand: Subscribers.Demand) {
            log.add("\(name) request \(Text.demand(demand))")
        }
        func cancel() {
            log.add("\(name) cancel")
        }
    }
    final class Inner: Publisher {
        typealias Output = Int
        typealias Failure = TheError
        let log: Log
        let env: Env
        let name: String
        var keep = true
        var flag: Flag?
        var subscribers: [AnySubscriber<Int, TheError>] = []
        var handed: [InnerSub] = []
        init(_ log: Log, _ env: Env, _ name: String) {
            self.log = log
            self.env = env
            self.name = name
        }
        deinit {
            flag?.value = true
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == TheError {
            let kind = subscriber is AnySubscriber<Int, TheError> ? "AnySubscriber" : "not AnySubscriber"
            log.add("\(name) receive(subscriber:) \(kind), \(env.name(subscriber.combineIdentifier))")
            if keep {
                subscribers.append(AnySubscriber(subscriber))
            }
        }
        func handOver(_ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber #\(index)")
                return
            }
            let sub = InnerSub(log, "\(name) subscription \(handed.count)")
            env.add(sub.name, sub.combineIdentifier)
            handed.append(sub)
            log.add("\(name) hands over \(sub.name)")
            subscribers[index].receive(subscription: sub)
        }
        func send(_ value: Int, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber #\(index)")
                return
            }
            log.add("\(name) sends \(value)")
            let demand = subscribers[index].receive(value)
            log.add("\(name) gets back \(Text.demand(demand))")
        }
        func complete(_ completion: Subscribers.Completion<TheError>, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber #\(index)")
                return
            }
            log.add("\(name) sends \(Text.completion(completion))")
            subscribers[index].receive(completion: completion)
        }
    }
    let env = Env()
    func at(_ label: String) {
        env.label = label
    }
    func counting(_ joint: Log, _ made: Bag<Inner>) -> Deferred<Inner> {
        return Deferred {
            joint.add("create")
            let inner = Inner(joint, env, "inner \(made.items.count + 1)")
            made.items.append(inner)
            return inner
        }
    }
    func sinkInto<P: Publisher>(_ publisher: P, _ log: Log) -> AnyCancellable {
        return publisher.sink(receiveCompletion: { log.add(Text.completion($0)) }, receiveValue: { log.add("value \($0)") })
    }
    func describe(_ key: String, _ subscription: (any Subscription)?) {
        guard let subscription else {
            r.record(key + " present", false)
            return
        }
        r.record(key + " present", true)
        r.record(key + " is an object", type(of: subscription as Any) is AnyClass)
        r.record(key + " description", String(describing: subscription))
        r.record(key + " is CustomStringConvertible", subscription is CustomStringConvertible)
        r.record(key + " is CustomPlaygroundDisplayConvertible", subscription is CustomPlaygroundDisplayConvertible)
        if let reflectable = subscription as? CustomReflectable {
            r.record(key + " is CustomReflectable", true)
            r.record(key + " mirror labels", reflectable.customMirror.children.map { $0.label ?? "nil" })
        } else {
            r.record(key + " is CustomReflectable", false)
            r.record(key + " mirror labels", Mirror(reflecting: subscription).children.map { $0.label ?? "nil" })
        }
    }
    let joint = Log(env)
    let made = Bag<Inner>()
    let deferred = counting(joint, made)
    let d = Down<Int, TheError>(env, "down")
    deferred.subscribe(d)
    made.items.first?.handOver()
    if let subscription = d.subscription {
        r.record("subscription is named", env.name(subscription.combineIdentifier))
    } else {
        r.record("subscription is named", "none")
    }
    if let subscription = d.subscription, subscription is InnerSub {
        // The probe's own local class: its description holds an address that differs between runs.
        r.record("subscription is the probe's InnerSub", true)
        r.record("subscription is an object", type(of: subscription as Any) is AnyClass)
    } else {
        r.record("subscription is the probe's InnerSub", false)
        describe("subscription", d.subscription)
    }
}
