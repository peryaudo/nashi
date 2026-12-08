// SPDX-License-Identifier: Apache-2.0

extension Subscribers {
    /// A subscriber that requests an unlimited number of values and runs closures.
    public final class Sink<Input, Failure>: Subscriber, Cancellable, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible where Failure: Error {
        public private(set) var receiveValue: (Input) -> Void

        public private(set) var receiveCompletion: (Subscribers.Completion<Failure>) -> Void

        private var status = SubscriptionStatus.awaitingSubscription

        public init(receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void, receiveValue: @escaping (Input) -> Void) {
            self.receiveCompletion = receiveCompletion
            self.receiveValue = receiveValue
        }

        public func receive(subscription: any Subscription) {
            guard case .awaitingSubscription = status else {
                subscription.cancel()
                return
            }
            status = .subscribed(subscription)
            subscription.request(.unlimited)
        }

        public func receive(_ value: Input) -> Subscribers.Demand {
            if case .terminal = status { return .none }
            receiveValue(value)
            return .none
        }

        public func receive(completion: Subscribers.Completion<Failure>) {
            if case .terminal = status { return }
            status = .terminal
            let body = receiveCompletion
            releaseClosures()
            body(completion)
        }

        public func cancel() {
            guard case .subscribed(let subscription) = status else { return }
            status = .terminal
            releaseClosures()
            subscription.cancel()
        }

        private func releaseClosures() {
            receiveValue = { _ in }
            receiveCompletion = { _ in }
        }

        /// The type's name (docs/spec/Combine/Sink.md, "`Subscribers.Sink` text and mirror").
        public var description: String {
            "Sink"
        }

        public var customMirror: Mirror {
            Mirror(self, children: [:])
        }

        public var playgroundDescription: Any {
            description
        }
    }
}

extension Publisher {
    /// Attaches a sink made of the two closures and returns its cancellable.
    public func sink(receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void, receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        let sink = Subscribers.Sink<Output, Failure>(receiveCompletion: receiveCompletion, receiveValue: receiveValue)
        subscribe(sink)
        return AnyCancellable(sink)
    }
}

extension Publisher where Failure == Never {
    /// Attaches a sink made of the value closure to a publisher that cannot fail.
    public func sink(receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        sink(receiveCompletion: { _ in }, receiveValue: receiveValue)
    }
}
