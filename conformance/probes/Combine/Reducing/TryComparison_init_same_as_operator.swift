// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a publisher made with Publishers.TryComparison.init(upstream:areInIncreasingOrder:) behaves as the one tryMin(by:) and tryMax(by:) returns: the events of each for the same elements.
import Combine
import ProbeKit

func probe_Combine_Reducing_TryComparison_init_same_as_operator(_ r: Recorder) {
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
    struct Rank: Comparable, CustomStringConvertible {
        let n: Int
        let log: Log
        let mark: String
        init(_ n: Int, _ log: Log, _ mark: String = "") {
            self.n = n
            self.log = log
            self.mark = mark
        }
        var description: String { "r\(n)\(mark)" }
        static func == (a: Rank, b: Rank) -> Bool {
            a.log.events.append("== \(a) \(b)")
            return a.n == b.n
        }
        static func < (a: Rank, b: Rank) -> Bool {
            a.log.events.append("< \(a) \(b)")
            return a.n < b.n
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
    let log = Log()
    let source = Source<Int, Oops>(log)
    let publisher = Publishers.TryComparison<Source<Int, Oops>>(upstream: source, areInIncreasingOrder: { a, b in log.events.append("areInIncreasingOrder \(a) \(b)"); if a == 4 || b == 4 { throw Oops.bang }; return a < b })
    attach(publisher, log)
    source.send(2)
    source.send(3)
    source.send(1)
    source.send(completion: .finished)
    let made = log.events
    log.events = []
    let again0 = Source<Int, Oops>(log)
    let operated0: Publishers.TryComparison<Source<Int, Oops>> = again0.tryMin(by: { a, b in log.events.append("areInIncreasingOrder \(a) \(b)"); if a == 4 || b == 4 { throw Oops.bang }; return a < b })
    attach(operated0, log)
    again0.send(2)
    again0.send(3)
    again0.send(1)
    again0.send(completion: .finished)
    let events0 = log.events
    log.events = []
    let again1 = Source<Int, Oops>(log)
    let operated1: Publishers.TryComparison<Source<Int, Oops>> = again1.tryMax(by: { a, b in log.events.append("areInIncreasingOrder \(a) \(b)"); if a == 4 || b == 4 { throw Oops.bang }; return a < b })
    attach(operated1, log)
    again1.send(2)
    again1.send(3)
    again1.send(1)
    again1.send(completion: .finished)
    let events1 = log.events
    r.record("made with the initializer", made)
    r.record("made with tryMin(by:)", events0)
    r.record("same as tryMin(by:)", made == events0)
    r.record("made with tryMax(by:)", events1)
    r.record("same as tryMax(by:)", made == events1)
}
