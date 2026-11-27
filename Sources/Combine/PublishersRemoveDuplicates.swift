// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that drops an element a closure finds to be a duplicate of the one before it.
    public struct RemoveDuplicates<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Publishers.RemoveDuplicates<Upstream>.Output, Publishers.RemoveDuplicates<Upstream>.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Publishers.RemoveDuplicates<Upstream>.Output, Publishers.RemoveDuplicates<Upstream>.Output) -> Bool) {
            nashiUnimplemented("Publishers.RemoveDuplicates.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.RemoveDuplicates.receive(subscriber:)")
        }
    }

    /// A publisher that drops an element a closure that can throw finds to be a duplicate of the one before it.
    public struct TryRemoveDuplicates<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Publishers.TryRemoveDuplicates<Upstream>.Output, Publishers.TryRemoveDuplicates<Upstream>.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Publishers.TryRemoveDuplicates<Upstream>.Output, Publishers.TryRemoveDuplicates<Upstream>.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryRemoveDuplicates.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryRemoveDuplicates.receive(subscriber:)")
        }
    }
}

extension Publisher where Self.Output: Equatable {
    /// Drops an element that equals the one before it.
    public func removeDuplicates() -> Publishers.RemoveDuplicates<Self> {
        nashiUnimplemented("Publisher.removeDuplicates()")
    }
}

extension Publisher {
    /// Drops an element a closure finds to be a duplicate of the one before it.
    public func removeDuplicates(by predicate: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.RemoveDuplicates<Self> {
        nashiUnimplemented("Publisher.removeDuplicates(by:)")
    }

    /// Drops an element a closure that can throw finds to be a duplicate of the one before it.
    public func tryRemoveDuplicates(by predicate: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryRemoveDuplicates<Self> {
        nashiUnimplemented("Publisher.tryRemoveDuplicates(by:)")
    }
}
