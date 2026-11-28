// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: two subscribers of one Catch publisher, each with its own log: a failure of the first subscription calls the closure once and switches only the first; the second still receives the upstream; its failure calls the closure again (memo item C23).
// The public set observes the same behavior with other inputs in catch_two_subscribers.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_catch_two_subscribers_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
        case c
    }
    enum Other: Error, Equatable {
        case x
        case y
    }
    enum Text {
        static func demand(_ demand: Subscribers.Demand) -> String {
            if demand == .unlimited { return "unlimited" }
            return "max \(demand.max ?? -1)"
        }
        static func error(_ error: any Error) -> String {
            if let known = error as? Oops { return "Oops.\(known)" }
            if let known = error as? Other { return "Other.\(known)" }
            return "other"
        }
        static func completion<F: Error>(_ completion: Subscribers.Completion<F>) -> String {
            switch completion {
            case .finished: return "finished"
            case .failure(let failure): return "failure \(error(failure))"
            }
        }
    }
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
        func mark(_ point: String) {
            events.append("-- \(point)")
        }
    }
    final class Counter {
        var count = 0
    }
    final class Link: Subscription, CustomStringConvertible {
        let log: Log
        let label: String
        init(_ log: Log, _ label: String) {
            self.log = log
            self.label = label
        }
        var description: String { label }
        func request(_ demand: Subscribers.Demand) {
            log.add("\(label) request \(Text.demand(demand))")
        }
        func cancel() {
            log.add("\(label) cancel")
        }
    }
    final class Source<Output, Failure: Error>: Publisher {
        let log: Log
        let label: String
        var handsOver: Bool
        var values: [(Output) -> Subscribers.Demand] = []
        var completions: [(Subscribers.Completion<Failure>) -> Void] = []
        var handovers: [(any Subscription) -> Void] = []
        var subscribers: [Any] = []
        var identifiers: [CombineIdentifier] = []
        var handed: [Int] = []
        var links: [Link] = []
        init(_ log: Log, _ label: String, handsOver: Bool = true) {
            self.log = log
            self.label = label
            self.handsOver = handsOver
        }
        var count: Int { subscribers.count }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let number = subscribers.count + 1
            log.add("\(label) subscribed #\(number)")
            values.append { subscriber.receive($0) }
            completions.append { subscriber.receive(completion: $0) }
            handovers.append { subscriber.receive(subscription: $0) }
            subscribers.append(subscriber)
            identifiers.append(subscriber.combineIdentifier)
            handed.append(0)
            if handsOver { handOver(number) }
            log.add("\(label) subscribe #\(number) returned")
        }
        func target(_ number: Int?) -> Int? {
            if subscribers.isEmpty {
                log.add("\(label) has no subscriber")
                return nil
            }
            let chosen = number ?? subscribers.count
            if chosen < 1 || chosen > subscribers.count {
                log.add("\(label)#\(chosen) does not exist")
                return nil
            }
            return chosen
        }
        @discardableResult
        func handOver(_ number: Int? = nil) -> Link? {
            guard let chosen = target(number) else { return nil }
            handed[chosen - 1] += 1
            let name = handed[chosen - 1] == 1 ? "\(label)#\(chosen)" : "\(label)#\(chosen).\(handed[chosen - 1])"
            let link = Link(log, name)
            links.append(link)
            log.add("\(name) handed over")
            handovers[chosen - 1](link)
            log.add("\(name) handover returned")
            return link
        }
        func send(_ input: Output, to number: Int? = nil) {
            guard let chosen = target(number) else { return }
            log.add("\(label)#\(chosen) sends \(input)")
            let more = values[chosen - 1](input)
            log.add("\(label)#\(chosen) got back \(Text.demand(more))")
        }
        func finish(to number: Int? = nil) {
            end(.finished, number)
        }
        func fail(_ error: Failure, to number: Int? = nil) {
            end(.failure(error), number)
        }
        func end(_ completion: Subscribers.Completion<Failure>, _ number: Int?) {
            guard let chosen = target(number) else { return }
            log.add("\(label)#\(chosen) sends \(Text.completion(completion))")
            completions[chosen - 1](completion)
            log.add("\(label)#\(chosen) end returned")
        }
    }
    final class Pool<Failure: Error> {
        let log: Log
        let handsOver: Bool
        var made: [Source<Int, Failure>] = []
        init(_ log: Log, handsOver: Bool = true) {
            self.log = log
            self.handsOver = handsOver
        }
        func next() -> Source<Int, Failure> {
            let source = Source<Int, Failure>(log, made.isEmpty ? "new" : "new\(made.count + 1)", handsOver: handsOver)
            made.append(source)
            return source
        }
        func at(_ k: Int) -> Source<Int, Failure>? {
            if k >= 1 && k <= made.count { return made[k - 1] }
            log.add("replacement \(k) not made")
            return nil
        }
    }
    func catcher<F: Error, G: Error>(_ log: Log, _ pool: Pool<G>) -> (F) -> Source<Int, G> {
        return { failure in
            log.add("handler got \(Text.error(failure))")
            return pool.next()
        }
    }
    func tryCatcher<F: Error, G: Error>(_ log: Log, _ pool: Pool<G>, throwing: @escaping (F) -> (any Error)?) -> (F) throws -> Source<Int, G> {
        return { failure in
            log.add("handler got \(Text.error(failure))")
            if let thrown = throwing(failure) {
                log.add("handler throws \(Text.error(thrown))")
                throw thrown
            }
            return pool.next()
        }
    }
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let name: String
        let initial: Subscribers.Demand?
        var returns: [Subscribers.Demand]
        let otherwise: Subscribers.Demand
        var subscription: (any Subscription)?
        var subscriptions: [any Subscription] = []
        var onValue: ((Input) -> Void)?
        init(_ log: Log, _ name: String, initial: Subscribers.Demand?, returns: [Subscribers.Demand], otherwise: Subscribers.Demand) {
            self.log = log
            self.name = name
            self.initial = initial
            self.returns = returns
            self.otherwise = otherwise
        }
        func receive(subscription: any Subscription) {
            log.add("\(name) gets subscription")
            self.subscription = subscription
            subscriptions.append(subscription)
            if let initial { request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.add("\(name) value \(input)")
            onValue?(input)
            let more = returns.isEmpty ? otherwise : returns.removeFirst()
            if more != .none { log.add("\(name) returns \(Text.demand(more))") }
            return more
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.add("\(name) \(Text.completion(completion))")
        }
        func request(_ demand: Subscribers.Demand) {
            log.add("\(name) requests \(Text.demand(demand))")
            guard let subscription else {
                log.add("\(name) has no subscription")
                return
            }
            subscription.request(demand)
        }
        func cancel() {
            log.add("\(name) cancels")
            guard let subscription else {
                log.add("\(name) has no subscription")
                return
            }
            subscription.cancel()
        }
    }
    @discardableResult
    func attach<P: Publisher>(_ publisher: P, _ log: Log, _ name: String = "sub", initial: Subscribers.Demand? = nil, returns: [Subscribers.Demand] = [], otherwise: Subscribers.Demand = .none) -> Sub<P.Output, P.Failure> {
        let subscriber = Sub<P.Output, P.Failure>(log, name, initial: initial, returns: returns, otherwise: otherwise)
        publisher.subscribe(subscriber)
        return subscriber
    }
    func sinkInto<P: Publisher>(_ publisher: P, _ log: Log) -> AnyCancellable {
        return publisher.sink(receiveCompletion: { log.add("sink \(Text.completion($0))") }, receiveValue: { log.add("sink value \($0)") })
    }
    func describe(_ r: Recorder, _ prefix: String, _ wrapped: Any?) {
        r.record("\(prefix) exists", wrapped != nil)
        guard let value = wrapped else { return }
        r.record("\(prefix) is Subscription", value is any Subscription)
        r.record("\(prefix) is Cancellable", value is any Cancellable)
        r.record("\(prefix) is CustomStringConvertible", value is any CustomStringConvertible)
        r.record("\(prefix) text", (value as? any CustomStringConvertible)?.description ?? "<none>")
        let mirror = (value as? any CustomReflectable)?.customMirror
        r.record("\(prefix) has custom mirror", mirror != nil)
        r.record("\(prefix) mirror labels", mirror.map { $0.children.map { $0.label ?? "<nil>" } } ?? [])
        r.record("\(prefix) mirror displayStyle", mirror.flatMap { $0.displayStyle.map { "\($0)" } } ?? "nil")
        let shown = (value as? any CustomPlaygroundDisplayConvertible)?.playgroundDescription
        r.record("\(prefix) has playground description", shown != nil)
        r.record("\(prefix) playground text", (shown as? String) ?? "<none>")
    }
    let log = Log()
    let first = Log()
    let second = Log()
    let up = Source<Int, Oops>(log, "up")
    let pool = Pool<Oops>(log)
    let handler: (Oops) -> Source<Int, Oops> = catcher(log, pool)
    let publisher = up.catch(handler)
    let sub1 = attach(publisher, first, "first", initial: .unlimited)
    let sub2 = attach(publisher, second, "second", initial: .unlimited)
    up.fail(.b, to: 1)
    log.mark("first failed")
    up.send(4, to: 2)
    pool.at(1)?.send(31)
    up.fail(.c, to: 2)
    log.mark("second failed")
    pool.at(2)?.send(32)
    r.record("replacements made", pool.made.count)
    r.record("first", first.events)
    r.record("second", second.events)
    r.record("upstream and closure", log.events)
    withExtendedLifetime((sub1, sub2)) {}
}
