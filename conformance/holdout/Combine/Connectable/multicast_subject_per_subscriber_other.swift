// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: which subject serves which of two subscribers in the closure form, and which subjects are sent the upstream's value (memo item U4).
// The public set observes the same behavior with other inputs in multicast_subject_per_subscriber.
import Combine
import ProbeKit

func probe_Combine_Connectable_multicast_subject_per_subscriber_other(_ r: Recorder) {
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
    final class Stage {
        var label = "start"
    }
    final class Log {
        let stage: Stage
        var events: [String] = []
        init(_ stage: Stage) {
            self.stage = stage
        }
        func add(_ line: String) {
            events.append("[\(stage.label)] \(line)")
        }
    }
    final class Names {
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
    final class Flag {
        var value = false
    }
    final class Counter {
        var value = 0
    }
    final class Bag {
        var items: [String] = []
    }
    final class Made<T: AnyObject> {
        var items: [T] = []
    }
    final class UpSub: Subscription {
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
    final class Source<Output, Failure: Error>: Publisher {
        let log: Log
        let name: String
        let names: Names
        var subscribers: [AnySubscriber<Output, Failure>] = []
        var seen: [String] = []
        var handed = 0
        init(_ log: Log, _ name: String, _ names: Names) {
            self.log = log
            self.name = name
            self.names = names
        }
        var count: Int {
            return subscribers.count
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let kind = subscriber is AnySubscriber<Output, Failure> ? "AnySubscriber" : "not AnySubscriber"
            seen.append("\(kind), \(names.name(subscriber.combineIdentifier))")
            log.add("\(name) gets subscriber #\(subscribers.count)")
            subscribers.append(AnySubscriber(subscriber))
        }
        func handOver() {
            if handed == subscribers.count {
                log.add("\(name) has no subscriber to hand a subscription to")
            }
            while handed < subscribers.count {
                let index = handed
                handed += 1
                log.add("\(name) hands over subscription \(index)")
                subscribers[index].receive(subscription: UpSub(log, "\(name) subscription \(index)"))
            }
        }
        func send(_ value: Output, to index: Int = 0) {
            guard index < handed else {
                log.add("\(name) has no subscriber #\(index) to send \(value) to")
                return
            }
            log.add("\(name) sends \(value) to #\(index)")
            let demand = subscribers[index].receive(value)
            log.add("\(name) gets back \(Text.demand(demand)) from #\(index)")
        }
        func sendAll(_ value: Output) {
            if handed == 0 {
                log.add("\(name) has no subscriber to send \(value) to")
            }
            for index in 0..<handed {
                send(value, to: index)
            }
        }
        func complete(_ completion: Subscribers.Completion<Failure>, to index: Int = 0) {
            guard index < handed else {
                log.add("\(name) has no subscriber #\(index) to send \(Text.completion(completion)) to")
                return
            }
            log.add("\(name) sends \(Text.completion(completion)) to #\(index)")
            subscribers[index].receive(completion: completion)
        }
        func completeAll(_ completion: Subscribers.Completion<Failure>) {
            if handed == 0 {
                log.add("\(name) has no subscriber to send \(Text.completion(completion)) to")
            }
            for index in 0..<handed {
                complete(completion, to: index)
            }
        }
    }
    final class Down<Input, Failure: Error>: Subscriber {
        let log: Log
        let name: String
        var subscription: (any Subscription)?
        var subscriptions = 0
        var initial: Subscribers.Demand?
        var answer: Subscribers.Demand = .none
        var cancelAtOnce = false
        var onSubscription: (() -> Void)?
        var onValue: ((Input) -> Void)?
        var flag: Flag?
        init(_ log: Log, _ name: String, _ names: Names) {
            self.log = log
            self.name = name
            names.add(name, combineIdentifier)
        }
        deinit {
            flag?.value = true
        }
        func receive(subscription: any Subscription) {
            log.add("\(name) gets subscription")
            self.subscription = subscription
            subscriptions += 1
            if cancelAtOnce {
                log.add("\(name) cancels at once")
                subscription.cancel()
                return
            }
            onSubscription?()
            if let initial {
                log.add("\(name) requests \(Text.demand(initial))")
                subscription.request(initial)
            }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.add("\(name) gets \(input)")
            onValue?(input)
            return answer
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.add("\(name) gets \(Text.completion(completion))")
        }
        func request(_ demand: Subscribers.Demand) {
            guard let subscription else {
                log.add("\(name) has no subscription to request \(Text.demand(demand))")
                return
            }
            log.add("\(name) requests \(Text.demand(demand))")
            subscription.request(demand)
        }
        func cancel() {
            guard let subscription else {
                log.add("\(name) has no subscription to cancel")
                return
            }
            log.add("\(name) cancels")
            subscription.cancel()
        }
    }
    final class LSubject<Output, Failure: Error>: Subject {
        let log: Log
        let name: String
        let names: Names
        let inner = PassthroughSubject<Output, Failure>()
        var ask: Subscribers.Demand? = .unlimited
        var cancelOnReceive = false
        var kept: [any Subscription] = []
        var flag: Flag?
        init(_ log: Log, _ name: String, _ names: Names) {
            self.log = log
            self.name = name
            self.names = names
        }
        deinit {
            flag?.value = true
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let kind = subscriber is AnySubscriber<Output, Failure> ? "AnySubscriber" : "not AnySubscriber"
            log.add("\(name) gets subscriber: \(kind), \(names.name(subscriber.combineIdentifier))")
            inner.receive(subscriber: subscriber)
        }
        func send(_ value: Output) {
            log.add("\(name) send \(value)")
            inner.send(value)
        }
        func send(completion: Subscribers.Completion<Failure>) {
            log.add("\(name) send \(Text.completion(completion))")
            inner.send(completion: completion)
        }
        func send(subscription: any Subscription) {
            log.add("\(name) send subscription")
            kept.append(subscription)
            if cancelOnReceive {
                log.add("\(name) cancels the subscription")
                subscription.cancel()
            } else if let ask {
                log.add("\(name) requests \(Text.demand(ask))")
                subscription.request(ask)
            }
        }
    }
    final class Ticket: Cancellable {
        let log: Log
        let name: String
        let flag: Flag
        init(_ log: Log, _ name: String, _ flag: Flag) {
            self.log = log
            self.name = name
            self.flag = flag
        }
        func cancel() {
            log.add("\(name) cancel")
        }
        deinit {
            flag.value = true
        }
    }
    final class Conn: ConnectablePublisher {
        typealias Output = Int
        typealias Failure = Oops
        let log: Log
        let names: Names
        let inner = PassthroughSubject<Int, Oops>()
        var connects = 0
        var receives = 0
        var seen: [String] = []
        var flags: [Flag] = []
        var onConnect: (() -> Void)?
        init(_ log: Log, _ names: Names) {
            self.log = log
            self.names = names
        }
        var released: [Bool] {
            return flags.map { $0.value }
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Oops {
            receives += 1
            let kind = subscriber is AnySubscriber<Int, Oops> ? "AnySubscriber" : "not AnySubscriber"
            seen.append("\(kind), \(names.name(subscriber.combineIdentifier))")
            log.add("conn gets subscriber #\(receives)")
            inner.receive(subscriber: subscriber)
        }
        func connect() -> any Cancellable {
            connects += 1
            let number = connects
            log.add("conn connect #\(number)")
            let flag = Flag()
            flags.append(flag)
            onConnect?()
            log.add("conn connect #\(number) returns")
            return Ticket(log, "connection \(number)", flag)
        }
    }
    final class Counted<Upstream: Publisher>: Publisher {
        typealias Output = Upstream.Output
        typealias Failure = Upstream.Failure
        let upstream: Upstream
        var count = 0
        init(_ upstream: Upstream) {
            self.upstream = upstream
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Upstream.Output, S.Failure == Upstream.Failure {
            count += 1
            upstream.subscribe(subscriber)
        }
    }
    func sinkInto<P: Publisher>(_ publisher: P, _ bag: Bag) -> AnyCancellable {
        return publisher.sink(receiveCompletion: { bag.items.append(Text.completion($0)) }, receiveValue: { bag.items.append("\($0)") })
    }
    func kind(_ key: String, _ cancellable: any Cancellable) {
        r.record(key + " is AnyCancellable", cancellable is AnyCancellable)
        r.record(key + " is an object", type(of: cancellable as Any) is AnyClass)
    }
    func describe(_ key: String, _ subscription: (any Subscription)?) {
        guard let subscription else {
            r.record(key + " present", false)
            return
        }
        r.record(key + " present", true)
        r.record(key + " is empty", subscription.combineIdentifier == Subscriptions.empty.combineIdentifier)
        if let text = subscription as? CustomStringConvertible {
            r.record(key + " description", text.description)
        } else {
            r.record(key + " description", "not CustomStringConvertible")
        }
        if let reflectable = subscription as? CustomReflectable {
            let mirror = reflectable.customMirror
            r.record(key + " mirror labels", mirror.children.map { $0.label ?? "nil" })
            r.record(key + " mirror style", String(describing: mirror.displayStyle))
        } else {
            r.record(key + " mirror labels", "not CustomReflectable")
        }
        if let playground = subscription as? CustomPlaygroundDisplayConvertible {
            r.record(key + " playground", String(describing: playground.playgroundDescription))
        } else {
            r.record(key + " playground", "not CustomPlaygroundDisplayConvertible")
        }
    }
    let stage = Stage()
    let names = Names()
    let log = Log(stage)
    func at(_ label: String) {
        stage.label = label
    }
    let up = Source<Int, Oops>(log, "up", names)
    let counter = Counter()
    let made = Made<LSubject<Int, Oops>>()
    let p = up.multicast { () -> LSubject<Int, Oops> in
        counter.value += 1
        let fresh = LSubject<Int, Oops>(log, "subject \(counter.value)", names)
        made.items.append(fresh)
        return fresh
    }
    func subjects() -> [LSubject<Int, Oops>] {
        return made.items
    }
    let log1 = Log(stage)
    let log2 = Log(stage)
    let down1 = Down<Int, Oops>(log1, "down1", names)
    let down2 = Down<Int, Oops>(log2, "down2", names)
    down1.initial = .unlimited
    down2.initial = .unlimited
    p.subscribe(down1)
    p.subscribe(down2)
    let c = p.connect()
    up.handOver()
    at("value")
    up.sendAll(101)
    r.record("subjects", subjects().count)
    r.record("subject logs", subjects().map { subject in log.events.filter { $0.contains(subject.name + " ") }.sorted() })
    r.record("upstream subscribers", up.count)
    r.record("upstream saw sorted", up.seen.sorted())
    r.record("events sorted", log.events.sorted())
    r.record("down1 events", log1.events)
    r.record("down2 events", log2.events)
    withExtendedLifetime((p, up, down1, down2, c, subjects())) {}
    withExtendedLifetime((stage, names, log)) {}
}
