// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes the elements of its upstream whose positions lie in a range.
    public struct Output<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let range: CountableRange<Int>

        public init(upstream: Upstream, range: CountableRange<Int>) {
            precondition(range.lowerBound >= 0, "Publishers.Output was made with a negative position")
            self.upstream = upstream
            self.range = range
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(OutputSubscription(downstream: subscriber, range: range))
        }
    }
}

extension Publishers.Output: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Output<Upstream>, rhs: Publishers.Output<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.range == rhs.range
    }
}

extension Publisher {
    /// Republishes elements up to the given count.
    public func prefix(_ maxLength: Int) -> Publishers.Output<Self> {
        precondition(maxLength >= 0, "prefix(_:) was given a negative count")
        return Publishers.Output(upstream: self, range: 0..<maxLength)
    }

    /// Publishes the element at the given position of the stream.
    public func output(at index: Int) -> Publishers.Output<Self> {
        precondition(index <= Int.max - 2, "output(at:) was given a position too large to publish")
        return Publishers.Output(upstream: self, range: index..<(index + 1))
    }

    /// Publishes the elements whose positions in the stream lie in the given range.
    public func output<R>(in range: R) -> Publishers.Output<Self> where R: RangeExpression, R.Bound == Int {
        Publishers.Output(upstream: self, range: range.relative(to: 0..<Int.max))
    }
}

/// What `prefix(_:)`, `output(at:)`, and `output(in:)` subscribe to their upstream; it is also the
/// subscription its downstream receives, once the upstream handed one over.
///
/// The requests of the downstream are passed on. Every element counts toward the position, also
/// one before the subscription or after a completion or a `cancel()`: one before the range is
/// dropped with a demand of one handed back, one in the range is delivered, and the end of the
/// range, reached with its last element or with an element after it, cancels the upstream and
/// finishes the downstream if the upstream's subscription is still held; after the end of the range
/// no element is delivered. A completion is passed on only while the upstream's subscription is
/// held, and a completion or a `cancel()` lets go of it, so no request or completion reaches across
/// afterwards. `lock` guards every stored variable.
final class OutputSubscription<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let downstream: Downstream
    private let range: CountableRange<Int>
    private let lock = CombineLock()
    private var upstream: (any Subscription)?
    private var handedOver = false
    private var position = 0
    private var ended = false

    init(downstream: Downstream, range: CountableRange<Int>) {
        self.downstream = downstream
        self.range = range
    }

    func receive(subscription: any Subscription) {
        let hands = lock.withLock { () -> Bool? in
            guard upstream == nil else { return nil }
            upstream = subscription
            defer { handedOver = true }
            return !handedOver
        }
        guard let hands else {
            subscription.cancel()
            return
        }
        if hands {
            downstream.receive(subscription: self)
        }
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let index = lock.withLock { () -> Int? in
            guard !ended else { return nil }
            let index = position
            if position < Int.max {
                position += 1
            }
            return index
        }
        guard let index else { return .none }
        if index < range.lowerBound {
            return .max(1)
        }
        guard index < range.upperBound else {
            end()
            return .none
        }
        let demand = downstream.receive(input)
        if index >= range.upperBound - 1 {
            end()
        }
        return demand
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let held = lock.withLock { () -> Bool in
            defer { upstream = nil }
            return upstream != nil
        }
        if held {
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        lock.withLock { upstream }?.request(demand)
    }

    func cancel() {
        lock.withLock { () -> (any Subscription)? in
            defer { upstream = nil }
            return upstream
        }?.cancel()
    }

    /// Marks the end of the range and, if the upstream's subscription is held, cancels it and
    /// finishes the downstream.
    private func end() {
        let held = lock.withLock { () -> (any Subscription)? in
            ended = true
            defer { upstream = nil }
            return upstream
        }
        guard let held else { return }
        held.cancel()
        downstream.receive(completion: .finished)
    }

    var description: String {
        "Output"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
