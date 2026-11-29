// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that encodes each element of its upstream with an encoder.
    public struct Encode<Upstream, Coder>: Publisher
    where Upstream: Publisher, Coder: TopLevelEncoder, Upstream.Output: Encodable {
        public typealias Output = Coder.Output
        public typealias Failure = Error

        public let upstream: Upstream

        private let encoder: Coder

        public init(upstream: Upstream, encoder: Coder) {
            self.upstream = upstream
            self.encoder = encoder
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Coder.Output == S.Input, S.Failure == any Error {
            let encoder = self.encoder
            upstream.subscribe(CodingSubscription<Upstream.Output, Upstream.Failure, S>(name: "Encode", downstream: subscriber) { input in
                try encoder.encode(input)
            })
        }
    }
}

extension Publisher where Self.Output: Encodable {
    /// Encodes each element of this publisher with an encoder.
    public func encode<Coder>(encoder: Coder) -> Publishers.Encode<Self, Coder> where Coder: TopLevelEncoder {
        Publishers.Encode(upstream: self, encoder: encoder)
    }
}

/// What `encode` and `decode` subscribe to their upstream; it is also the subscription their
/// downstream receives.
///
/// It hands itself to the downstream as soon as the upstream's subscription arrives and passes
/// requests on unchanged. Each element goes through `code`; when that throws, it cancels the
/// upstream and fails the downstream with the error. Once it has ended, by a throw, a completion,
/// or a cancel, it passes on nothing more. `lock` guards `finished` and `upstreamSubscription`;
/// the coder and the downstream are called without it held.
final class CodingSubscription<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber, Downstream.Failure == any Error {
    private let name: String
    private let downstream: Downstream
    private let code: (Input) throws -> Downstream.Input
    private let lock = CombineLock()
    private var finished = false
    private var upstreamSubscription: (any Subscription)?

    init(name: String, downstream: Downstream, code: @escaping (Input) throws -> Downstream.Input) {
        self.name = name
        self.downstream = downstream
        self.code = code
    }

    func receive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard !finished, upstreamSubscription == nil else { return false }
            upstreamSubscription = subscription
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        downstream.receive(subscription: self)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        guard !lock.withLock({ finished }) else { return .none }
        let output: Downstream.Input
        do {
            output = try code(input)
        } catch {
            let upstream = end()
            upstream?.cancel()
            downstream.receive(completion: .failure(error))
            return .none
        }
        return downstream.receive(output)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        guard !lock.withLock({ finished }) else { return }
        _ = end()
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let error):
            downstream.receive(completion: .failure(error))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let upstream = lock.withLock { upstreamSubscription }
        upstream?.request(demand)
    }

    func cancel() {
        let upstream = end()
        upstream?.cancel()
    }

    /// Marks the subscription as ended and returns the upstream's subscription it held.
    private func end() -> (any Subscription)? {
        lock.withLock {
            finished = true
            let upstream = upstreamSubscription
            upstreamSubscription = nil
            return upstream
        }
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let children: [(label: String?, value: Any)] = lock.withLock {
            [
                ("downstream", downstream),
                ("finished", finished),
                ("upstreamSubscription", upstreamSubscription as Any),
            ]
        }
        return Mirror(self, children: children)
    }

    var playgroundDescription: Any {
        description
    }
}
