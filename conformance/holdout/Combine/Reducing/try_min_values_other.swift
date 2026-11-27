// SPDX-License-Identifier: Apache-2.0
// Documented: that tryMin(by:), while its closure does not throw, delivers the smallest element by the closure's order after the upstream finishes; and, unspecified in the documentation: what tryMin(by:) asks the upstream for when a subscriber with an unlimited demand arrives (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for each element, whether anything is delivered before the upstream finishes, and the order of the element and the end at the completion, and when its closure runs.
// The public set observes the same behavior with other inputs in try_min_values.
import Combine
import ProbeKit

func probe_Combine_Reducing_try_min_values_other(_ r: Recorder) {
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
    struct Tag: Comparable, CustomStringConvertible {
        let n: Int
        let log: Log
        let mark: String
        init(_ n: Int, _ log: Log, _ mark: String = "") {
            self.n = n
            self.log = log
            self.mark = mark
        }
        var description: String { "t\(n)\(mark)" }
        static func == (a: Tag, b: Tag) -> Bool {
            a.log.events.append("== \(a) \(b)")
            return a.n == b.n
        }
        static func < (a: Tag, b: Tag) -> Bool {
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
            log.events.append("upstream sends \(input)")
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
    let publisher: Publishers.TryComparison<Source<Int, Oops>> = source.tryMin { a, b in log.events.append("order \(a) \(b)"); if a / 10 == 8 || b / 10 == 8 { throw Oops.bang }; return a / 10 < b / 10 }
    attach(publisher, log)
    r.record("events after subscribing", log.events)
    source.send(70)
    source.send(20)
    source.send(90)
    r.record("events before the completion", log.events)
    source.send(completion: .finished)
    r.record("events", log.events)
}
