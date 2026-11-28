// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether flatMap finishes its subscriber at once when the upstream finishes while an inner publisher has been subscribed to and has not handed over a subscription, or only when that inner publisher has finished, what it is asked for when it hands over its subscription, and the same with a second inner publisher that did hand over its subscription (memo item F40).
// The public set observes the same behavior with other inputs in flat_map_upstream_end_pending_inner.
import Combine
import ProbeKit

func probe_Combine_Flattening_flat_map_upstream_end_pending_inner_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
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
    final class Log {
        var events: [String] = []
        let witness: Log?
        init(witness: Log? = nil) {
            self.witness = witness
        }
        func add(_ line: String) {
            if let witness {
                events.append("\(line) @\(witness.events.count)")
            } else {
                events.append(line)
            }
        }
        func mark(_ point: String) {
            events.append("-- \(point)")
        }
    }
    final class Link: Subscription, CustomStringConvertible {
        let log: Log
        let label: String
        var onRequest: ((Subscribers.Demand) -> Void)?
        init(_ log: Log, _ label: String) {
            self.log = log
            self.label = label
        }
        var description: String { label }
        func request(_ demand: Subscribers.Demand) {
            log.add("\(label) request \(Text.demand(demand))")
            onRequest?(demand)
        }
        func cancel() {
            log.add("\(label) cancel")
        }
    }
    final class Source<Output, Failure: Error>: Publisher, CustomStringConvertible {
        let log: Log
        let label: String
        let handsOver: Bool
        var onRequest: ((Subscribers.Demand) -> Void)?
        var links: [Link] = []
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
        var description: String { label }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            log.add("\(label) subscribed")
            values.append { subscriber.receive($0) }
            completions.append { subscriber.receive(completion: $0) }
            handovers.append { subscriber.receive(subscription: $0) }
            subscribers.append(subscriber)
            identifiers.append(subscriber.combineIdentifier)
            if handsOver { handOver() }
        }
        func handOver(to index: Int? = nil) {
            guard !handovers.isEmpty else {
                log.add("\(label) has no subscriber")
                return
            }
            let link = Link(log, links.isEmpty ? label : "\(label)#\(links.count + 1)")
            link.onRequest = onRequest
            links.append(link)
            log.add("\(link.label) handed over")
            handovers[index ?? handovers.count - 1](link)
        }
        func send(_ input: Output, to index: Int? = nil) {
            log.add("\(label) sends \(input)")
            guard !values.isEmpty else {
                log.add("\(label) has no subscriber")
                return
            }
            let more = values[index ?? values.count - 1](input)
            log.add("\(label) got back \(Text.demand(more))")
        }
        func send(completion end: Subscribers.Completion<Failure>, to index: Int? = nil) {
            log.add("\(label) sends \(Text.completion(end))")
            guard !completions.isEmpty else {
                log.add("\(label) has no subscriber")
                return
            }
            completions[index ?? completions.count - 1](end)
            log.add("\(label) end returned")
        }
    }
    final class Pool<Failure: Error> {
        let log: Log
        let handsOver: Bool
        let witness: Log?
        var made: [Source<Int, Failure>] = []
        init(_ log: Log, handsOver: Bool = true, witness: Log? = nil) {
            self.log = log
            self.handsOver = handsOver
            self.witness = witness
        }
        func next() -> Source<Int, Failure> {
            let own = witness.map { Log(witness: $0) } ?? log
            let source = Source<Int, Failure>(own, "in\(made.count + 1)", handsOver: handsOver)
            made.append(source)
            return source
        }
        func recordEach(_ r: Recorder, _ prefix: String = "") {
            for source in made {
                r.record("\(prefix)\(source.label)", source.log.events)
            }
        }
        func inner(_ k: Int) -> Source<Int, Failure>? {
            if k >= 1 && k <= made.count { return made[k - 1] }
            log.add("in\(k) not made")
            return nil
        }
        func send(_ k: Int, _ value: Int) {
            inner(k)?.send(value)
        }
        func finish(_ k: Int) {
            inner(k)?.send(completion: .finished)
        }
        func fail(_ k: Int, _ error: Failure) {
            inner(k)?.send(completion: .failure(error))
        }
        func handOver(_ k: Int) {
            inner(k)?.handOver()
        }
    }
    func transformer<F: Error>(_ log: Log, _ pool: Pool<F>) -> (Int) -> Source<Int, F> {
        return { x in
            log.add("transform \(x)")
            return pool.next()
        }
    }
    final class Sub<Input, Failure: Error>: Subscriber, CustomStringConvertible {
        let log: Log
        let name: String
        let initial: Subscribers.Demand?
        var returns: [Subscribers.Demand]
        let otherwise: Subscribers.Demand
        var subscription: (any Subscription)?
        var onValue: ((Input) -> Void)?
        init(_ log: Log, _ name: String, initial: Subscribers.Demand?, returns: [Subscribers.Demand], otherwise: Subscribers.Demand) {
            self.log = log
            self.name = name
            self.initial = initial
            self.returns = returns
            self.otherwise = otherwise
        }
        var description: String { name }
        func receive(subscription: any Subscription) {
            log.add("\(name) gets subscription")
            self.subscription = subscription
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
    func attach<P: Publisher>(_ publisher: P, _ log: Log, _ name: String = "subscriber", initial: Subscribers.Demand? = .unlimited, returns: [Subscribers.Demand] = [], otherwise: Subscribers.Demand = .none) -> Sub<P.Output, P.Failure> {
        let subscriber = Sub<P.Output, P.Failure>(log, name, initial: initial, returns: returns, otherwise: otherwise)
        publisher.subscribe(subscriber)
        return subscriber
    }
    func sinkInto<P: Publisher>(_ publisher: P, _ log: Log) -> AnyCancellable {
        return publisher.sink(receiveCompletion: { log.add("sink \(Text.completion($0))") }, receiveValue: { log.add("sink value \($0)") })
    }
    final class Holder {
        var subscription: (any Subscription)?
    }
    final class Loose<Input, Failure: Error>: Subscriber {
        let holder: Holder
        init(_ holder: Holder) {
            self.holder = holder
        }
        func receive(subscription: any Subscription) {
            holder.subscription = subscription
            subscription.request(.unlimited)
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            return .none
        }
        func receive(completion: Subscribers.Completion<Failure>) {
        }
    }
    func subscribeLoose<P: Publisher>(_ publisher: P, _ holder: Holder) -> () -> Bool {
        let subscriber = Loose<P.Output, P.Failure>(holder)
        publisher.subscribe(subscriber)
        return { [weak subscriber] in subscriber != nil }
    }
    final class Token {
    }
    func describe(_ r: Recorder, _ prefix: String, _ wrapped: Any?) {
        r.record("\(prefix) exists", wrapped != nil)
        guard let value = wrapped else { return }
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
    func run(_ withSecond: Bool) -> [String] {
        let log = Log()
        let up = Source<Int, Oops>(log, "up")
        let in1 = Source<Int, Oops>(log, "in1", handsOver: false)
        let in2 = Source<Int, Oops>(log, "in2")
        let publisher: Publishers.FlatMap<Source<Int, Oops>, Source<Int, Oops>> = up.flatMap { (x: Int) -> Source<Int, Oops> in
            log.add("transform \(x)")
            return x == 1 ? in1 : in2
        }
        let sub = attach(publisher, log)
        up.send(101)
        if withSecond { up.send(102) }
        up.send(completion: .finished)
        log.mark("up finished")
        in1.handOver()
        log.mark("in1 handed over")
        in1.send(111)
        log.mark("in1 sent 11")
        in1.send(completion: .finished)
        log.mark("in1 finished")
        if withSecond { in2.send(completion: .finished) }
        withExtendedLifetime(sub) {}
        return log.events
    }
    r.record("one inner publisher", run(false))
    r.record("with a second that handed over", run(true))
}
