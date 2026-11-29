// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an AsyncPublisher iterator made and read once by one task, handed through a lock-guarded box, and read again by a second task: the outcomes and the upstream log (memo item I4).
import Combine
import Foundation
import ProbeKit

func probe_Combine_AsyncValues_iterator_between_tasks(_ r: Recorder) {
    enum TheError: Error, Equatable {
        case first
        case second
    }
    enum Text {
        static func value(_ value: Int?) -> String {
            guard let value else { return "nil" }
            return "\(value)"
        }
        static func error(_ error: any Error) -> String {
            if error is CancellationError { return "cancelled" }
            switch error as? TheError {
            case .first?: return "throw first"
            case .second?: return "throw second"
            case nil: return "throw other"
            }
        }
    }
    final class Log: @unchecked Sendable {
        private let lock = NSLock()
        private var items: [String] = []
        func add(_ item: String) {
            lock.lock()
            items.append(item)
            lock.unlock()
        }
        var entries: [String] {
            lock.lock()
            defer { lock.unlock() }
            return items
        }
        var count: Int {
            return entries.count
        }
        func count(_ prefix: String) -> Int {
            return entries.filter { $0.hasPrefix(prefix) }.count
        }
        func has(_ item: String) -> Bool {
            return entries.contains(item)
        }
    }
    final class Gate: @unchecked Sendable {
        private let lock = NSLock()
        private var permits = 0
        private var arrived = 0
        private var waiter: CheckedContinuation<Void, Never>?
        func pass() async {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                lock.lock()
                arrived += 1
                if permits > 0 {
                    permits -= 1
                    lock.unlock()
                    continuation.resume()
                } else {
                    waiter = continuation
                    lock.unlock()
                }
            }
        }
        func open() {
            lock.lock()
            if let waiter {
                self.waiter = nil
                lock.unlock()
                waiter.resume()
            } else {
                permits += 1
                lock.unlock()
            }
        }
        var arrivals: Int {
            lock.lock()
            defer { lock.unlock() }
            return arrived
        }
    }
    final class Shared<T>: @unchecked Sendable {
        let value: T
        init(_ value: T) {
            self.value = value
        }
    }
    final class Slot<T>: @unchecked Sendable {
        private let lock = NSLock()
        private var stored: T?
        init(_ value: T? = nil) {
            stored = value
        }
        func put(_ value: T) {
            lock.lock()
            stored = value
            lock.unlock()
        }
        func take() -> T? {
            lock.lock()
            defer { lock.unlock() }
            let value = stored
            stored = nil
            return value
        }
    }
    final class Weak<T: AnyObject> {
        weak var value: T?
    }
    final class Link: Subscription, @unchecked Sendable {
        let onRequest: (Subscribers.Demand) -> Void
        let onCancel: () -> Void
        init(_ onRequest: @escaping (Subscribers.Demand) -> Void, _ onCancel: @escaping () -> Void) {
            self.onRequest = onRequest
            self.onCancel = onCancel
        }
        func request(_ demand: Subscribers.Demand) {
            onRequest(demand)
        }
        func cancel() {
            onCancel()
        }
    }
    final class Upstream<Failure: Error>: Publisher, @unchecked Sendable {
        typealias Output = Int
        let log = Log()
        private let lock = NSLock()
        private var late = false
        private var keep = true
        private var describe = false
        private var kept: [AnySubscriber<Int, Failure>] = []
        private var facts: [[String: Bool]] = []
        private var ids: [CombineIdentifier] = []
        private var texts: [String] = []
        private var labels: [[String]] = []
        private var answers: [Int]?
        private var pending = 0
        private var sending = false
        private var over = false
        init(answering answers: [Int]? = nil, late: Bool = false, keep: Bool = true, describe: Bool = false) {
            self.answers = answers
            self.late = late
            self.keep = keep
            self.describe = describe
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Failure {
            log.add("subscribe")
            let fact: [String: Bool] = [
                "AnySubscriber": S.self == AnySubscriber<Int, Failure>.self,
                "object": type(of: subscriber as Any) is AnyClass,
                "Cancellable": subscriber is Cancellable,
                "CustomStringConvertible": subscriber is CustomStringConvertible,
                "CustomReflectable": subscriber is CustomReflectable,
                "CustomPlaygroundDisplayConvertible": subscriber is CustomPlaygroundDisplayConvertible,
            ]
            lock.lock()
            facts.append(fact)
            ids.append(subscriber.combineIdentifier)
            if describe {
                texts.append((subscriber as? CustomStringConvertible)?.description ?? "not CustomStringConvertible")
                labels.append(Mirror(reflecting: subscriber).children.map { $0.label ?? "nil" })
            }
            if keep {
                kept.append(AnySubscriber(subscriber))
            }
            let late = self.late
            lock.unlock()
            if !late {
                subscriber.receive(subscription: link(log))
            }
        }
        private func link(_ log: Log) -> Link {
            return Link({ [weak self] demand in
                log.add("request \(demand)")
                self?.answer(demand)
            }, {
                log.add("cancel")
            })
        }
        private func answer(_ demand: Subscribers.Demand) {
            lock.lock()
            if answers == nil {
                lock.unlock()
                return
            }
            pending += demand.max ?? 1_000_000
            if sending {
                lock.unlock()
                return
            }
            sending = true
            lock.unlock()
            while true {
                lock.lock()
                guard !over, let first = kept.first, var list = answers else {
                    sending = false
                    lock.unlock()
                    return
                }
                if list.isEmpty {
                    over = true
                    sending = false
                    lock.unlock()
                    first.receive(completion: .finished)
                    return
                }
                if pending == 0 {
                    sending = false
                    lock.unlock()
                    return
                }
                pending -= 1
                let value = list.removeFirst()
                answers = list
                lock.unlock()
                let more = first.receive(value)
                lock.lock()
                pending += more.max ?? 1_000_000
                lock.unlock()
            }
        }
        private func subscriber(_ index: Int) -> AnySubscriber<Int, Failure>? {
            lock.lock()
            defer { lock.unlock() }
            return index < kept.count ? kept[index] : nil
        }
        func hand(_ index: Int = 0, into log: Log? = nil) -> Bool {
            guard let subscriber = subscriber(index) else { return false }
            subscriber.receive(subscription: link(log ?? self.log))
            return true
        }
        func send(_ value: Int, _ index: Int = 0) -> String {
            guard let subscriber = subscriber(index) else { return "no subscriber" }
            return "\(subscriber.receive(value))"
        }
        func finish(_ index: Int = 0) -> Bool {
            guard let subscriber = subscriber(index) else { return false }
            subscriber.receive(completion: .finished)
            return true
        }
        func fail(_ error: Failure, _ index: Int = 0) -> Bool {
            guard let subscriber = subscriber(index) else { return false }
            subscriber.receive(completion: .failure(error))
            return true
        }
        func release() {
            lock.lock()
            let dropped = kept
            kept = []
            lock.unlock()
            _ = dropped
        }
        var subscriberFacts: [[String: Bool]] {
            lock.lock()
            defer { lock.unlock() }
            return facts
        }
        var identifiers: [CombineIdentifier] {
            lock.lock()
            defer { lock.unlock() }
            return ids
        }
        var descriptions: [String] {
            lock.lock()
            defer { lock.unlock() }
            return texts
        }
        var mirrorLabels: [[String]] {
            lock.lock()
            defer { lock.unlock() }
            return labels
        }
    }
    enum Step {
        static func next<P: Publisher>(_ iterator: inout AsyncPublisher<P>.Iterator, _ log: Log) async where P.Output == Int, P.Failure == Never {
            log.add(Text.value(await iterator.next()))
        }
        static func next<P: Publisher>(_ iterator: inout AsyncThrowingPublisher<P>.Iterator, _ log: Log) async where P.Output == Int {
            do {
                log.add(Text.value(try await iterator.next()))
            } catch {
                log.add(Text.error(error))
            }
        }
        static func watched<P: Publisher>(_ publisher: P, _ log: Log) -> Publishers.HandleEvents<P> {
            return publisher.handleEvents(receiveSubscription: { _ in log.add("subscription") },
                                          receiveCancel: { log.add("cancel") },
                                          receiveRequest: { log.add("request \($0)") })
        }
    }
    final class Run {
        let gate = Gate()
        var task: Task<Void, Never>?
        func wait(_ condition: () -> Bool) -> Bool {
            return ProbeRunLoop.run(until: condition, timeout: 0.3)
        }
    }
    let run = Run()
    let gate = run.gate
    func halt(_ step: String, _ logs: [(String, Log)]) {
        r.record("timed out at", step)
        for (key, log) in logs {
            r.record(key + " at the timeout", log.entries + ["pending"])
        }
        run.task?.cancel()
        gate.open()
    }

    let up = Upstream<Never>()
    let out = Log()
    let box = Slot<AsyncPublisher<Upstream<Never>>.Iterator>()
    run.task = Task {
        do {
            var iterator = up.values.makeAsyncIterator()
            await Step.next(&iterator, out)
            box.put(iterator)
        }
        out.add("first task done")
    }
    guard run.wait({ up.log.count("request") >= 1 }) else {
        return halt("the first request", [("upstream", up.log), ("outcomes", out)])
    }
    r.record("first returned demand", up.send(7))
    guard run.wait({ out.has("first task done") }) else {
        return halt("the end of the first task", [("upstream", up.log), ("outcomes", out)])
    }
    r.record("upstream between the tasks", up.log.entries)
    run.task = Task {
        do {
            if var iterator = box.take() {
                await Step.next(&iterator, out)
                await gate.pass()
            }
        }
        out.add("done")
    }
    guard run.wait({ up.log.count("request") >= 2 }) else {
        return halt("the second request", [("upstream", up.log), ("outcomes", out)])
    }
    r.record("second returned demand", up.send(8))
    guard run.wait({ gate.arrivals >= 1 }) else {
        return halt("the second task at the gate", [("upstream", up.log), ("outcomes", out)])
    }
    r.record("outcomes while held", out.entries)
    r.record("upstream while held", up.log.entries)
    gate.open()
    guard run.wait({ out.has("done") }) else {
        return halt("the end of the second task", [("upstream", up.log), ("outcomes", out)])
    }
    r.record("outcomes", out.entries)
    guard run.wait({ up.log.entries.last == "cancel" }) else {
        return halt("the cancel", [("upstream", up.log)])
    }
    r.record("upstream", up.log.entries)
}
