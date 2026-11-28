// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that, when its upstream fails, continues with a publisher made from the failure or fails with the error its handler throws.
    public struct TryCatch<Upstream, NewPublisher>: Publisher where Upstream: Publisher, NewPublisher: Publisher, Upstream.Output == NewPublisher.Output {
        public typealias Output = Upstream.Output

        public typealias Failure = Error

        public let upstream: Upstream

        public let handler: (Upstream.Failure) throws -> NewPublisher

        public init(upstream: Upstream, handler: @escaping (Upstream.Failure) throws -> NewPublisher) {
            self.upstream = upstream
            self.handler = handler
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == any Error {
            let handler = self.handler
            let inner = CatchSubscription<Upstream, NewPublisher, S>(name: "TryCatch", downstream: subscriber, handler: { failure in
                do {
                    return .success(try handler(failure))
                } catch {
                    return .failure(error)
                }
            }, replacementFailure: { $0 })
            upstream.subscribe(CatchUpstreamSide(inner: inner))
        }
    }
}

extension Publisher {
    /// Replaces this publisher, when it fails, with the publisher `handler` makes from the failure, or fails with the error `handler` throws.
    public func tryCatch<P>(_ handler: @escaping (Self.Failure) throws -> P) -> Publishers.TryCatch<Self, P> where P: Publisher, Self.Output == P.Output {
        Publishers.TryCatch(upstream: self, handler: handler)
    }
}
