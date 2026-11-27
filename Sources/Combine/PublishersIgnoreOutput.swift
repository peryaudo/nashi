// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that drops the elements of its upstream and passes on its completion.
    public struct IgnoreOutput<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Never

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == Never, Upstream.Failure == S.Failure {
            upstream.subscribe(IgnoreOutputSubscriber<Upstream.Output, S>(downstream: subscriber))
        }
    }
}

extension Publishers.IgnoreOutput: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.IgnoreOutput<Upstream>, rhs: Publishers.IgnoreOutput<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream
    }
}

extension Publisher {
    /// Drops every element and passes on the completion.
    public func ignoreOutput() -> Publishers.IgnoreOutput<Self> {
        Publishers.IgnoreOutput(upstream: self)
    }
}

/// What `ignoreOutput()` subscribes to its upstream: it hands every subscription of the upstream to
/// the downstream unchanged and then asks it for an unlimited demand of its own, drops every
/// element, and passes on every completion. It keeps no state.
final class IgnoreOutputSubscriber<Input, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Downstream.Input == Never {
    typealias Failure = Downstream.Failure

    private let downstream: Downstream

    init(downstream: Downstream) {
        self.downstream = downstream
    }

    func receive(subscription: any Subscription) {
        downstream.receive(subscription: subscription)
        subscription.request(.unlimited)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        downstream.receive(completion: completion)
    }

    var description: String {
        "IgnoreOutput"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
