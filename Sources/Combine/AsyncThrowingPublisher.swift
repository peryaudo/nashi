// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that exposes its elements as a throwing asynchronous sequence.
public struct AsyncThrowingPublisher<P>: AsyncSequence where P: Publisher {
    public typealias Element = P.Output

    /// The iterator that produces the elements of the asynchronous publisher sequence.
    public struct Iterator: AsyncIteratorProtocol {
        public mutating func next() async throws -> P.Output? {
            nashiUnimplemented("AsyncThrowingPublisher.Iterator.next()")
        }
    }

    public init(_ publisher: P) {
        nashiUnimplemented("AsyncThrowingPublisher.init(_:)")
    }

    public func makeAsyncIterator() -> Iterator {
        nashiUnimplemented("AsyncThrowingPublisher.makeAsyncIterator()")
    }
}

extension Publisher {
    /// The elements produced by the publisher, as a throwing asynchronous sequence.
    public var values: AsyncThrowingPublisher<Self> {
        nashiUnimplemented("Publisher.values")
    }
}
