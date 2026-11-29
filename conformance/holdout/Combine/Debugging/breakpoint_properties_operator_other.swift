// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what the three closure properties and upstream of the publisher breakpoint returns hold, and what calling each gives, with other inputs (memo item B2).
// The public set observes the same behavior with other inputs in breakpoint_properties_operator.
import Combine
import ProbeKit

func probe_Combine_Debugging_breakpoint_properties_operator_other(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    struct DescribedError: Error, CustomStringConvertible, CustomDebugStringConvertible {
        var description: String { return "E-DESC" }
        var debugDescription: String { return "E-DEBUG" }
    }
    struct Described: CustomStringConvertible, CustomDebugStringConvertible {
        var description: String { return "V-DESC" }
        var debugDescription: String { return "V-DEBUG" }
    }
    enum Text {
        static func demand(_ demand: Subscribers.Demand) -> String {
            return demand.description
        }
        static func completion<F: Error>(_ completion: Subscribers.Completion<F>) -> String {
            switch completion {
            case .finished: return "finished"
            case .failure(let error): return "failure \(error)"
            }
        }
    }
    final class Log {
        var items: [String] = []
        func add(_ item: String) {
            items.append(item)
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
    final class Counter {
        var value = 0
    }
    final class Flag {
        var value = false
    }
    final class Token {
        let flag: Flag
        init(_ flag: Flag) {
            self.flag = flag
        }
        deinit {
            flag.value = true
        }
    }
    final class Slot<T> {
        var value: T?
    }
    final class Calls {
        var subscription = 0
        var output = 0
        var completion = 0
        var cancel = 0
        var request = 0
        var counts: [String] {
            return ["subscription \(subscription)", "output \(output)", "completion \(completion)", "cancel \(cancel)", "request \(request)"]
        }
        var breakpointCounts: [String] {
            return ["subscription \(subscription)", "output \(output)", "completion \(completion)"]
        }
    }
    final class Link: Subscription, CustomStringConvertible {
        let name: String
        let text: String
        let log: Log
        var requests: [String] = []
        var cancels = 0
        init(_ name: String, _ text: String, _ log: Log, _ names: Names) {
            self.name = name
            self.text = text
            self.log = log
            names.add(name, combineIdentifier)
        }
        var description: String {
            return text
        }
        func request(_ demand: Subscribers.Demand) {
            requests.append(Text.demand(demand))
            log.add("\(name).request \(Text.demand(demand))")
        }
        func cancel() {
            cancels += 1
            log.add("\(name).cancel")
        }
    }
    final class Manual<Output, Failure: Error>: Publisher {
        let log: Log
        let names: Names
        var received: [Any] = []
        var subscribers: [AnySubscriber<Output, Failure>] = []
        init(_ log: Log, _ names: Names) {
            self.log = log
            self.names = names
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            log.add("up.receive \(names.name(subscriber.combineIdentifier))")
            received.append(subscriber)
            subscribers.append(AnySubscriber(subscriber))
        }
        func hand(_ link: Link, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("up.no subscriber \(index)")
                return
            }
            log.add("up.hand \(link.name)")
            subscribers[index].receive(subscription: link)
        }
        func send(_ value: Output, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("up.no subscriber \(index)")
                return
            }
            log.add("up.send \(value)")
            let demand = subscribers[index].receive(value)
            log.add("up.got \(Text.demand(demand))")
        }
        func complete(_ completion: Subscribers.Completion<Failure>, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("up.no subscriber \(index)")
                return
            }
            log.add("up.\(Text.completion(completion))")
            subscribers[index].receive(completion: completion)
        }
        func drop() {
            log.add("up.drop")
            received = []
            subscribers = []
        }
    }
    final class Down<Input, Failure: Error>: Subscriber {
        let name: String
        let log: Log
        let names: Names
        let initial: Subscribers.Demand?
        var subscription: (any Subscription)?
        var subscriptions: [any Subscription] = []
        var answer: Subscribers.Demand = .none
        var flag: Flag?
        init(_ name: String, _ log: Log, _ names: Names, _ initial: Subscribers.Demand? = nil) {
            self.name = name
            self.log = log
            self.names = names
            self.initial = initial
            names.add(name, combineIdentifier)
        }
        deinit {
            flag?.value = true
        }
        func receive(subscription: any Subscription) {
            log.add("\(name).subscription \(names.name(subscription.combineIdentifier))")
            subscriptions.append(subscription)
            if self.subscription == nil {
                self.subscription = subscription
            }
            if let initial {
                log.add("\(name).request \(Text.demand(initial))")
                subscription.request(initial)
            }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.add("\(name).value \(input)")
            return answer
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.add("\(name).\(Text.completion(completion))")
        }
        func request(_ demand: Subscribers.Demand) {
            guard let subscription else {
                log.add("\(name).no subscription to request on")
                return
            }
            log.add("\(name).request \(Text.demand(demand))")
            subscription.request(demand)
        }
        func cancel() {
            guard let subscription else {
                log.add("\(name).no subscription to cancel")
                return
            }
            log.add("\(name).cancel")
            subscription.cancel()
        }
        func release() {
            subscription = nil
            subscriptions = []
        }
    }
    final class Stream: TextOutputStream {
        let log: Log?
        var pieces: [String] = []
        var flag: Flag?
        init(_ log: Log? = nil) {
            self.log = log
        }
        deinit {
            flag?.value = true
        }
        func write(_ string: String) {
            pieces.append(string)
            log?.add("write")
        }
    }
    final class Box {
        var entries: [String] = []
    }
    struct ValueStream: TextOutputStream {
        var pieces: [String] = []
        let box: Box
        mutating func write(_ string: String) {
            box.entries.append("\(pieces.count): \(string)")
            pieces.append(string)
        }
    }
    func handled<P: Publisher>(_ upstream: P, _ log: Log, _ calls: Calls, _ names: Names, _ tag: String = "closure") -> Publishers.HandleEvents<P> {
        return upstream.handleEvents(
            receiveSubscription: { subscription in
                calls.subscription += 1
                log.add("\(tag).subscription \(names.name(subscription.combineIdentifier))")
            },
            receiveOutput: { value in
                calls.output += 1
                log.add("\(tag).output \(value)")
            },
            receiveCompletion: { completion in
                calls.completion += 1
                log.add("\(tag).completion \(Text.completion(completion))")
            },
            receiveCancel: {
                calls.cancel += 1
                log.add("\(tag).cancel")
            },
            receiveRequest: { demand in
                calls.request += 1
                log.add("\(tag).request \(Text.demand(demand))")
            }
        )
    }
    func handledByInit<P: Publisher>(_ upstream: P, _ log: Log, _ calls: Calls, _ names: Names, _ tag: String = "closure") -> Publishers.HandleEvents<P> {
        return Publishers.HandleEvents(
            upstream: upstream,
            receiveSubscription: { subscription in
                calls.subscription += 1
                log.add("\(tag).subscription \(names.name(subscription.combineIdentifier))")
            },
            receiveOutput: { value in
                calls.output += 1
                log.add("\(tag).output \(value)")
            },
            receiveCompletion: { completion in
                calls.completion += 1
                log.add("\(tag).completion \(Text.completion(completion))")
            },
            receiveCancel: {
                calls.cancel += 1
                log.add("\(tag).cancel")
            },
            receiveRequest: { demand in
                calls.request += 1
                log.add("\(tag).request \(Text.demand(demand))")
            }
        )
    }
    func breakpointed<P: Publisher>(_ upstream: P, _ log: Log, _ calls: Calls, _ names: Names, _ tag: String = "check") -> Publishers.Breakpoint<P> {
        return upstream.breakpoint(
            receiveSubscription: { subscription in
                calls.subscription += 1
                log.add("\(tag).subscription \(names.name(subscription.combineIdentifier))")
                return false
            },
            receiveOutput: { value in
                calls.output += 1
                log.add("\(tag).output \(value)")
                return false
            },
            receiveCompletion: { completion in
                calls.completion += 1
                log.add("\(tag).completion \(Text.completion(completion))")
                return false
            }
        )
    }
    func breakpointedByInit<P: Publisher>(_ upstream: P, _ log: Log, _ calls: Calls, _ names: Names, _ tag: String = "check") -> Publishers.Breakpoint<P> {
        return Publishers.Breakpoint(
            upstream: upstream,
            receiveSubscription: { subscription in
                calls.subscription += 1
                log.add("\(tag).subscription \(names.name(subscription.combineIdentifier))")
                return false
            },
            receiveOutput: { value in
                calls.output += 1
                log.add("\(tag).output \(value)")
                return false
            },
            receiveCompletion: { completion in
                calls.completion += 1
                log.add("\(tag).completion \(Text.completion(completion))")
                return false
            }
        )
    }
    func sinkInto<P: Publisher>(_ publisher: P, _ log: Log, _ name: String = "sink") -> AnyCancellable {
        return publisher.sink(
            receiveCompletion: { log.add("\(name).\(Text.completion($0))") },
            receiveValue: { log.add("\(name).value \($0)") }
        )
    }
    func nameInner<O, F: Error>(_ upstream: Manual<O, F>, _ names: Names) {
        if let first = upstream.received.first as? CustomCombineIdentifierConvertible {
            names.add("inner", first.combineIdentifier)
        }
    }
    func lines(_ key: String, _ stream: Stream) {
        let text = stream.pieces.joined()
        r.record(key, text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init))
        r.record(key + " ends with a line feed", text.hasSuffix("\n"))
    }
    func describe(_ key: String, _ value: Any?, _ names: Names) {
        guard let value else {
            r.record(key + " present", false)
            return
        }
        r.record(key + " present", true)
        r.record(key + " is an object", type(of: value) is AnyClass)
        if let identified = value as? CustomCombineIdentifierConvertible {
            r.record(key + " identifier", names.name(identified.combineIdentifier))
        } else {
            r.record(key + " identifier", "none")
        }
        r.record(key + " is a Subscription", value is any Subscription)
        r.record(key + " is CustomStringConvertible", value is CustomStringConvertible)
        r.record(key + " is CustomReflectable", value is CustomReflectable)
        r.record(key + " is CustomPlaygroundDisplayConvertible", value is CustomPlaygroundDisplayConvertible)
        r.record(key + " description", value is CustomStringConvertible ? String(describing: value) : "no description of its own")
        if let playground = value as? CustomPlaygroundDisplayConvertible {
            r.record(key + " playground description", String(describing: playground.playgroundDescription))
        }
        let mirror = Mirror(reflecting: value)
        r.record(key + " display style", mirror.displayStyle.map { "\($0)" } ?? "none")
        r.record(key + " mirror labels", mirror.children.map { $0.label ?? "nil" })
    }
    let log = Log()
    let names = Names()
    let calls = Calls()
    let up = Manual<Int, TheError>(log, names)
    let link = Link("link", "LINK", log, names)
    let down = Down<Int, TheError>("down", log, names)
    let pub = breakpointed(up, log, calls, names)
    r.record("receiveSubscription present", pub.receiveSubscription != nil)
    r.record("receiveOutput present", pub.receiveOutput != nil)
    r.record("receiveCompletion present", pub.receiveCompletion != nil)
    r.record("receiveSubscription result", pub.receiveSubscription?(link))
    r.record("receiveOutput result", pub.receiveOutput?(3))
    r.record("receiveCompletion result", pub.receiveCompletion?(.finished))
    r.record("counts", calls.breakpointCounts)
    r.record("upstream is the publisher", pub.upstream === up)
    let yes = up.breakpoint(receiveOutput: { value in
        log.add("yes.output \(value)")
        return true
    })
    r.record("result of a closure that returns true, called directly", yes.receiveOutput?(4))
    let bare = up.breakpoint()
    r.record("no argument: receiveSubscription present", bare.receiveSubscription != nil)
    r.record("no argument: receiveOutput present", bare.receiveOutput != nil)
    r.record("no argument: receiveCompletion present", bare.receiveCompletion != nil)
    r.record("no argument: upstream is the publisher", bare.upstream === up)
    r.record("log", log.items)
    withExtendedLifetime((yes, bare)) {}
    withExtendedLifetime(pub) {}
    withExtendedLifetime((up, link, down, calls)) {}
}
