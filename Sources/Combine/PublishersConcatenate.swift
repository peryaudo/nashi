// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes all elements of one publisher before those of another.
    public struct Concatenate<Prefix, Suffix>: Publisher where Prefix: Publisher, Suffix: Publisher, Prefix.Failure == Suffix.Failure, Prefix.Output == Suffix.Output {
        public typealias Output = Suffix.Output

        public typealias Failure = Suffix.Failure

        public let prefix: Prefix

        public let suffix: Suffix

        public init(prefix: Prefix, suffix: Suffix) {
            self.prefix = prefix
            self.suffix = suffix
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Suffix.Failure == S.Failure, Suffix.Output == S.Input {
            let concatenation = ConcatenateSubscription(downstream: subscriber, suffix: suffix)
            prefix.subscribe(ConcatenateSide(concatenation: concatenation, side: .prefix))
        }
    }
}

extension Publishers.Concatenate: Equatable where Prefix: Equatable, Suffix: Equatable {
    public static func == (lhs: Publishers.Concatenate<Prefix, Suffix>, rhs: Publishers.Concatenate<Prefix, Suffix>) -> Bool {
        lhs.prefix == rhs.prefix && lhs.suffix == rhs.suffix
    }
}

extension Publisher {
    /// Publishes the given elements after the elements of the upstream.
    public func append(_ elements: Self.Output...) -> Publishers.Concatenate<Self, Publishers.Sequence<[Self.Output], Self.Failure>> {
        append(Publishers.Sequence(sequence: elements))
    }

    /// Publishes the elements of the given sequence after the elements of the upstream.
    public func append<S>(_ elements: S) -> Publishers.Concatenate<Self, Publishers.Sequence<S, Self.Failure>> where S: Sequence, Self.Output == S.Element {
        append(Publishers.Sequence(sequence: elements))
    }

    /// Publishes the elements of the given publisher after the elements of the upstream.
    public func append<P>(_ publisher: P) -> Publishers.Concatenate<Self, P> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        Publishers.Concatenate(prefix: self, suffix: publisher)
    }

    /// Publishes the given elements before the elements of the upstream.
    public func prepend(_ elements: Self.Output...) -> Publishers.Concatenate<Publishers.Sequence<[Self.Output], Self.Failure>, Self> {
        prepend(Publishers.Sequence(sequence: elements))
    }

    /// Publishes the elements of the given sequence before the elements of the upstream.
    public func prepend<S>(_ elements: S) -> Publishers.Concatenate<Publishers.Sequence<S, Self.Failure>, Self> where S: Sequence, Self.Output == S.Element {
        prepend(Publishers.Sequence(sequence: elements))
    }

    /// Publishes the elements of the given publisher before the elements of the upstream.
    public func prepend<P>(_ publisher: P) -> Publishers.Concatenate<P, Self> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        Publishers.Concatenate(prefix: publisher, suffix: self)
    }
}

/// The side of a concatenation a `ConcatenateSide` is subscribed to.
enum ConcatenateSideKind {
    case prefix
    case suffix
}

/// What a concatenation subscribes to its prefix and, once the prefix finished, to its suffix; both
/// carry the identifier of the one `ConcatenateSubscription` they report to, which tells the two
/// sides apart by `side`.
struct ConcatenateSide<Suffix, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Suffix: Publisher, Downstream: Subscriber, Downstream.Input == Suffix.Output, Downstream.Failure == Suffix.Failure {
    typealias Input = Suffix.Output
    typealias Failure = Suffix.Failure

    let concatenation: ConcatenateSubscription<Suffix, Downstream>
    let side: ConcatenateSideKind

    var combineIdentifier: CombineIdentifier {
        CombineIdentifier(concatenation)
    }

    func receive(subscription: any Subscription) {
        concatenation.receive(subscription: subscription, from: side)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        concatenation.receive(input, from: side)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        concatenation.receive(completion: completion, from: side)
    }

    var description: String {
        "Concatenate"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}

/// The subscription the downstream of a concatenation receives, once the prefix handed one over.
///
/// It keeps the demand the downstream requested and has not yet received. While the prefix runs,
/// requests are passed on to it and its elements are delivered only against that demand (the
/// others are dropped with no demand handed back). When the prefix finishes it subscribes to the
/// suffix and asks it for the demand left; from then on requests are passed on to the suffix and
/// its elements are delivered as they come. A failure of the prefix or a completion of the suffix
/// is passed on and ends it; after the end, after a `cancel()`, and for a side that is not the
/// current one or has not handed over a subscription, nothing is passed on. `lock` guards every
/// stored variable.
final class ConcatenateSubscription<Suffix, Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Suffix: Publisher, Downstream: Subscriber, Downstream.Input == Suffix.Output, Downstream.Failure == Suffix.Failure {
    private let downstream: Downstream
    private let suffix: Suffix
    private let lock = CombineLock()
    private var current = ConcatenateSideKind.prefix
    private var ended = false
    private var handedOver = false
    private var subscription: (any Subscription)?
    private var demand = Subscribers.Demand.none

    init(downstream: Downstream, suffix: Suffix) {
        self.downstream = downstream
        self.suffix = suffix
    }

    fileprivate func receive(subscription: any Subscription, from side: ConcatenateSideKind) {
        let accepted = lock.withLock { () -> (hands: Bool, demand: Subscribers.Demand)? in
            guard !ended, side == current, self.subscription == nil else { return nil }
            self.subscription = subscription
            defer { handedOver = true }
            return (!handedOver, side == .suffix ? demand : .none)
        }
        guard let accepted else {
            subscription.cancel()
            return
        }
        if accepted.hands {
            downstream.receive(subscription: self)
        }
        if accepted.demand > 0 {
            subscription.request(accepted.demand)
        }
    }

    fileprivate func receive(_ input: Suffix.Output, from side: ConcatenateSideKind) -> Subscribers.Demand {
        let delivers = lock.withLock { () -> Bool in
            guard !ended, side == current, subscription != nil else { return false }
            guard side == .prefix else { return true }
            guard demand > 0 else { return false }
            demand -= 1
            return true
        }
        guard delivers else { return .none }
        let more = downstream.receive(input)
        if side == .prefix {
            lock.withLock { demand += more }
        }
        return more
    }

    fileprivate func receive(completion: Subscribers.Completion<Suffix.Failure>, from side: ConcatenateSideKind) {
        let accepted = lock.withLock { () -> Bool in
            guard !ended, side == current, subscription != nil else { return false }
            subscription = nil
            if side == .prefix, case .finished = completion {
                current = .suffix
            } else {
                ended = true
            }
            return true
        }
        guard accepted else { return }
        if side == .prefix, case .finished = completion {
            suffix.subscribe(ConcatenateSide(concatenation: self, side: .suffix))
        } else {
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let upstream = lock.withLock { () -> (any Subscription)? in
            guard !ended else { return nil }
            self.demand += demand
            return subscription
        }
        upstream?.request(demand)
    }

    func cancel() {
        let upstream = lock.withLock { () -> (any Subscription)? in
            guard !ended else { return nil }
            ended = true
            defer { subscription = nil }
            return subscription
        }
        upstream?.cancel()
    }

    var description: String {
        "Concatenate"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
