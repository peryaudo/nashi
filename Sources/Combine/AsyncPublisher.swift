// SPDX-License-Identifier: Apache-2.0

/// A publisher that exposes its elements as an asynchronous sequence.
public struct AsyncPublisher<P>: AsyncSequence where P: Publisher, P.Failure == Never {
    public typealias Element = P.Output

    /// The iterator that produces the elements of the asynchronous publisher sequence.
    public struct Iterator: AsyncIteratorProtocol {
        private let iteration: AsyncValuesIteration<P.Output, Never>

        fileprivate init(_ iteration: AsyncValuesIteration<P.Output, Never>) {
            self.iteration = iteration
        }

        public mutating func next() async -> P.Output? {
            switch await iteration.subscriber.next() {
            case .success(let element):
                return element
            case .failure(let never):
                switch never {}
            }
        }
    }

    private let publisher: P

    public init(_ publisher: P) {
        self.publisher = publisher
    }

    public func makeAsyncIterator() -> Iterator {
        let iteration = AsyncValuesIteration<P.Output, Never>()
        publisher.subscribe(iteration.subscriber)
        return Iterator(iteration)
    }
}

extension Publisher where Self.Failure == Never {
    /// The elements produced by the publisher, as an asynchronous sequence.
    public var values: AsyncPublisher<Self> {
        AsyncPublisher(self)
    }
}
