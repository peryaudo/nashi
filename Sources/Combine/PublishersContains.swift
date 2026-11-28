// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes whether its upstream sent an element equal to a given one.
    public struct Contains<Upstream>: Publisher where Upstream: Publisher, Upstream.Output: Equatable {
        public typealias Output = Bool

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let output: Upstream.Output

        public init(upstream: Upstream, output: Upstream.Output) {
            self.upstream = upstream
            self.output = output
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Bool {
            let output = self.output
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "Contains", downstream: subscriber, initial: false, convertFailure: { $0 }) { result, input in
                guard input == output else { return .continue }
                result = true
                return .finish
            })
        }
    }

    /// A publisher that publishes whether its upstream sent an element for which a closure returns true.
    public struct ContainsWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Bool {
            let predicate = self.predicate
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "ContainsWhere", downstream: subscriber, initial: false, convertFailure: { $0 }) { result, input in
                guard predicate(input) else { return .continue }
                result = true
                return .finish
            })
        }
    }

    /// A publisher that publishes whether its upstream sent an element for which a closure that can throw returns true.
    public struct TryContainsWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == any Error, S.Input == Bool {
            let predicate = self.predicate
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "TryContainsWhere", downstream: subscriber, initial: false, convertFailure: { $0 }) { result, input in
                do {
                    guard try predicate(input) else { return .continue }
                } catch {
                    return .fail(error)
                }
                result = true
                return .finish
            })
        }
    }
}

extension Publishers.Contains: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Contains<Upstream>, rhs: Publishers.Contains<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.output == rhs.output
    }
}

extension Publisher where Self.Output: Equatable {
    /// Publishes whether the upstream sends an element equal to the given one.
    public func contains(_ output: Self.Output) -> Publishers.Contains<Self> {
        Publishers.Contains(upstream: self, output: output)
    }
}

extension Publisher {
    /// Publishes whether the upstream sends an element for which a closure returns true.
    public func contains(where predicate: @escaping (Self.Output) -> Bool) -> Publishers.ContainsWhere<Self> {
        Publishers.ContainsWhere(upstream: self, predicate: predicate)
    }

    /// Publishes whether the upstream sends an element for which a closure that can throw returns true.
    public func tryContains(where predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryContainsWhere<Self> {
        Publishers.TryContainsWhere(upstream: self, predicate: predicate)
    }
}
