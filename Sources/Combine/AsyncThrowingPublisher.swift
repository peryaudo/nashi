// SPDX-License-Identifier: Apache-2.0

/// A publisher that exposes its elements as a throwing asynchronous sequence.
public struct AsyncThrowingPublisher<P>: AsyncSequence where P: Publisher {
    public typealias Element = P.Output

    /// The iterator that produces the elements of the asynchronous publisher sequence.
    public struct Iterator: AsyncIteratorProtocol {
        private let iteration: AsyncValuesIteration<P.Output, P.Failure>

        fileprivate init(_ iteration: AsyncValuesIteration<P.Output, P.Failure>) {
            self.iteration = iteration
        }

        public mutating func next() async throws -> P.Output? {
            try await iteration.subscriber.next().get()
        }
    }

    private let publisher: P

    public init(_ publisher: P) {
        self.publisher = publisher
    }

    public func makeAsyncIterator() -> Iterator {
        let iteration = AsyncValuesIteration<P.Output, P.Failure>()
        publisher.subscribe(iteration.subscriber)
        return Iterator(iteration)
    }
}

extension Publisher {
    /// The elements produced by the publisher, as a throwing asynchronous sequence.
    public var values: AsyncThrowingPublisher<Self> {
        AsyncThrowingPublisher(self)
    }
}
