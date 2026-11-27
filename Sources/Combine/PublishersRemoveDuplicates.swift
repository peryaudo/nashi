// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that drops an element a closure finds to be a duplicate of the one before it.
    public struct RemoveDuplicates<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Publishers.RemoveDuplicates<Upstream>.Output, Publishers.RemoveDuplicates<Upstream>.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Publishers.RemoveDuplicates<Upstream>.Output, Publishers.RemoveDuplicates<Upstream>.Output) -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let predicate = self.predicate
            upstream.subscribe(DroppingSubscription<Upstream.Output, Upstream.Failure, S>(name: "RemoveDuplicates", keepsLast: true, downstream: subscriber, failure: { $0 }) { input, last in
                guard let last else { return .publish(input) }
                return predicate(last, input) ? .drop : .publish(input)
            })
        }
    }

    /// A publisher that drops an element a closure that can throw finds to be a duplicate of the one before it.
    public struct TryRemoveDuplicates<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Publishers.TryRemoveDuplicates<Upstream>.Output, Publishers.TryRemoveDuplicates<Upstream>.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Publishers.TryRemoveDuplicates<Upstream>.Output, Publishers.TryRemoveDuplicates<Upstream>.Output) throws -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == any Error {
            let predicate = self.predicate
            upstream.subscribe(DroppingSubscription<Upstream.Output, Upstream.Failure, S>(name: "TryRemoveDuplicates", keepsLast: true, downstream: subscriber, failure: { $0 }) { input, last in
                guard let last else { return .publish(input) }
                do {
                    return try predicate(last, input) ? .drop : .publish(input)
                } catch {
                    return .fail(error)
                }
            })
        }
    }
}

extension Publisher where Self.Output: Equatable {
    /// Drops an element that equals the one before it.
    public func removeDuplicates() -> Publishers.RemoveDuplicates<Self> {
        Publishers.RemoveDuplicates(upstream: self, predicate: ==)
    }
}

extension Publisher {
    /// Drops an element a closure finds to be a duplicate of the one before it.
    public func removeDuplicates(by predicate: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.RemoveDuplicates<Self> {
        Publishers.RemoveDuplicates(upstream: self, predicate: predicate)
    }

    /// Drops an element a closure that can throw finds to be a duplicate of the one before it.
    public func tryRemoveDuplicates(by predicate: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryRemoveDuplicates<Self> {
        Publishers.TryRemoveDuplicates(upstream: self, predicate: predicate)
    }
}
