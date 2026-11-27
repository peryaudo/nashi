// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes how many elements its upstream sent when the upstream finishes.
    public struct Count<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Int

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Int {
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, S>(name: "Count", downstream: subscriber, initial: 0, failure: { $0 }) { result, _ in
                result = result.map { $0 + 1 }
                return .proceed
            })
        }
    }
}

extension Publishers.Count: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Count<Upstream>, rhs: Publishers.Count<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream
    }
}

extension Publisher {
    /// Publishes the number of elements once the upstream finishes.
    public func count() -> Publishers.Count<Self> {
        Publishers.Count(upstream: self)
    }
}
