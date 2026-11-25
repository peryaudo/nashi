// SPDX-License-Identifier: Apache-2.0
// Acceptance test 5 (PROMPT.md §9.1 M2): a test piece of pure Swift in the shape M3 will have:
// a minimal `PassthroughSubject`, `map`, `sink`, and `AnyCancellable`, with the protocols they
// need. It imports nothing, is used from one thread only, and is not the M3 implementation.

public protocol Cancellable {
    func cancel()
}

public protocol Subscription: Cancellable {
    func request(_ demand: Subscribers.Demand)
}

public protocol Subscriber {
    associatedtype Input
    associatedtype Failure: Error

    func receive(subscription: any Subscription)
    func receive(_ input: Input) -> Subscribers.Demand
    func receive(completion: Subscribers.Completion<Failure>)
}

public protocol Publisher {
    associatedtype Output
    associatedtype Failure: Error

    func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure
}

extension Publisher {
    public func subscribe<S: Subscriber>(_ subscriber: S) where S.Input == Output, S.Failure == Failure {
        receive(subscriber: subscriber)
    }
}

public enum Subscribers {}

extension Subscribers {
    public enum Completion<Failure: Error> {
        case finished
        case failure(Failure)
    }

    /// How many more values a subscriber accepts; `max` is nil when there is no limit.
    public struct Demand: Equatable, Sendable {
        private var limit: Int?

        private init(limit: Int?) {
            self.limit = limit
        }

        public static let unlimited = Demand(limit: nil)
        public static let none = Demand(limit: 0)

        public static func max(_ value: Int) -> Demand {
            precondition(value >= 0, "a demand cannot be negative")
            return Demand(limit: value)
        }

        public var max: Int? {
            limit
        }

        public static func + (lhs: Demand, rhs: Demand) -> Demand {
            guard let left = lhs.limit, let right = rhs.limit else { return .unlimited }
            let (sum, overflow) = left.addingReportingOverflow(right)
            return overflow ? .unlimited : Demand(limit: sum)
        }

        /// Uses up one unit of the demand; false when none is left.
        mutating func take() -> Bool {
            guard let remaining = limit else { return true }
            guard remaining > 0 else { return false }
            limit = remaining - 1
            return true
        }
    }
}

public final class AnyCancellable: Cancellable, Hashable {
    private var action: (() -> Void)?

    public init(_ cancel: @escaping () -> Void) {
        action = cancel
    }

    public init<C: Cancellable>(_ canceller: C) {
        action = { canceller.cancel() }
    }

    deinit {
        action?()
    }

    public func cancel() {
        let pending = action
        action = nil
        pending?()
    }

    public func store(in set: inout Set<AnyCancellable>) {
        set.insert(self)
    }

    public static func == (lhs: AnyCancellable, rhs: AnyCancellable) -> Bool {
        lhs === rhs
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}

extension Subscribers {
    public final class Sink<Input, Failure: Error>: Subscriber, Cancellable {
        private enum State {
            case waiting
            case subscribed(any Subscription)
            case done
        }

        private var state = State.waiting
        private var receiveValue: ((Input) -> Void)?
        private var receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)?

        public init(
            receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void,
            receiveValue: @escaping (Input) -> Void
        ) {
            self.receiveCompletion = receiveCompletion
            self.receiveValue = receiveValue
        }

        public func receive(subscription: any Subscription) {
            guard case .waiting = state else {
                subscription.cancel()
                return
            }
            state = .subscribed(subscription)
            subscription.request(.unlimited)
        }

        public func receive(_ input: Input) -> Subscribers.Demand {
            receiveValue?(input)
            return .none
        }

        public func receive(completion: Subscribers.Completion<Failure>) {
            let handler = receiveCompletion
            finish()
            handler?(completion)
        }

        public func cancel() {
            let previous = state
            finish()
            if case .subscribed(let subscription) = previous {
                subscription.cancel()
            }
        }

        private func finish() {
            state = .done
            receiveValue = nil
            receiveCompletion = nil
        }
    }
}

public enum Publishers {}

extension Publishers {
    public struct Map<Upstream: Publisher, Output>: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream
        public let transform: (Upstream.Output) -> Output

        public init(upstream: Upstream, transform: @escaping (Upstream.Output) -> Output) {
            self.upstream = upstream
            self.transform = transform
        }

        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Upstream.Failure {
            upstream.subscribe(Inner<S>(downstream: subscriber, transform: transform))
        }

        private struct Inner<Downstream: Subscriber>: Subscriber
        where Downstream.Input == Output, Downstream.Failure == Upstream.Failure {
            typealias Input = Upstream.Output
            typealias Failure = Upstream.Failure

            let downstream: Downstream
            let transform: (Upstream.Output) -> Output

            func receive(subscription: any Subscription) {
                downstream.receive(subscription: subscription)
            }

            func receive(_ input: Upstream.Output) -> Subscribers.Demand {
                downstream.receive(transform(input))
            }

            func receive(completion: Subscribers.Completion<Upstream.Failure>) {
                downstream.receive(completion: completion)
            }
        }
    }
}

extension Publisher {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.Map<Self, T> {
        Publishers.Map(upstream: self, transform: transform)
    }

    public func sink(
        receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void,
        receiveValue: @escaping (Output) -> Void
    ) -> AnyCancellable {
        let subscriber = Subscribers.Sink<Output, Failure>(receiveCompletion: receiveCompletion, receiveValue: receiveValue)
        subscribe(subscriber)
        return AnyCancellable(subscriber)
    }
}

extension Publisher where Failure == Never {
    public func sink(receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        sink(receiveCompletion: { _ in }, receiveValue: receiveValue)
    }
}

public final class PassthroughSubject<Output, Failure: Error>: Publisher {
    private var conduits: [Conduit] = []
    private var completion: Subscribers.Completion<Failure>?

    public init() {}

    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        let conduit = Conduit(
            parent: self,
            receiveValue: { subscriber.receive($0) },
            receiveCompletion: { subscriber.receive(completion: $0) }
        )
        if let completion = self.completion {
            subscriber.receive(subscription: conduit)
            conduit.finish(completion)
            return
        }
        conduits.append(conduit)
        subscriber.receive(subscription: conduit)
    }

    public func send(_ value: Output) {
        for conduit in conduits {
            conduit.offer(value)
        }
    }

    public func send(completion: Subscribers.Completion<Failure>) {
        guard self.completion == nil else { return }
        self.completion = completion
        let current = conduits
        conduits = []
        for conduit in current {
            conduit.finish(completion)
        }
    }

    private func remove(_ conduit: Conduit) {
        conduits.removeAll { $0 === conduit }
    }

    /// One subscriber's subscription: its remaining demand and the way to reach it.
    private final class Conduit: Subscription {
        private weak var parent: PassthroughSubject?
        private var demand = Subscribers.Demand.none
        private var receiveValue: ((Output) -> Subscribers.Demand)?
        private var receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)?

        init(
            parent: PassthroughSubject,
            receiveValue: @escaping (Output) -> Subscribers.Demand,
            receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void
        ) {
            self.parent = parent
            self.receiveValue = receiveValue
            self.receiveCompletion = receiveCompletion
        }

        func request(_ demand: Subscribers.Demand) {
            guard receiveValue != nil else { return }
            self.demand = self.demand + demand
        }

        func cancel() {
            receiveValue = nil
            receiveCompletion = nil
            parent?.remove(self)
            parent = nil
        }

        func offer(_ value: Output) {
            guard let receiveValue = self.receiveValue, demand.take() else { return }
            let more = receiveValue(value)
            demand = demand + more
        }

        func finish(_ completion: Subscribers.Completion<Failure>) {
            let handler = receiveCompletion
            receiveValue = nil
            receiveCompletion = nil
            parent = nil
            handler?(completion)
        }
    }
}
