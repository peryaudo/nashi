// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that pairs up the elements of two publishers into tuples, oldest first.
    public struct Zip<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure {
        public typealias Output = (A.Output, B.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B) {
            nashiUnimplemented("Publishers.Zip.init(_:_:)")
        }

        public let a: A

        public let b: B

        public func receive<S>(subscriber: S) where S: Subscriber, B.Failure == S.Failure, S.Input == (A.Output, B.Output) {
            nashiUnimplemented("Publishers.Zip.receive(subscriber:)")
        }
    }

    /// A publisher that pairs up the elements of three publishers into tuples, oldest first.
    public struct Zip3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, B.Failure == C.Failure {
        public typealias Output = (A.Output, B.Output, C.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C) {
            nashiUnimplemented("Publishers.Zip3.init(_:_:_:)")
        }

        public let a: A

        public let b: B

        public let c: C

        public func receive<S>(subscriber: S) where S: Subscriber, C.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output) {
            nashiUnimplemented("Publishers.Zip3.receive(subscriber:)")
        }
    }

    /// A publisher that pairs up the elements of four publishers into tuples, oldest first.
    public struct Zip4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, B.Failure == C.Failure, C.Failure == D.Failure {
        public typealias Output = (A.Output, B.Output, C.Output, D.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D) {
            nashiUnimplemented("Publishers.Zip4.init(_:_:_:_:)")
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public func receive<S>(subscriber: S) where S: Subscriber, D.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output, D.Output) {
            nashiUnimplemented("Publishers.Zip4.receive(subscriber:)")
        }
    }
}

extension Publishers.Zip: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.Zip<A, B>, rhs: Publishers.Zip<A, B>) -> Bool {
        nashiUnimplemented("Publishers.Zip.==(_:_:)")
    }
}

extension Publishers.Zip3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.Zip3<A, B, C>, rhs: Publishers.Zip3<A, B, C>) -> Bool {
        nashiUnimplemented("Publishers.Zip3.==(_:_:)")
    }
}

extension Publishers.Zip4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.Zip4<A, B, C, D>, rhs: Publishers.Zip4<A, B, C, D>) -> Bool {
        nashiUnimplemented("Publishers.Zip4.==(_:_:)")
    }
}

extension Publisher {
    /// Pairs up the elements of this publisher and the given ones, oldest first, into tuples.
    public func zip<P>(_ other: P) -> Publishers.Zip<Self, P> where P: Publisher, Self.Failure == P.Failure {
        nashiUnimplemented("Publisher.zip(_:)")
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, through a closure.
    public func zip<P, T>(_ other: P, _ transform: @escaping (Self.Output, P.Output) -> T) -> Publishers.Map<Publishers.Zip<Self, P>, T> where P: Publisher, Self.Failure == P.Failure {
        nashiUnimplemented("Publisher.zip(_:_:)")
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, into tuples.
    public func zip<P, Q>(_ publisher1: P, _ publisher2: Q) -> Publishers.Zip3<Self, P, Q> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        nashiUnimplemented("Publisher.zip(_:_:)")
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, through a closure.
    public func zip<P, Q, T>(_ publisher1: P, _ publisher2: Q, _ transform: @escaping (Self.Output, P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.Zip3<Self, P, Q>, T> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        nashiUnimplemented("Publisher.zip(_:_:_:)")
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, into tuples.
    public func zip<P, Q, R>(_ publisher1: P, _ publisher2: Q, _ publisher3: R) -> Publishers.Zip4<Self, P, Q, R> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        nashiUnimplemented("Publisher.zip(_:_:_:)")
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, through a closure.
    public func zip<P, Q, R, T>(_ publisher1: P, _ publisher2: Q, _ publisher3: R, _ transform: @escaping (Self.Output, P.Output, Q.Output, R.Output) -> T) -> Publishers.Map<Publishers.Zip4<Self, P, Q, R>, T> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        nashiUnimplemented("Publisher.zip(_:_:_:_:)")
    }
}
