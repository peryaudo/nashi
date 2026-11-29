// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that exposes its elements as an asynchronous sequence.
public struct AsyncPublisher<P>: AsyncSequence where P: Publisher, P.Failure == Never {
    public typealias Element = P.Output

    /// The iterator that produces the elements of the asynchronous publisher sequence.
    public struct Iterator: AsyncIteratorProtocol {
        public mutating func next() async -> P.Output? {
            nashiUnimplemented("AsyncPublisher.Iterator.next()")
        }
    }

    public init(_ publisher: P) {
        nashiUnimplemented("AsyncPublisher.init(_:)")
    }

    public func makeAsyncIterator() -> Iterator {
        nashiUnimplemented("AsyncPublisher.makeAsyncIterator()")
    }
}

extension Publisher where Self.Failure == Never {
    /// The elements produced by the publisher, as an asynchronous sequence.
    public var values: AsyncPublisher<Self> {
        nashiUnimplemented("Publisher.values")
    }
}
