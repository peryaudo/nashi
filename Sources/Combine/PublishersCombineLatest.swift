// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that combines the latest elements of two publishers into tuples.
    public struct CombineLatest<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure {
        public typealias Output = (A.Output, B.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B) {
            nashiUnimplemented("Publishers.CombineLatest.init(_:_:)")
        }

        public let a: A

        public let b: B

        public func receive<S>(subscriber: S) where S: Subscriber, B.Failure == S.Failure, S.Input == (A.Output, B.Output) {
            nashiUnimplemented("Publishers.CombineLatest.receive(subscriber:)")
        }
    }

    /// A publisher that combines the latest elements of three publishers into tuples.
    public struct CombineLatest3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, B.Failure == C.Failure {
        public typealias Output = (A.Output, B.Output, C.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C) {
            nashiUnimplemented("Publishers.CombineLatest3.init(_:_:_:)")
        }

        public let a: A

        public let b: B

        public let c: C

        public func receive<S>(subscriber: S) where S: Subscriber, C.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output) {
            nashiUnimplemented("Publishers.CombineLatest3.receive(subscriber:)")
        }
    }

    /// A publisher that combines the latest elements of four publishers into tuples.
    public struct CombineLatest4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, B.Failure == C.Failure, C.Failure == D.Failure {
        public typealias Output = (A.Output, B.Output, C.Output, D.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D) {
            nashiUnimplemented("Publishers.CombineLatest4.init(_:_:_:_:)")
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public func receive<S>(subscriber: S) where S: Subscriber, D.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output, D.Output) {
            nashiUnimplemented("Publishers.CombineLatest4.receive(subscriber:)")
        }
    }
}

extension Publishers.CombineLatest: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.CombineLatest<A, B>, rhs: Publishers.CombineLatest<A, B>) -> Bool {
        nashiUnimplemented("Publishers.CombineLatest.==(_:_:)")
    }
}

extension Publishers.CombineLatest3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.CombineLatest3<A, B, C>, rhs: Publishers.CombineLatest3<A, B, C>) -> Bool {
        nashiUnimplemented("Publishers.CombineLatest3.==(_:_:)")
    }
}

extension Publishers.CombineLatest4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.CombineLatest4<A, B, C, D>, rhs: Publishers.CombineLatest4<A, B, C, D>) -> Bool {
        nashiUnimplemented("Publishers.CombineLatest4.==(_:_:)")
    }
}

extension Publisher {
    /// Combines the latest elements of this publisher and the given ones through a closure.
    public func combineLatest<P, T>(_ other: P, _ transform: @escaping (Self.Output, P.Output) -> T) -> Publishers.Map<Publishers.CombineLatest<Self, P>, T> where P: Publisher, Self.Failure == P.Failure {
        nashiUnimplemented("Publisher.combineLatest(_:_:)")
    }

    /// Combines the latest elements of this publisher and the given ones into tuples.
    public func combineLatest<P>(_ other: P) -> Publishers.CombineLatest<Self, P> where P: Publisher, Self.Failure == P.Failure {
        nashiUnimplemented("Publisher.combineLatest(_:)")
    }

    /// Combines the latest elements of this publisher and the given ones through a closure.
    public func combineLatest<P, Q, T>(_ publisher1: P, _ publisher2: Q, _ transform: @escaping (Self.Output, P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.CombineLatest3<Self, P, Q>, T> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        nashiUnimplemented("Publisher.combineLatest(_:_:_:)")
    }

    /// Combines the latest elements of this publisher and the given ones into tuples.
    public func combineLatest<P, Q>(_ publisher1: P, _ publisher2: Q) -> Publishers.CombineLatest3<Self, P, Q> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        nashiUnimplemented("Publisher.combineLatest(_:_:)")
    }

    /// Combines the latest elements of this publisher and the given ones through a closure.
    public func combineLatest<P, Q, R, T>(_ publisher1: P, _ publisher2: Q, _ publisher3: R, _ transform: @escaping (Self.Output, P.Output, Q.Output, R.Output) -> T) -> Publishers.Map<Publishers.CombineLatest4<Self, P, Q, R>, T> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        nashiUnimplemented("Publisher.combineLatest(_:_:_:_:)")
    }

    /// Combines the latest elements of this publisher and the given ones into tuples.
    public func combineLatest<P, Q, R>(_ publisher1: P, _ publisher2: Q, _ publisher3: R) -> Publishers.CombineLatest4<Self, P, Q, R> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        nashiUnimplemented("Publisher.combineLatest(_:_:_:)")
    }
}
