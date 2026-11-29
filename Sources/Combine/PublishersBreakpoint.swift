// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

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
            nashiUnimplemented("Publishers.Breakpoint.init(upstream:receiveSubscription:receiveOutput:receiveCompletion:)")
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Breakpoint.receive(subscriber:)")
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
        nashiUnimplemented("Publisher.breakpoint(receiveSubscription:receiveOutput:receiveCompletion:)")
    }

    /// Raises the debugger signal when the upstream fails.
    public func breakpointOnError() -> Publishers.Breakpoint<Self> {
        nashiUnimplemented("Publisher.breakpointOnError()")
    }
}
