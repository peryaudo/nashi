// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text decoder called directly and through a generic function: decode as Int and as String, and the error for a text that is no integer, with the texts -15 and 7.5 (memo item T2).
// The public set observes the same behavior with other inputs in coder_decoder_direct.
import Combine
import ProbeKit

func probe_Combine_Buffering_coder_decoder_direct_other(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    enum CoderError: Error {
        case refused
        case other
    }
    enum Text {
        static func demand(_ demand: Subscribers.Demand) -> String {
            return demand.description
        }
        static func error(_ error: any Error) -> String {
            if let known = error as? TheError {
                return "\(known)"
            }
            if let coder = error as? CoderError {
                return "coder \(coder)"
            }
            return "unknown error"
        }
        static func completion<F: Error>(_ completion: Subscribers.Completion<F>) -> String {
            switch completion {
            case .finished: return "finished"
            case .failure(let error): return "failure \(Text.error(error))"
            }
        }
        static func prefetch(_ prefetch: Publishers.PrefetchStrategy) -> String {
            if prefetch == .keepFull {
                return "keepFull"
            }
            if prefetch == .byRequest {
                return "byRequest"
            }
            return "other"
        }
        static func strategy<F: Error>(_ strategy: Publishers.BufferingStrategy<F>) -> String {
            switch strategy {
            case .dropNewest: return "dropNewest"
            case .dropOldest: return "dropOldest"
            case .customError: return "customError"
            @unknown default: return "unknown"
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
        var returned: [String] = []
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
            log.add("up.handed \(link.name)")
        }
        func send(_ value: Output, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("up.no subscriber \(index)")
                return
            }
            log.add("up.send \(value)")
            let demand = subscribers[index].receive(value)
            returned.append(Text.demand(demand))
            log.add("up.got \(Text.demand(demand))")
        }
        func complete(_ completion: Subscribers.Completion<Failure>, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("up.no subscriber \(index)")
                return
            }
            log.add("up.\(Text.completion(completion))")
            subscribers[index].receive(completion: completion)
            log.add("up.completed")
        }
        func drop() {
            log.add("up.drop")
            received = []
            subscribers = []
        }
        func nameInner(_ index: Int = 0, _ name: String = "inner") {
            if index < received.count, let inner = received[index] as? CustomCombineIdentifierConvertible {
                names.add(name, inner.combineIdentifier)
            }
        }
    }
    final class Down<Input, Failure: Error>: Subscriber {
        let name: String
        let log: Log
        let names: Names
        let initial: Subscribers.Demand?
        var subscription: (any Subscription)?
        var subscriptions: [any Subscription] = []
        var values: [String] = []
        var completions: [String] = []
        var answer: Subscribers.Demand = .none
        var onValue: ((Down<Input, Failure>, Input) -> Void)?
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
            values.append("\(input)")
            if let onValue {
                onValue(self, input)
            }
            log.add("\(name).returns \(Text.demand(answer))")
            return answer
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.add("\(name).\(Text.completion(completion))")
            completions.append(Text.completion(completion))
        }
        func request(_ demand: Subscribers.Demand) {
            guard let subscription else {
                log.add("\(name).no subscription to request on")
                return
            }
            log.add("\(name).request \(Text.demand(demand))")
            subscription.request(demand)
            log.add("\(name).requested")
        }
        func cancel() {
            guard let subscription else {
                log.add("\(name).no subscription to cancel")
                return
            }
            log.add("\(name).cancel")
            subscription.cancel()
            log.add("\(name).cancelled")
        }
        func release() {
            subscription = nil
            subscriptions = []
        }
    }
    final class Overflow {
        let log: Log?
        var calls = 0
        var flag: Flag?
        init(_ log: Log? = nil) {
            self.log = log
        }
        deinit {
            flag?.value = true
        }
        func closure() -> () -> TheError {
            return {
                self.calls += 1
                self.log?.add("closure")
                return .second
            }
        }
        func anyClosure() -> () -> any Error {
            return {
                self.calls += 1
                self.log?.add("closure")
                return CoderError.other
            }
        }
    }
    func strategy(_ name: String, _ overflow: Overflow) -> Publishers.BufferingStrategy<TheError> {
        switch name {
        case "dropNewest": return .dropNewest
        case "dropOldest": return .dropOldest
        default: return .customError(overflow.closure())
        }
    }
    final class TextEncoder: TopLevelEncoder {
        typealias Output = String
        let log: Log?
        var calls = 0
        var types: [String] = []
        var refuse: String?
        var flag: Flag?
        init(_ log: Log? = nil) {
            self.log = log
        }
        deinit {
            flag?.value = true
        }
        func encode<T: Encodable>(_ value: T) throws -> String {
            let text = String(describing: value)
            log?.add("enc \(text)")
            calls += 1
            types.append(String(describing: T.self))
            if let refuse, text == refuse {
                throw CoderError.refused
            }
            return "<\(text)>"
        }
    }
    final class TextDecoder: TopLevelDecoder {
        typealias Input = String
        let log: Log?
        let brackets: Bool
        var calls = 0
        var types: [String] = []
        var flag: Flag?
        init(_ log: Log? = nil, brackets: Bool = false) {
            self.log = log
            self.brackets = brackets
        }
        deinit {
            flag?.value = true
        }
        func decode<T: Decodable>(_ type: T.Type, from input: String) throws -> T {
            log?.add("dec \(input)")
            calls += 1
            types.append(String(describing: type))
            var text = input
            if brackets, text.hasPrefix("<"), text.hasSuffix(">") {
                text = String(text.dropFirst().dropLast())
            }
            if type == Int.self {
                guard let value = Int(text) else {
                    throw CoderError.refused
                }
                return value as! T
            }
            if type == String.self {
                return text as! T
            }
            throw CoderError.other
        }
    }
    final class CoderBox {
        let log: Log?
        var calls = 0
        var types: [String] = []
        var refuse: String?
        init(_ log: Log? = nil) {
            self.log = log
        }
    }
    struct ValueEncoder: TopLevelEncoder {
        typealias Output = String
        let box: CoderBox
        func encode<T: Encodable>(_ value: T) throws -> String {
            let text = String(describing: value)
            box.log?.add("enc \(text)")
            box.calls += 1
            box.types.append(String(describing: T.self))
            if let refuse = box.refuse, text == refuse {
                throw CoderError.refused
            }
            return "<\(text)>"
        }
    }
    struct ValueDecoder: TopLevelDecoder {
        typealias Input = String
        let box: CoderBox
        func decode<T: Decodable>(_ type: T.Type, from input: String) throws -> T {
            box.log?.add("dec \(input)")
            box.calls += 1
            box.types.append(String(describing: type))
            if type == Int.self {
                guard let value = Int(input) else {
                    throw CoderError.refused
                }
                return value as! T
            }
            if type == String.self {
                return input as! T
            }
            throw CoderError.other
        }
    }
    final class BufferRig {
        let log = Log()
        let names = Names()
        let up: Manual<Int, TheError>
        let link: Link
        let down: Down<Int, TheError>
        let overflow: Overflow
        let publisher: Publishers.Buffer<Manual<Int, TheError>>
        init(_ size: Int, _ prefetch: Publishers.PrefetchStrategy, _ whenFull: String, _ initial: Subscribers.Demand? = nil) {
            up = Manual<Int, TheError>(log, names)
            link = Link("link", "LINK", log, names)
            down = Down<Int, TheError>("down", log, names, initial)
            overflow = Overflow(log)
            publisher = up.buffer(size: size, prefetch: prefetch, whenFull: strategy(whenFull, overflow))
        }
        func subscribe() {
            log.add("subscribe")
            publisher.subscribe(down)
            log.add("subscribed")
            up.nameInner()
        }
        func attach() {
            subscribe()
            up.hand(link)
        }
    }
    final class EncodeRig {
        let log = Log()
        let names = Names()
        let up: Manual<Int, TheError>
        let link: Link
        let down: Down<String, any Error>
        let encoder: TextEncoder
        let publisher: Publishers.Encode<Manual<Int, TheError>, TextEncoder>
        init(_ initial: Subscribers.Demand? = nil, refuse: String? = nil) {
            up = Manual<Int, TheError>(log, names)
            link = Link("link", "LINK", log, names)
            down = Down<String, any Error>("down", log, names, initial)
            encoder = TextEncoder(log)
            encoder.refuse = refuse
            publisher = up.encode(encoder: encoder)
        }
        func subscribe() {
            log.add("subscribe")
            publisher.subscribe(down)
            log.add("subscribed")
            up.nameInner()
        }
        func attach() {
            subscribe()
            up.hand(link)
        }
    }
    final class DecodeRig {
        let log = Log()
        let names = Names()
        let up: Manual<String, TheError>
        let link: Link
        let down: Down<Int, any Error>
        let decoder: TextDecoder
        let publisher: Publishers.Decode<Manual<String, TheError>, Int, TextDecoder>
        init(_ initial: Subscribers.Demand? = nil) {
            up = Manual<String, TheError>(log, names)
            link = Link("link", "LINK", log, names)
            down = Down<Int, any Error>("down", log, names, initial)
            decoder = TextDecoder(log)
            publisher = up.decode(type: Int.self, decoder: decoder)
        }
        func subscribe() {
            log.add("subscribe")
            publisher.subscribe(down)
            log.add("subscribed")
            up.nameInner()
        }
        func attach() {
            subscribe()
            up.hand(link)
        }
    }
    func same(_ a: Any?, _ b: Any?) -> Bool {
        guard let a, let b, type(of: a) is AnyClass, type(of: b) is AnyClass else {
            return false
        }
        return (a as AnyObject) === (b as AnyObject)
    }
    func sinkInto<P: Publisher>(_ publisher: P, _ log: Log, _ name: String = "sink") -> AnyCancellable {
        return publisher.sink(
            receiveCompletion: { log.add("\(name).\(Text.completion($0))") },
            receiveValue: { log.add("\(name).value \($0)") }
        )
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
    let number = "-15"
    let word = "7.5"
    func run<C: TopLevelDecoder, V: Decodable>(_ coder: C, _ type: V.Type, _ input: C.Input) throws -> V {
        return try coder.decode(type, from: input)
    }
    let log = Log()
    let decoder = TextDecoder(log)
    do {
        r.record("Int direct", try decoder.decode(Int.self, from: number))
        r.record("String direct", try decoder.decode(String.self, from: number))
        r.record("Int generic", try run(decoder, Int.self, number))
        r.record("String generic", try run(decoder, String.self, number))
    } catch {
        r.record("unexpected error", Text.error(error))
    }
    do {
        let value = try decoder.decode(Int.self, from: word)
        r.record("refused direct", value)
    } catch {
        r.record("refused direct error", Text.error(error))
    }
    do {
        let value = try run(decoder, Int.self, word)
        r.record("refused generic", value)
    } catch {
        r.record("refused generic error", Text.error(error))
    }
    r.record("calls", decoder.calls)
    r.record("types", decoder.types)
    r.record("log", log.items)
}
