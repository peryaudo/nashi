// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes the elements of its upstream whose positions lie in a range.
    public struct Output<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let range: CountableRange<Int>

        public init(upstream: Upstream, range: CountableRange<Int>) {
            nashiUnimplemented("Publishers.Output.init(upstream:range:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Output.receive(subscriber:)")
        }
    }
}

extension Publishers.Output: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Output<Upstream>, rhs: Publishers.Output<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Output.==(_:_:)")
    }
}

extension Publisher {
    /// Republishes elements up to the given count.
    public func prefix(_ maxLength: Int) -> Publishers.Output<Self> {
        nashiUnimplemented("Publisher.prefix(_:)")
    }

    /// Publishes the element at the given position of the stream.
    public func output(at index: Int) -> Publishers.Output<Self> {
        nashiUnimplemented("Publisher.output(at:)")
    }

    /// Publishes the elements whose positions in the stream lie in the given range.
    public func output<R>(in range: R) -> Publishers.Output<Self> where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("Publisher.output(in:)")
    }
}
