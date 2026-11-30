// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that gives each subscriber one element and then finishes.
public struct Just<Output>: Publisher {
    public typealias Failure = Never

    public let output: Output

    public init(_ output: Output) {
        self.output = output
    }

    public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, Output == S.Input {
        subscriber.receive(subscription: Inner(value: output, downstream: subscriber))
    }

    /// The subscription of one subscriber: the first positive request delivers the value and the
    /// completion, and the subscription lets go of the subscriber then or when it is cancelled.
    /// A request for no elements ends the process in every state, so the demand is checked first.
    private final class Inner<Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
    where Downstream: Subscriber, Downstream.Input == Output, Downstream.Failure == Never {
        private let value: Output
        private var downstream: Downstream?

        init(value: Output, downstream: Downstream) {
            self.value = value
            self.downstream = downstream
        }

        func request(_ demand: Subscribers.Demand) {
            precondition(demand > 0, "Just: a subscription request must be for at least one value")
            guard let downstream else { return }
            self.downstream = nil
            _ = downstream.receive(value)
            downstream.receive(completion: .finished)
        }

        func cancel() {
            downstream = nil
        }

        var description: String {
            "Just"
        }

        var customMirror: Mirror {
            Mirror(self, unlabeledChildren: [value])
        }

        var playgroundDescription: Any {
            description
        }
    }
}

extension Just: Equatable where Output: Equatable {
    public static func == (lhs: Just<Output>, rhs: Just<Output>) -> Bool {
        lhs.output == rhs.output
    }
}

extension Just {
    public func retry(_ times: Int) -> Just<Output> {
        self
    }
}
