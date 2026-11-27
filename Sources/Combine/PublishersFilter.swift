// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that passes on the elements of its upstream for which a closure returns true.
    public struct Filter<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let isIncluded: (Upstream.Output) -> Bool

        public init(upstream: Upstream, isIncluded: @escaping (Upstream.Output) -> Bool) {
            nashiUnimplemented("Publishers.Filter.init(upstream:isIncluded:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Filter.receive(subscriber:)")
        }
    }

    /// A publisher that passes on the elements of its upstream for which a closure that can throw returns true.
    public struct TryFilter<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let isIncluded: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, isIncluded: @escaping (Upstream.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryFilter.init(upstream:isIncluded:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryFilter.receive(subscriber:)")
        }
    }
}

extension Publishers.Filter {
    public func filter(_ isIncluded: @escaping (Publishers.Filter<Upstream>.Output) -> Bool) -> Publishers.Filter<Upstream> {
        nashiUnimplemented("Publishers.Filter.filter(_:)")
    }

    public func tryFilter(_ isIncluded: @escaping (Publishers.Filter<Upstream>.Output) throws -> Bool) -> Publishers.TryFilter<Upstream> {
        nashiUnimplemented("Publishers.Filter.tryFilter(_:)")
    }
}

extension Publishers.TryFilter {
    public func filter(_ isIncluded: @escaping (Publishers.TryFilter<Upstream>.Output) -> Bool) -> Publishers.TryFilter<Upstream> {
        nashiUnimplemented("Publishers.TryFilter.filter(_:)")
    }

    public func tryFilter(_ isIncluded: @escaping (Publishers.TryFilter<Upstream>.Output) throws -> Bool) -> Publishers.TryFilter<Upstream> {
        nashiUnimplemented("Publishers.TryFilter.tryFilter(_:)")
    }
}

extension Publisher {
    /// Passes on the elements for which a closure returns true.
    public func filter(_ isIncluded: @escaping (Self.Output) -> Bool) -> Publishers.Filter<Self> {
        nashiUnimplemented("Publisher.filter(_:)")
    }

    /// Passes on the elements for which a closure that can throw returns true.
    public func tryFilter(_ isIncluded: @escaping (Self.Output) throws -> Bool) -> Publishers.TryFilter<Self> {
        nashiUnimplemented("Publisher.tryFilter(_:)")
    }
}
