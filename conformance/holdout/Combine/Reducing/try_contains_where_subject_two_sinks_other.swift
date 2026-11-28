// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what two sinks on one publisher made by tryContains(where:) over a PassthroughSubject receive when the second subscribes after the first element: whether each has a result of its own from the elements sent since it subscribed.
// The two sinks are served in an order that varies between runs (DECISIONS.md ADR-0030), so each sink has a log of its own, and what the closures and the comparisons log once both are subscribed is recorded in sorted order (RULEBOOK R65).
// The public set observes the same behavior with other inputs in try_contains_where_subject_two_sinks.
import Combine
import ProbeKit

func probe_Combine_Reducing_try_contains_where_subject_two_sinks_other(_ r: Recorder) {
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
    }
    struct Tag: Equatable, CustomStringConvertible {
        let n: Int
        let log: Log
        let reach: Int
        init(_ n: Int, _ log: Log, reach: Int = 0) {
            self.n = n
            self.log = log
            self.reach = reach
        }
        var description: String { "t\(n)" }
        static func == (a: Tag, b: Tag) -> Bool {
            a.log.events.append("== \(a.n) \(b.n)")
            return abs(a.n - b.n) <= a.reach
        }
    }
    final class Link: Subscription, CustomStringConvertible {
        let log: Log
        let label: String
        init(_ log: Log, _ label: String) {
            self.log = log
            self.label = label
        }
        var description: String { "Link" }
        func request(_ demand: Subscribers.Demand) {
            log.events.append("\(label) request \(Text.demand(demand))")
        }
        func cancel() {
            log.events.append("\(label) cancel")
        }
    }
    final class Source<Output, Failure: Error>: Publisher {
        let log: Log
        let handsOver: Bool
        let link: Link
        var value: ((Output) -> Subscribers.Demand)?
        var completion: ((Subscribers.Completion<Failure>) -> Void)?
        var subscription: ((any Subscription) -> Void)?
        var inspected: Any?
        var seenIdentifier: CombineIdentifier?
        init(_ log: Log, handsOver: Bool = true) {
            self.log = log
            self.handsOver = handsOver
            self.link = Link(log, "upstream")
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            log.events.append("upstream subscribed")
            value = { subscriber.receive($0) }
            completion = { subscriber.receive(completion: $0) }
            subscription = { subscriber.receive(subscription: $0) }
            inspected = subscriber
            seenIdentifier = subscriber.combineIdentifier
            if handsOver { subscriber.receive(subscription: link) }
        }
        func send(_ input: Output) {
            guard let value else {
                log.events.append("upstream has no subscriber")
                return
            }
            let more = value(input)
            log.events.append("upstream got back \(Text.demand(more))")
        }
        func send(completion end: Subscribers.Completion<Failure>) {
            log.events.append("upstream sends \(Text.completion(end))")
            completion?(end)
        }
    }
    final class Sub<Input, Failure: Error>: Subscriber, CustomStringConvertible {
        let log: Log
        let initial: Subscribers.Demand?
        let returned: Subscribers.Demand
        var subscription: (any Subscription)?
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, returned: Subscribers.Demand = .none) {
            self.log = log
            self.initial = initial
            self.returned = returned
        }
        var description: String { "Sub" }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            return returned
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.events.append(Text.completion(completion))
        }
    }
    @discardableResult
    func attach<P: Publisher>(_ publisher: P, _ log: Log, initial: Subscribers.Demand? = .unlimited, returned: Subscribers.Demand = .none) -> Sub<P.Output, P.Failure> {
        let subscriber = Sub<P.Output, P.Failure>(log, initial: initial, returned: returned)
        publisher.subscribe(subscriber)
        return subscriber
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
    struct Rank: Comparable, CustomStringConvertible {
        let n: Int
        let label: String
        let log: Log
        init(_ n: Int, _ label: String, _ log: Log) {
            self.n = n
            self.label = label
            self.log = log
        }
        var description: String { "\(n)\(label)" }
        static func == (a: Rank, b: Rank) -> Bool {
            a.log.events.append("== \(a) \(b)")
            return a.n == b.n
        }
        static func < (a: Rank, b: Rank) -> Bool {
            a.log.events.append("< \(a) \(b)")
            return a.n < b.n
        }
    }
    let log = Log()
    let subject = PassthroughSubject<Int, Oops>()
    let publisher: Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>> = subject.tryContains { x in log.events.append("predicate \(x)"); if x == 4 { throw Oops.bang }; return x == 2 }
    var first: [String] = []
    var second: [String] = []
    let one = publisher.sink(receiveCompletion: { first.append(Text.completion($0)) }, receiveValue: { first.append("value \($0)") })
    subject.send(2)
    let callsWithOneSink = log.events
    let two = publisher.sink(receiveCompletion: { second.append(Text.completion($0)) }, receiveValue: { second.append("value \($0)") })
    subject.send(5)
    subject.send(7)
    subject.send(completion: .finished)
    r.record("first", first)
    r.record("second", second)
    r.record("closure calls with one sink", callsWithOneSink)
    r.record("closure calls with two sinks, sorted", log.events.dropFirst(callsWithOneSink.count).sorted())
    withExtendedLifetime((one, two)) {}
}
