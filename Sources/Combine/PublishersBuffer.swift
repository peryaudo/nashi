// SPDX-License-Identifier: Apache-2.0

#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Darwin)
import Darwin
#endif

extension Publishers {
    /// How a buffer asks its upstream for elements.
    public enum PrefetchStrategy: Equatable, Hashable {
        case byRequest
        case keepFull
    }

    /// What a buffer does with an element that arrives when it is full.
    public enum BufferingStrategy<Failure> where Failure: Error {
        case dropNewest
        case dropOldest
        case customError(() -> Failure)
    }

    /// A publisher that stores elements of its upstream until the subscriber asks for them.
    public struct Buffer<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let size: Int

        public let prefetch: Publishers.PrefetchStrategy

        public let whenFull: Publishers.BufferingStrategy<Publishers.Buffer<Upstream>.Failure>

        public init(
            upstream: Upstream,
            size: Int,
            prefetch: Publishers.PrefetchStrategy,
            whenFull: Publishers.BufferingStrategy<Publishers.Buffer<Upstream>.Failure>
        ) {
            self.upstream = upstream
            self.size = size
            self.prefetch = prefetch
            self.whenFull = whenFull
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(BufferSubscription(downstream: subscriber, size: size, prefetch: prefetch, whenFull: whenFull))
        }
    }
}

extension Publisher {
    /// Stores elements of this publisher until the subscriber asks for them.
    public func buffer(
        size: Int,
        prefetch: Publishers.PrefetchStrategy,
        whenFull: Publishers.BufferingStrategy<Self.Failure>
    ) -> Publishers.Buffer<Self> {
        Publishers.Buffer(upstream: self, size: size, prefetch: prefetch, whenFull: whenFull)
    }
}

/// What `buffer` subscribes to its upstream; it is also the subscription its downstream receives.
///
/// On the upstream's subscription it asks for `size` elements (`keepFull`) or for all of them
/// (`byRequest`) and only then hands itself to the downstream. Elements are stored until the
/// downstream asks for them; one that arrives with `size` elements stored is handled by
/// `whenFull`, and one that arrives with room and demand goes straight to the downstream. A
/// finish waits behind the stored elements and goes out once the buffer is empty and the
/// downstream has demand; the overflow error does too, but only from a request. Neither goes out
/// after the downstream cancelled. A failure of the upstream goes out at once and discards what
/// is stored. Under `keepFull`, every element delivered from the buffer is
/// asked for again: through the demand `receive(_:)` returns, or by a request after a delivery
/// that the downstream's request started. `lock` guards the fields; no call leaves it held.
/// One thread at a time delivers elements: an element that arrives while another thread delivers
/// is stored for that thread to hand on, and only the delivering thread itself, from inside the
/// downstream, hands an element on directly; a finish from there with demand left goes out at
/// once too, and the delivery in progress still hands on what is stored.
final class BufferSubscription<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let downstream: Downstream
    private let size: Int
    private let prefetch: Publishers.PrefetchStrategy
    private let whenFull: Publishers.BufferingStrategy<Failure>
    private let lock = CombineLock()
    private var values: [Input] = []
    private var state = SubscriptionStatus.awaitingSubscription
    private var downstreamDemand = Subscribers.Demand.none
    /// The completion that waits until the stored elements are delivered.
    private var terminal: Subscribers.Completion<Failure>?
    /// Set while one call delivers elements, so a call that comes back from the downstream, or
    /// comes from another thread, adds its demand or element and leaves the delivery to that call.
    private var draining = false
    /// The thread of the call that set `draining`.
    private var drainer: pthread_t?
    /// Set by a request made while the overflow error waits; only then does the error go out.
    private var overflowReleased = false

    /// What `receive(_:)` decided for an element while it held the lock.
    private enum Arrival {
        case ignored
        /// Handed on at once; `owner` when this call took the delivery and drains after it.
        case direct(owner: Bool)
        case stored
        case overflow(() -> Failure, any Subscription)
    }

    /// What `receive(completion:)` decided while it held the lock.
    private enum Handling {
        case ignored
        case immediate
        case waits
    }

    /// The next thing `drain()` hands the downstream.
    private enum Step {
        case value(Input)
        case completion(Subscribers.Completion<Failure>)
        case stop
    }

    init(downstream: Downstream, size: Int, prefetch: Publishers.PrefetchStrategy, whenFull: Publishers.BufferingStrategy<Failure>) {
        self.downstream = downstream
        self.size = size
        self.prefetch = prefetch
        self.whenFull = whenFull
    }

    func receive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard case .awaitingSubscription = state else { return false }
            state = .subscribed(subscription)
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        switch prefetch {
        case .keepFull:
            subscription.request(.max(size))
        case .byRequest:
            subscription.request(.unlimited)
        }
        downstream.receive(subscription: self)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let arrival = lock.withLock { () -> Arrival in
            guard case .subscribed(let subscription) = state else { return .ignored }
            if case .dropOldest = whenFull, values.count >= size {
                precondition(!values.isEmpty, "Buffer: dropOldest overflow with no element stored (E1)")
            }
            guard terminal == nil else { return .ignored }
            guard values.count >= size else {
                if downstreamDemand > 0 {
                    if !draining, values.isEmpty {
                        draining = true
                        drainer = pthread_self()
                        downstreamDemand -= 1
                        return .direct(owner: true)
                    }
                    if let drainer, pthread_equal(drainer, pthread_self()) != 0 {
                        downstreamDemand -= 1
                        return .direct(owner: false)
                    }
                }
                values.append(input)
                return .stored
            }
            switch whenFull {
            case .dropNewest:
                return .ignored
            case .dropOldest:
                values.removeFirst()
                values.append(input)
                return .ignored
            case .customError(let makeError):
                return .overflow(makeError, subscription)
            }
        }
        switch arrival {
        case .ignored:
            return .none
        case .direct(let owner):
            let more = downstream.receive(input)
            lock.withLock { downstreamDemand += more }
            let delivered = 1 + (owner ? deliver() : 0)
            return prefetch == .keepFull ? .max(delivered) : .none
        case .stored:
            let delivered = drain()
            return prefetch == .keepFull ? .max(delivered) : .none
        case .overflow(let makeError, let subscription):
            let error = makeError()
            subscription.cancel()
            lock.withLock { terminal = .failure(error) }
            return .none
        }
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let handling = lock.withLock { () -> Handling in
            guard case .subscribed = state, terminal == nil else { return .ignored }
            switch completion {
            case .finished:
                if downstreamDemand > 0, let drainer, pthread_equal(drainer, pthread_self()) != 0 {
                    state = .terminal
                    return .immediate
                }
                terminal = .finished
                return .waits
            case .failure:
                state = .terminal
                values = []
                return .immediate
            }
        }
        switch handling {
        case .ignored:
            break
        case .immediate:
            downstream.receive(completion: completion)
        case .waits:
            _ = drain()
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let upstream = lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let subscription) = state else { return nil }
            downstreamDemand += demand
            if case .failure? = terminal { overflowReleased = true }
            return subscription
        }
        guard let upstream else { return }
        let delivered = drain()
        if prefetch == .keepFull, delivered > 0 {
            upstream.request(.max(delivered))
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> SubscriptionStatus in
            let ended = state
            state = .terminal
            return ended
        }
        if case .subscribed(let upstream) = ended {
            upstream.cancel()
        }
    }

    /// Takes the delivery unless another call holds it, and then delivers as `deliver` does;
    /// returns how many elements it delivered.
    private func drain() -> Int {
        let starts = lock.withLock { () -> Bool in
            guard !draining else { return false }
            draining = true
            drainer = pthread_self()
            return true
        }
        guard starts else { return 0 }
        return deliver()
    }

    /// Delivers stored elements while the downstream has demand, then the waiting completion once
    /// nothing is stored (the overflow error only after a request), and gives up the delivery the
    /// caller holds; returns how many elements it delivered.
    private func deliver() -> Int {
        var delivered = 0
        while true {
            let step = lock.withLock { () -> Step in
                guard downstreamDemand > 0 else {
                    draining = false
                    drainer = nil
                    return .stop
                }
                if !values.isEmpty {
                    downstreamDemand -= 1
                    return .value(values.removeFirst())
                }
                draining = false
                drainer = nil
                guard case .subscribed = state, let completion = terminal else { return .stop }
                if case .failure = completion, !overflowReleased { return .stop }
                terminal = nil
                state = .terminal
                return .completion(completion)
            }
            switch step {
            case .stop:
                return delivered
            case .completion(let completion):
                downstream.receive(completion: completion)
                return delivered
            case .value(let value):
                delivered += 1
                let more = downstream.receive(value)
                lock.withLock { downstreamDemand += more }
            }
        }
    }

    var description: String {
        "Buffer"
    }

    var customMirror: Mirror {
        let children: [(label: String?, value: Any)] = lock.withLock {
            [
                ("values", values),
                ("state", state),
                ("downstreamDemand", downstreamDemand),
                ("terminal", terminal as Any),
            ]
        }
        return Mirror(self, children: children)
    }

    var playgroundDescription: Any {
        description
    }
}
