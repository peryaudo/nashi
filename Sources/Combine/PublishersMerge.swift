// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that republishes the elements of two publishers as they arrive.
    public struct Merge<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure, A.Output == B.Output {
        public typealias Output = A.Output

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B) {
            self.a = a
            self.b = b
        }

        public let a: A

        public let b: B

        public func merge<P>(with other: P) -> Publishers.Merge3<A, B, P> where P: Publisher, B.Failure == P.Failure, B.Output == P.Output {
            Publishers.Merge3(a, b, other)
        }

        public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge4<A, B, Z, Y> where Z: Publisher, Y: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
            Publishers.Merge4(a, b, z, y)
        }

        public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge5<A, B, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
            Publishers.Merge5(a, b, z, y, x)
        }

        public func merge<Z, Y, X, W>(with z: Z, _ y: Y, _ x: X, _ w: W) -> Publishers.Merge6<A, B, Z, Y, X, W> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output {
            Publishers.Merge6(a, b, z, y, x, w)
        }

        public func merge<Z, Y, X, W, V>(with z: Z, _ y: Y, _ x: X, _ w: W, _ v: V) -> Publishers.Merge7<A, B, Z, Y, X, W, V> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, V: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output, W.Failure == V.Failure, W.Output == V.Output {
            Publishers.Merge7(a, b, z, y, x, w, v)
        }

        public func merge<Z, Y, X, W, V, U>(with z: Z, _ y: Y, _ x: X, _ w: W, _ v: V, _ u: U) -> Publishers.Merge8<A, B, Z, Y, X, W, V, U> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, V: Publisher, U: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output, W.Failure == V.Failure, W.Output == V.Output, V.Failure == U.Failure, V.Output == U.Output {
            Publishers.Merge8(a, b, z, y, x, w, v, u)
        }

        public func receive<S>(subscriber: S) where S: Subscriber, B.Failure == S.Failure, B.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: 2)
            merger.start()
            a.subscribe(MergeSide(merger, 0))
            b.subscribe(MergeSide(merger, 1))
        }
    }

    /// A publisher that republishes the elements of three publishers as they arrive.
    public struct Merge3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output {
        public typealias Output = A.Output

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C) {
            self.a = a
            self.b = b
            self.c = c
        }

        public let a: A

        public let b: B

        public let c: C

        public func merge<P>(with other: P) -> Publishers.Merge4<A, B, C, P> where P: Publisher, C.Failure == P.Failure, C.Output == P.Output {
            Publishers.Merge4(a, b, c, other)
        }

        public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge5<A, B, C, Z, Y> where Z: Publisher, Y: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
            Publishers.Merge5(a, b, c, z, y)
        }

        public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge6<A, B, C, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
            Publishers.Merge6(a, b, c, z, y, x)
        }

        public func merge<Z, Y, X, W>(with z: Z, _ y: Y, _ x: X, _ w: W) -> Publishers.Merge7<A, B, C, Z, Y, X, W> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output {
            Publishers.Merge7(a, b, c, z, y, x, w)
        }

        public func merge<Z, Y, X, W, V>(with z: Z, _ y: Y, _ x: X, _ w: W, _ v: V) -> Publishers.Merge8<A, B, C, Z, Y, X, W, V> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, V: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output, W.Failure == V.Failure, W.Output == V.Output {
            Publishers.Merge8(a, b, c, z, y, x, w, v)
        }

        public func receive<S>(subscriber: S) where S: Subscriber, C.Failure == S.Failure, C.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: 3)
            merger.start()
            a.subscribe(MergeSide(merger, 0))
            b.subscribe(MergeSide(merger, 1))
            c.subscribe(MergeSide(merger, 2))
        }
    }

    /// A publisher that republishes the elements of four publishers as they arrive.
    public struct Merge4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output {
        public typealias Output = A.Output

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public func merge<P>(with other: P) -> Publishers.Merge5<A, B, C, D, P> where P: Publisher, D.Failure == P.Failure, D.Output == P.Output {
            Publishers.Merge5(a, b, c, d, other)
        }

        public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge6<A, B, C, D, Z, Y> where Z: Publisher, Y: Publisher, D.Failure == Z.Failure, D.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
            Publishers.Merge6(a, b, c, d, z, y)
        }

        public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge7<A, B, C, D, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, D.Failure == Z.Failure, D.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
            Publishers.Merge7(a, b, c, d, z, y, x)
        }

        public func merge<Z, Y, X, W>(with z: Z, _ y: Y, _ x: X, _ w: W) -> Publishers.Merge8<A, B, C, D, Z, Y, X, W> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, D.Failure == Z.Failure, D.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output {
            Publishers.Merge8(a, b, c, d, z, y, x, w)
        }

        public func receive<S>(subscriber: S) where S: Subscriber, D.Failure == S.Failure, D.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: 4)
            merger.start()
            a.subscribe(MergeSide(merger, 0))
            b.subscribe(MergeSide(merger, 1))
            c.subscribe(MergeSide(merger, 2))
            d.subscribe(MergeSide(merger, 3))
        }
    }

    /// A publisher that republishes the elements of five publishers as they arrive.
    public struct Merge5<A, B, C, D, E>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output {
        public typealias Output = A.Output

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public let e: E

        public func merge<P>(with other: P) -> Publishers.Merge6<A, B, C, D, E, P> where P: Publisher, E.Failure == P.Failure, E.Output == P.Output {
            Publishers.Merge6(a, b, c, d, e, other)
        }

        public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge7<A, B, C, D, E, Z, Y> where Z: Publisher, Y: Publisher, E.Failure == Z.Failure, E.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
            Publishers.Merge7(a, b, c, d, e, z, y)
        }

        public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge8<A, B, C, D, E, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, E.Failure == Z.Failure, E.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
            Publishers.Merge8(a, b, c, d, e, z, y, x)
        }

        public func receive<S>(subscriber: S) where S: Subscriber, E.Failure == S.Failure, E.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: 5)
            merger.start()
            a.subscribe(MergeSide(merger, 0))
            b.subscribe(MergeSide(merger, 1))
            c.subscribe(MergeSide(merger, 2))
            d.subscribe(MergeSide(merger, 3))
            e.subscribe(MergeSide(merger, 4))
        }
    }

    /// A publisher that republishes the elements of six publishers as they arrive.
    public struct Merge6<A, B, C, D, E, F>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output {
        public typealias Output = A.Output

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
            self.f = f
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public let e: E

        public let f: F

        public func merge<P>(with other: P) -> Publishers.Merge7<A, B, C, D, E, F, P> where P: Publisher, F.Failure == P.Failure, F.Output == P.Output {
            Publishers.Merge7(a, b, c, d, e, f, other)
        }

        public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge8<A, B, C, D, E, F, Z, Y> where Z: Publisher, Y: Publisher, F.Failure == Z.Failure, F.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
            Publishers.Merge8(a, b, c, d, e, f, z, y)
        }

        public func receive<S>(subscriber: S) where S: Subscriber, F.Failure == S.Failure, F.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: 6)
            merger.start()
            a.subscribe(MergeSide(merger, 0))
            b.subscribe(MergeSide(merger, 1))
            c.subscribe(MergeSide(merger, 2))
            d.subscribe(MergeSide(merger, 3))
            e.subscribe(MergeSide(merger, 4))
            f.subscribe(MergeSide(merger, 5))
        }
    }

    /// A publisher that republishes the elements of seven publishers as they arrive.
    public struct Merge7<A, B, C, D, E, F, G>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output, F.Failure == G.Failure, F.Output == G.Output {
        public typealias Output = A.Output

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
            self.f = f
            self.g = g
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public let e: E

        public let f: F

        public let g: G

        public func merge<P>(with other: P) -> Publishers.Merge8<A, B, C, D, E, F, G, P> where P: Publisher, G.Failure == P.Failure, G.Output == P.Output {
            Publishers.Merge8(a, b, c, d, e, f, g, other)
        }

        public func receive<S>(subscriber: S) where S: Subscriber, G.Failure == S.Failure, G.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: 7)
            merger.start()
            a.subscribe(MergeSide(merger, 0))
            b.subscribe(MergeSide(merger, 1))
            c.subscribe(MergeSide(merger, 2))
            d.subscribe(MergeSide(merger, 3))
            e.subscribe(MergeSide(merger, 4))
            f.subscribe(MergeSide(merger, 5))
            g.subscribe(MergeSide(merger, 6))
        }
    }

    /// A publisher that republishes the elements of eight publishers as they arrive.
    public struct Merge8<A, B, C, D, E, F, G, H>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, H: Publisher, A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output, F.Failure == G.Failure, F.Output == G.Output, G.Failure == H.Failure, G.Output == H.Output {
        public typealias Output = A.Output

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G, _ h: H) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
            self.f = f
            self.g = g
            self.h = h
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public let e: E

        public let f: F

        public let g: G

        public let h: H

        public func receive<S>(subscriber: S) where S: Subscriber, H.Failure == S.Failure, H.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: 8)
            merger.start()
            a.subscribe(MergeSide(merger, 0))
            b.subscribe(MergeSide(merger, 1))
            c.subscribe(MergeSide(merger, 2))
            d.subscribe(MergeSide(merger, 3))
            e.subscribe(MergeSide(merger, 4))
            f.subscribe(MergeSide(merger, 5))
            g.subscribe(MergeSide(merger, 6))
            h.subscribe(MergeSide(merger, 7))
        }
    }

    /// A publisher that republishes the elements of any number of publishers of one type as they arrive.
    public struct MergeMany<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public init(_ upstream: Upstream...) {
            publishers = upstream
        }

        public init<S>(_ upstream: S) where Upstream == S.Element, S: Swift.Sequence {
            publishers = Array(upstream)
        }

        public let publishers: [Upstream]

        public func merge(with other: Upstream) -> Publishers.MergeMany<Upstream> {
            Publishers.MergeMany<Upstream>(publishers + [other])
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let merger = MergeSubscription<S>(downstream: subscriber, count: publishers.count)
            merger.start()
            for (index, publisher) in publishers.enumerated() {
                publisher.subscribe(MergeSide(merger, index))
            }
        }
    }
}

extension Publishers.Merge: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.Merge<A, B>, rhs: Publishers.Merge<A, B>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b
    }
}

extension Publishers.Merge3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.Merge3<A, B, C>, rhs: Publishers.Merge3<A, B, C>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c
    }
}

extension Publishers.Merge4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.Merge4<A, B, C, D>, rhs: Publishers.Merge4<A, B, C, D>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d
    }
}

extension Publishers.Merge5: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable {
    public static func == (lhs: Publishers.Merge5<A, B, C, D, E>, rhs: Publishers.Merge5<A, B, C, D, E>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e
    }
}

extension Publishers.Merge6: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable, F: Equatable {
    public static func == (lhs: Publishers.Merge6<A, B, C, D, E, F>, rhs: Publishers.Merge6<A, B, C, D, E, F>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e && lhs.f == rhs.f
    }
}

extension Publishers.Merge7: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable, F: Equatable, G: Equatable {
    public static func == (lhs: Publishers.Merge7<A, B, C, D, E, F, G>, rhs: Publishers.Merge7<A, B, C, D, E, F, G>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e && lhs.f == rhs.f && lhs.g == rhs.g
    }
}

extension Publishers.Merge8: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable, F: Equatable, G: Equatable, H: Equatable {
    public static func == (lhs: Publishers.Merge8<A, B, C, D, E, F, G, H>, rhs: Publishers.Merge8<A, B, C, D, E, F, G, H>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e && lhs.f == rhs.f && lhs.g == rhs.g && lhs.h == rhs.h
    }
}

extension Publishers.MergeMany: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.MergeMany<Upstream>, rhs: Publishers.MergeMany<Upstream>) -> Bool {
        lhs.publishers == rhs.publishers
    }
}

extension Publisher {
    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge(with other: Self) -> Publishers.MergeMany<Self> {
        Publishers.MergeMany(self, other)
    }

    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge<P>(with other: P) -> Publishers.Merge<Self, P> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        Publishers.Merge(self, other)
    }

    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge<B, C>(with b: B, _ c: C) -> Publishers.Merge3<Self, B, C> where B: Publisher, C: Publisher, Self.Failure == B.Failure, Self.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output {
        Publishers.Merge3(self, b, c)
    }

    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge<B, C, D>(with b: B, _ c: C, _ d: D) -> Publishers.Merge4<Self, B, C, D> where B: Publisher, C: Publisher, D: Publisher, Self.Failure == B.Failure, Self.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output {
        Publishers.Merge4(self, b, c, d)
    }

    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge<B, C, D, E>(with b: B, _ c: C, _ d: D, _ e: E) -> Publishers.Merge5<Self, B, C, D, E> where B: Publisher, C: Publisher, D: Publisher, E: Publisher, Self.Failure == B.Failure, Self.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output {
        Publishers.Merge5(self, b, c, d, e)
    }

    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge<B, C, D, E, F>(with b: B, _ c: C, _ d: D, _ e: E, _ f: F) -> Publishers.Merge6<Self, B, C, D, E, F> where B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, Self.Failure == B.Failure, Self.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output {
        Publishers.Merge6(self, b, c, d, e, f)
    }

    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge<B, C, D, E, F, G>(with b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G) -> Publishers.Merge7<Self, B, C, D, E, F, G> where B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, Self.Failure == B.Failure, Self.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output, F.Failure == G.Failure, F.Output == G.Output {
        Publishers.Merge7(self, b, c, d, e, f, g)
    }

    /// Republishes the elements of this publisher and the given ones as they arrive.
    public func merge<B, C, D, E, F, G, H>(with b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G, _ h: H) -> Publishers.Merge8<Self, B, C, D, E, F, G, H> where B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, H: Publisher, Self.Failure == B.Failure, Self.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output, F.Failure == G.Failure, F.Output == G.Output, G.Failure == H.Failure, G.Output == H.Output {
        Publishers.Merge8(self, b, c, d, e, f, g, h)
    }
}

/// What a merge subscribes to the publisher in place `index`; it hands every event to the one
/// `MergeSubscription` it reports to.
final class MergeSide<Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let merger: MergeSubscription<Downstream>
    private let index: Int

    init(_ merger: MergeSubscription<Downstream>, _ index: Int) {
        self.merger = merger
        self.index = index
    }

    func receive(subscription: any Subscription) {
        merger.receive(subscription: subscription, from: index)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        merger.receive(input, from: index)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        merger.receive(completion: completion, from: index)
    }

    var description: String {
        "Merge"
    }

    var customMirror: Mirror {
        Mirror(self, children: ["parentSubscription": merger])
    }

    var playgroundDescription: Any {
        description
    }
}

/// What a merge does with an element: passes it on under unlimited demand, passes it on against
/// counted demand, or keeps it for a later request.
enum MergeElementOutcome {
    case unlimited, counted, kept
}

/// The subscription the downstream of a merge receives before any publisher is subscribed to.
///
/// While the downstream's demand is unlimited every publisher is asked for unlimited elements and
/// each element is passed on as it comes. Otherwise each publisher is asked for one element at a
/// time: an element that finds demand left is passed on and the publisher is handed back one more;
/// one that finds none replaces the element kept for its publisher, and a later request passes
/// the kept elements on in the order of the publishers while the demand it leaves lasts, adds what
/// the downstream returns for them only afterwards, and asks each of those publishers for one
/// more; elements still kept then go out first at the next element, and all of them at once if
/// the added demand is unlimited. The downstream is finished, and any subscription still held cancelled, once every
/// publisher has finished and no kept element is left; it fails, after every publisher is
/// cancelled, when the first publisher fails. A `cancel()` cancels the publishers and keeps a
/// later failure from being passed on. `lock` guards every stored variable.
final class MergeSubscription<Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    private let downstream: Downstream
    private let lock = CombineLock()
    private var subscriptions: [(any Subscription)?]
    private var received: [Bool]
    private var buffers: [Downstream.Input?]
    private var finished: [Bool]
    private var demand = Subscribers.Demand.none
    private var terminated = false
    private var completed = false

    init(downstream: Downstream, count: Int) {
        self.downstream = downstream
        subscriptions = Array(repeating: nil, count: count)
        received = Array(repeating: false, count: count)
        buffers = Array(repeating: nil, count: count)
        finished = Array(repeating: false, count: count)
    }

    func start() {
        downstream.receive(subscription: self)
    }

    /// Takes the subscriptions still held if every publisher has finished and no element is kept;
    /// the caller holds `lock`.
    private func completion() -> [any Subscription]? {
        guard !completed, !finished.contains(false), !buffers.contains(where: { $0 != nil }) else { return nil }
        completed = true
        terminated = true
        defer { subscriptions = Array(repeating: nil, count: subscriptions.count) }
        return subscriptions.compactMap { $0 }
    }

    private func finish(cancelling upstreams: [any Subscription]) {
        for upstream in upstreams {
            upstream.cancel()
        }
        downstream.receive(completion: .finished)
    }

    fileprivate func receive(subscription: any Subscription, from index: Int) {
        let first = lock.withLock { () -> Subscribers.Demand? in
            guard !received[index], !terminated else { return nil }
            received[index] = true
            subscriptions[index] = subscription
            return demand == .unlimited ? .unlimited : .max(1)
        }
        guard let first else {
            subscription.cancel()
            return
        }
        subscription.request(first)
    }

    fileprivate func receive(_ input: Downstream.Input, from index: Int) -> Subscribers.Demand {
        let (wasUnlimited, catchUp) = lock.withLock { () -> (Bool, Bool) in
            (demand == .unlimited, demand > 0 && buffers.contains(where: { $0 != nil }))
        }
        if wasUnlimited {
            _ = downstream.receive(input)
            return .none
        }
        let (drained, keptMadeUnlimited) = catchUp ? passKept() : ([], false)
        let outcome = lock.withLock { () -> MergeElementOutcome in
            if demand == .unlimited { return .unlimited }
            guard demand > 0 else {
                buffers[index] = input
                return .kept
            }
            demand -= 1
            return .counted
        }
        var madeUnlimited = keptMadeUnlimited
        switch outcome {
        case .kept:
            break
        case .unlimited:
            _ = downstream.receive(input)
        case .counted:
            let more = downstream.receive(input)
            madeUnlimited = lock.withLock { () -> Bool in
                let before = demand == .unlimited
                demand += more
                return !before && demand == .unlimited
            } || madeUnlimited
        }
        let (asks, reply) = lock.withLock { () -> ([(any Subscription, Subscribers.Demand)], Subscribers.Demand) in
            let reply: Subscribers.Demand = outcome == .counted ? .max(1) : .none
            guard !terminated else { return ([], reply) }
            if madeUnlimited {
                return (subscriptions.indices.filter { $0 != index }.compactMap { subscriptions[$0] }.map { ($0, .unlimited) }, .unlimited)
            }
            guard demand != .unlimited else { return ([], reply) }
            return (drained.filter { $0 != index }.compactMap { subscriptions[$0] }.map { ($0, .max(1)) }, reply)
        }
        for (upstream, ask) in asks {
            upstream.request(ask)
        }
        return reply
    }

    fileprivate func receive(completion: Subscribers.Completion<Downstream.Failure>, from index: Int) {
        switch completion {
        case .finished:
            let upstreams = lock.withLock { () -> [any Subscription]? in
                finished[index] = true
                subscriptions[index] = nil
                return self.completion()
            }
            if let upstreams {
                finish(cancelling: upstreams)
            }
        case .failure:
            let upstreams = lock.withLock { () -> [any Subscription]? in
                guard !terminated else { return nil }
                terminated = true
                defer { subscriptions = Array(repeating: nil, count: subscriptions.count) }
                return subscriptions.compactMap { $0 }
            }
            guard let upstreams else { return }
            for upstream in upstreams {
                upstream.cancel()
            }
            downstream.receive(completion: completion)
        }
    }

    /// Passes the kept elements on in the order of the publishers while the demand lasts and adds
    /// what the downstream returns for them once they are passed on; if that makes the demand
    /// unlimited, every element still kept is passed on as well. Returns the publishers whose
    /// elements were passed on and whether the returned demand made the demand unlimited.
    private func passKept() -> (drained: [Int], madeUnlimited: Bool) {
        var drained: [Int] = []
        func pass() -> Subscribers.Demand {
            var returned = Subscribers.Demand.none
            while let next = lock.withLock({ () -> (index: Int, element: Downstream.Input)? in
                guard demand > 0, let index = buffers.firstIndex(where: { $0 != nil }), let element = buffers[index] else { return nil }
                buffers[index] = nil
                demand -= 1
                return (index, element)
            }) {
                drained.append(next.index)
                returned += downstream.receive(next.element)
            }
            return returned
        }
        let returned = pass()
        let madeUnlimited = lock.withLock { () -> Bool in
            let before = demand == .unlimited
            demand += returned
            return !before && demand == .unlimited
        }
        if lock.withLock({ demand == .unlimited }) {
            _ = pass()
        }
        return (drained, madeUnlimited)
    }

    func request(_ demand: Subscribers.Demand) {
        let wasUnlimited = lock.withLock { () -> Bool? in
            guard !terminated else { return nil }
            defer { self.demand += demand }
            return self.demand == .unlimited
        }
        guard let wasUnlimited else { return }
        let drained = passKept().drained
        let (asks, upstreams) = lock.withLock { () -> ([(any Subscription, Subscribers.Demand)], [any Subscription]?) in
            guard !terminated else { return ([], nil) }
            var asks: [(any Subscription, Subscribers.Demand)] = []
            if self.demand == .unlimited {
                if !wasUnlimited {
                    asks = subscriptions.compactMap { $0 }.map { ($0, .unlimited) }
                }
            } else {
                asks = drained.compactMap { subscriptions[$0] }.map { ($0, .max(1)) }
            }
            return (asks, self.completion())
        }
        for (upstream, ask) in asks {
            upstream.request(ask)
        }
        if let upstreams {
            finish(cancelling: upstreams)
        }
    }

    func cancel() {
        let upstreams = lock.withLock { () -> [any Subscription] in
            guard !terminated else { return [] }
            terminated = true
            defer { subscriptions = Array(repeating: nil, count: subscriptions.count) }
            return subscriptions.compactMap { $0 }
        }
        for upstream in upstreams {
            upstream.cancel()
        }
    }

    var description: String {
        "Merge"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
