// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: value of a pending Future<Int, TheError> whose task is cancelled before the fulfilment, then the promise called with 7; from the cancel() on the last step, with a marker before it (memo item V8).
import Combine
import Foundation
import ProbeKit

func probe_Combine_Future_value_cancelled_throwing(_ r: Recorder) {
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

    final class Box: @unchecked Sendable {
        private let lock = NSLock()
        private var outcomes: [String] = []
        private var done = false
        private var isStarted = false
        private var count = 0
        private var neverPromise: ((Result<Int, Never>) -> Void)?
        private var errorPromise: ((Result<Int, TheError>) -> Void)?
        func add(_ outcome: String) {
            lock.lock()
            outcomes.append(outcome)
            lock.unlock()
        }
        func finish() {
            lock.lock()
            done = true
            lock.unlock()
        }
        func start() {
            lock.lock()
            isStarted = true
            lock.unlock()
        }
        func tick() {
            lock.lock()
            count += 1
            lock.unlock()
        }
        func keepNever(_ promise: @escaping (Result<Int, Never>) -> Void) {
            lock.lock()
            count += 1
            neverPromise = promise
            lock.unlock()
        }
        func keepError(_ promise: @escaping (Result<Int, TheError>) -> Void) {
            lock.lock()
            count += 1
            errorPromise = promise
            lock.unlock()
        }
        func fulfilNever(_ result: Result<Int, Never>) {
            lock.lock()
            let promise = neverPromise
            lock.unlock()
            promise?(result)
        }
        func fulfilError(_ result: Result<Int, TheError>) {
            lock.lock()
            let promise = errorPromise
            lock.unlock()
            promise?(result)
        }
        var finished: Bool {
            lock.lock()
            defer { lock.unlock() }
            return done
        }
        var started: Bool {
            lock.lock()
            defer { lock.unlock() }
            return isStarted
        }
        var calls: Int {
            lock.lock()
            defer { lock.unlock() }
            return count
        }
        var hasPromise: Bool {
            lock.lock()
            defer { lock.unlock() }
            return neverPromise != nil || errorPromise != nil
        }
        var results: [String] {
            lock.lock()
            defer { lock.unlock() }
            return outcomes.isEmpty ? ["pending"] : outcomes
        }
    }
    final class Shared<T>: @unchecked Sendable {
        let value: T
        init(_ value: T) {
            self.value = value
        }
    }
    let box = Box()
    let future = Future<Int, TheError> { promise in box.keepError(promise) }
    let shared = Shared(future)
    let task = Task {
        box.start()
        do {
            let value = try await shared.value.value
            box.add("\(value)")
        } catch is CancellationError {
            box.add("cancelled")
        } catch let error as TheError {
            box.add("\(error)")
        } catch {
            box.add("other error")
        }
        box.finish()
    }
    _ = ProbeRunLoop.run(until: { box.started && box.hasPromise }, timeout: 0.2)
    ProbeRunLoop.run(for: 0.05)
    r.record("before cancel", box.results)
    task.cancel()
    _ = ProbeRunLoop.run(until: { box.finished }, timeout: 0.25)
    r.record("after cancel", box.results)
    box.fulfilError(.success(7))
    _ = ProbeRunLoop.run(until: { box.finished }, timeout: 0.25)
    r.record("after the fulfilment", box.results)
}
