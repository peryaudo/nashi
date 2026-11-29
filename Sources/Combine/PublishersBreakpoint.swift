// SPDX-License-Identifier: Apache-2.0

#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Darwin)
import Darwin
#endif

extension Publishers {
    /// A publisher that raises the debugger signal when one of the closures it was given asks for it.
    public struct Breakpoint<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let receiveSubscription: ((any Subscription) -> Bool)?

        public let receiveOutput: ((Upstream.Output) -> Bool)?

        public let receiveCompletion: ((Subscribers.Completion<Publishers.Breakpoint<Upstream>.Failure>) -> Bool)?

        public init(
            upstream: Upstream,
            receiveSubscription: ((any Subscription) -> Bool)? = nil,
            receiveOutput: ((Upstream.Output) -> Bool)? = nil,
            receiveCompletion: ((Subscribers.Completion<Publishers.Breakpoint<Upstream>.Failure>) -> Bool)? = nil
        ) {
            self.upstream = upstream
            self.receiveSubscription = receiveSubscription
            self.receiveOutput = receiveOutput
            self.receiveCompletion = receiveCompletion
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(
                BreakpointSubscriber(
                    receiveSubscription: receiveSubscription,
                    receiveOutput: receiveOutput,
                    receiveCompletion: receiveCompletion,
                    downstream: subscriber
                )
            )
        }
    }
}

extension Publisher {
    /// Raises the debugger signal when one of the given closures returns true.
    public func breakpoint(
        receiveSubscription: ((any Subscription) -> Bool)? = nil,
        receiveOutput: ((Self.Output) -> Bool)? = nil,
        receiveCompletion: ((Subscribers.Completion<Self.Failure>) -> Bool)? = nil
    ) -> Publishers.Breakpoint<Self> {
        Publishers.Breakpoint(
            upstream: self,
            receiveSubscription: receiveSubscription,
            receiveOutput: receiveOutput,
            receiveCompletion: receiveCompletion
        )
    }

    /// Raises the debugger signal when the upstream fails.
    public func breakpointOnError() -> Publishers.Breakpoint<Self> {
        Publishers.Breakpoint(upstream: self, receiveCompletion: { completion in
            if case .failure = completion {
                return true
            }
            return false
        })
    }
}

/// What `Breakpoint` subscribes to its upstream: a value that asks its closure about each
/// subscription, element, and completion, raises `SIGTRAP` when the closure answers `true`, and
/// then passes the event on; the downstream receives the upstream's subscription itself.
struct BreakpointSubscriber<Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    let combineIdentifier = CombineIdentifier()
    private let receiveSubscription: ((any Subscription) -> Bool)?
    private let receiveOutput: ((Input) -> Bool)?
    private let receiveCompletion: ((Subscribers.Completion<Failure>) -> Bool)?
    private let downstream: Downstream

    init(
        receiveSubscription: ((any Subscription) -> Bool)?,
        receiveOutput: ((Input) -> Bool)?,
        receiveCompletion: ((Subscribers.Completion<Failure>) -> Bool)?,
        downstream: Downstream
    ) {
        self.receiveSubscription = receiveSubscription
        self.receiveOutput = receiveOutput
        self.receiveCompletion = receiveCompletion
        self.downstream = downstream
    }

    private func stop(if answer: Bool?) {
        if answer == true {
            raise(SIGTRAP)
        }
    }

    func receive(subscription: any Subscription) {
        stop(if: receiveSubscription?(subscription))
        downstream.receive(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        stop(if: receiveOutput?(input))
        return downstream.receive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        stop(if: receiveCompletion?(completion))
        downstream.receive(completion: completion)
    }

    var description: String {
        "Breakpoint"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
