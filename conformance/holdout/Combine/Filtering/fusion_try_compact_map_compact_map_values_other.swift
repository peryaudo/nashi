// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a subscriber of the publisher Publishers.TryCompactMap.compactMap(_:) returns receives for an element the second closure drops, one the first drops, and one both keep; in which order the two closures run; and whether the second runs for an element the first dropped.
// The public set observes the same behavior with other inputs in fusion_try_compact_map_compact_map_values.
import Combine
import ProbeKit

func probe_Combine_Filtering_fusion_try_compact_map_compact_map_values_other(_ r: Recorder) {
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
    let log = Log()
    let source = Source<Int, Oops>(log)
    let publisher: Publishers.TryCompactMap<Source<Int, Oops>, Int> = source.tryCompactMap { x in log.events.append("first \(x)"); if x == 10 { throw Oops.boom }; return x % 2 == 1 ? "n\(x)" : nil }.compactMap { y in log.events.append("second \(y)"); if y == "n11" { throw Oops.boom }; return y == "n7" ? nil : y.count }
    attach(publisher, log)
    source.send(7)
    source.send(8)
    source.send(9)
    source.send(completion: .finished)
    r.record("events", log.events)
}
