// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a publisher made with Publishers.Merge8.init(_:_:_:_:_:_:_:_:) behaves as the one merge(with:) with seven publishers returns: the events of both for the same elements.
import Combine
import ProbeKit

func probe_Combine_Combining_Merge8_init_same_as_operator(_ r: Recorder) {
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
        let label: String
        let handsOver: Bool
        let link: Link
        var value: ((Output) -> Subscribers.Demand)?
        var completion: ((Subscribers.Completion<Failure>) -> Void)?
        var subscription: ((any Subscription) -> Void)?
        var inspected: Any?
        var seenIdentifier: CombineIdentifier?
        init(_ log: Log, _ label: String = "upstream", handsOver: Bool = true) {
            self.log = log
            self.label = label
            self.handsOver = handsOver
            self.link = Link(log, label)
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            log.events.append("\(label) subscribed")
            value = { subscriber.receive($0) }
            completion = { subscriber.receive(completion: $0) }
            subscription = { subscriber.receive(subscription: $0) }
            inspected = subscriber
            seenIdentifier = subscriber.combineIdentifier
            if handsOver { subscriber.receive(subscription: link) }
        }
        func send(_ input: Output) {
            guard let value else {
                log.events.append("\(label) has no subscriber")
                return
            }
            let more = value(input)
            log.events.append("\(label) got back \(Text.demand(more))")
        }
        func send(completion end: Subscribers.Completion<Failure>) {
            log.events.append("\(label) sends \(Text.completion(end))")
            completion?(end)
        }
    }
    final class Sub<Input, Failure: Error>: Subscriber, CustomStringConvertible {
        let log: Log
        let initial: Subscribers.Demand?
        let returned: Subscribers.Demand
        var subscription: (any Subscription)?
        var completions: [Subscribers.Completion<Failure>] = []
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
            completions.append(completion)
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
    func run(_ made: Bool) -> [String] {
        let log = Log()
        let a = Source<Int, Oops>(log, "a")
        let b = Source<Int, Oops>(log, "b")
        let c = Source<Int, Oops>(log, "c")
        let d = Source<Int, Oops>(log, "d")
        let e = Source<Int, Oops>(log, "e")
        let f = Source<Int, Oops>(log, "f")
        let g = Source<Int, Oops>(log, "g")
        let h = Source<Int, Oops>(log, "h")
        let publisher: Publishers.Merge8<Source<Int, Oops>, Source<Int, Oops>, Source<Int, Oops>, Source<Int, Oops>, Source<Int, Oops>, Source<Int, Oops>, Source<Int, Oops>, Source<Int, Oops>> = made ? Publishers.Merge8(a, b, c, d, e, f, g, h) : a.merge(with: b, c, d, e, f, g, h)
        attach(publisher, log)
        a.send(1)
        b.send(11)
        c.send(21)
        d.send(31)
        e.send(41)
        f.send(51)
        g.send(61)
        h.send(71)
        a.send(2)
        a.send(completion: .finished)
        b.send(completion: .finished)
        c.send(completion: .finished)
        d.send(completion: .finished)
        e.send(completion: .finished)
        f.send(completion: .finished)
        g.send(completion: .finished)
        h.send(completion: .finished)
        return log.events
    }
    let made = run(true)
    let operated = run(false)
    r.record("made with the initializer", made)
    r.record("made with the operator", operated)
    r.record("same", made == operated)
}
