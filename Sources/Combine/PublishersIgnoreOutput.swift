// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that drops every element of its upstream and passes on its completion.
    public struct IgnoreOutput<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Never

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Never {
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

/// What `ignoreOutput()` subscribes to its upstream.
///
/// It hands the upstream's subscription to the downstream unchanged and then asks the upstream
/// for an unlimited number itself. It drops every element, handing the upstream back no demand,
/// and passes on every completion it receives.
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
