// SPDX-License-Identifier: Apache-2.0
// Documented: == of Retry over an Equatable upstream (a sequence publisher through the operator, and a Just through the initializer): equal upstreams and counts give true, other counts or upstreams false, nil and nil true, nil and 0 false, and != the opposite.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_Retry_equal_documented(_ r: Recorder) {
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
            if let oops = error as? Oops { return "\(oops)" }
            if let other = error as? Other { return "Other.\(other)" }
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
    final class Link: Subscription {
        let log: Log
        let label: String
        init(_ log: Log, _ label: String) {
            self.log = log
            self.label = label
        }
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
        let handsOver: Bool
        var links: [Link] = []
        var handed: [Int: Int] = [:]
        var values: [(Output) -> Subscribers.Demand] = []
        var completions: [(Subscribers.Completion<Failure>) -> Void] = []
        var handovers: [(any Subscription) -> Void] = []
        var subscribers: [Any] = []
        var identifiers: [CombineIdentifier] = []
        init(_ log: Log, _ label: String, handsOver: Bool = true) {
            self.log = log
            self.label = label
            self.handsOver = handsOver
        }
        var count: Int { handovers.count }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let k = handovers.count + 1
            log.add("\(label)#\(k) subscribed")
            values.append { subscriber.receive($0) }
            completions.append { subscriber.receive(completion: $0) }
            handovers.append { subscriber.receive(subscription: $0) }
            subscribers.append(subscriber)
            identifiers.append(subscriber.combineIdentifier)
            if handsOver { handOver(k) }
            log.add("\(label)#\(k) subscribe returned")
        }
        func index(_ k: Int?) -> Int? {
            let i = k ?? handovers.count
            if i >= 1 && i <= handovers.count { return i }
            log.add("\(label)#\(i) not subscribed")
            return nil
        }
        func handOver(_ k: Int? = nil) {
            guard let i = index(k) else { return }
            let n = (handed[i] ?? 0) + 1
            handed[i] = n
            let link = Link(log, n == 1 ? "\(label)#\(i)" : "\(label)#\(i).\(n)")
            links.append(link)
            log.add("\(link.label) handed over")
            handovers[i - 1](link)
            log.add("\(link.label) handover returned")
        }
        func send(_ input: Output, to k: Int? = nil) {
            guard let i = index(k) else { return }
            log.add("\(label)#\(i) sends \(input)")
            let more = values[i - 1](input)
            log.add("\(label)#\(i) got back \(Text.demand(more))")
        }
        func send(completion end: Subscribers.Completion<Failure>, to k: Int? = nil) {
            guard let i = index(k) else { return }
            log.add("\(label)#\(i) sends \(Text.completion(end))")
            completions[i - 1](end)
            log.add("\(label)#\(i) end returned")
        }
        func finish(to k: Int? = nil) {
            send(completion: .finished, to: k)
        }
        func fail(_ error: Failure, to k: Int? = nil) {
            send(completion: .failure(error), to: k)
        }
        func link(_ n: Int) -> Link? {
            if n >= 1 && n <= links.count { return links[n - 1] }
            return nil
        }
        func subscriber(_ k: Int) -> Any? {
            if k >= 1 && k <= subscribers.count { return subscribers[k - 1] }
            return nil
        }
        func identifier(_ k: Int) -> CombineIdentifier? {
            if k >= 1 && k <= identifiers.count { return identifiers[k - 1] }
            return nil
        }
    }
    final class Pool<Failure: Error> {
        let log: Log
        let names: [String]
        let handsOver: Bool
        var made: [Source<Int, Failure>] = []
        init(_ log: Log, _ names: [String] = ["new"], handsOver: Bool = true) {
            self.log = log
            self.names = names
            self.handsOver = handsOver
        }
        func next() -> Source<Int, Failure> {
            let label = made.count < names.count ? names[made.count] : "new\(made.count + 1)"
            let source = Source<Int, Failure>(log, label, handsOver: handsOver)
            made.append(source)
            return source
        }
        func at(_ k: Int) -> Source<Int, Failure>? {
            if k >= 1 && k <= made.count { return made[k - 1] }
            log.add("replacement \(k) not made")
            return nil
        }
        func send(_ value: Int, _ k: Int = 1) {
            at(k)?.send(value)
        }
        func finish(_ k: Int = 1) {
            at(k)?.finish()
        }
        func fail(_ error: Failure, _ k: Int = 1) {
            at(k)?.fail(error)
        }
        func handOver(_ k: Int = 1) {
            at(k)?.handOver()
        }
    }
    func replacing<G: Error>(_ log: Log, _ pool: Pool<G>) -> (Oops) -> Source<Int, G> {
        return { error in
            log.add("handler \(Text.error(error))")
            return pool.next()
        }
    }
    func tryReplacing<G: Error>(_ log: Log, _ pool: Pool<G>, _ thrown: @escaping (Oops) -> (any Error)? = { _ in nil }) -> (Oops) throws -> Source<Int, G> {
        return { error in
            log.add("handler \(Text.error(error))")
            if let failure = thrown(error) {
                log.add("handler throws \(Text.error(failure))")
                throw failure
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
            if self.subscription == nil { self.subscription = subscription }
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
            log.add("\(name) request returned")
        }
        func cancel() {
            log.add("\(name) cancels")
            guard let subscription else {
                log.add("\(name) has no subscription")
                return
            }
            subscription.cancel()
            log.add("\(name) cancel returned")
        }
    }
    @discardableResult
    func attach<P: Publisher>(_ publisher: P, _ log: Log, _ name: String = "subscriber", initial: Subscribers.Demand? = nil, returns: [Subscribers.Demand] = [], otherwise: Subscribers.Demand = .none) -> Sub<P.Output, P.Failure> {
        let subscriber = Sub<P.Output, P.Failure>(log, name, initial: initial, returns: returns, otherwise: otherwise)
        publisher.subscribe(subscriber)
        log.add("\(name) attached")
        return subscriber
    }
    func sinkInto<P: Publisher>(_ publisher: P, _ log: Log) -> AnyCancellable {
        return publisher.sink(receiveCompletion: { log.add("sink \(Text.completion($0))") }, receiveValue: { log.add("sink value \($0)") })
    }
    struct Tagged: Publisher, Equatable {
        typealias Output = Int
        typealias Failure = Oops
        let tag: Int
        let log: Log
        static func == (lhs: Tagged, rhs: Tagged) -> Bool {
            return lhs.tag == rhs.tag
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Oops {
            log.add("tagged \(tag) subscribed")
            Empty<Int, Oops>().receive(subscriber: subscriber)
        }
    }
    final class Counting<U: Publisher>: Publisher {
        typealias Output = U.Output
        typealias Failure = U.Failure
        let upstream: U
        var count = 0
        init(_ upstream: U) {
            self.upstream = upstream
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == U.Output, S.Failure == U.Failure {
            count += 1
            upstream.receive(subscriber: subscriber)
        }
    }
    final class Counter {
        var n = 0
    }
    final class Holder {
        var subscription: (any Subscription)?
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
    typealias R = Publishers.Retry<Publishers.Sequence<[Int], Never>>
    let one: R = [1, 2].publisher.retry(1)
    let oneAgain: R = [1, 2].publisher.retry(1)
    let two: R = [1, 2].publisher.retry(2)
    let zero: R = [1, 2].publisher.retry(0)
    let three: R = [1, 2].publisher.retry(3)
    let huge: R = [1, 2].publisher.retry(Int.max)
    let otherUpstream: R = [1, 3].publisher.retry(1)
    let none = R(upstream: [1, 2].publisher, retries: nil)
    let noneAgain = R(upstream: [1, 2].publisher, retries: nil)
    let zeroInit = R(upstream: [1, 2].publisher, retries: 0)
    r.record("same", one == oneAgain)
    r.record("1 and 2", one == two)
    r.record("0 and 1", zero == one)
    r.record("3 and Int.max", three == huge)
    r.record("other upstream", one == otherUpstream)
    r.record("nil and nil", none == noneAgain)
    r.record("nil and 0", none == zeroInit)
    r.record("not same", one != oneAgain)
    r.record("not 1 and 2", one != two)
    r.record("not nil and 0", none != zeroInit)
    let justOne = Publishers.Retry(upstream: Just(1), retries: 1)
    r.record("just same", justOne == Publishers.Retry(upstream: Just(1), retries: 1))
    r.record("just 1 and 2", justOne == Publishers.Retry(upstream: Just(1), retries: 2))
    r.record("just other upstream", justOne == Publishers.Retry(upstream: Just(2), retries: 1))
}
