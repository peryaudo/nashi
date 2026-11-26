// SPDX-License-Identifier: Apache-2.0

/// A subscriber that hides the type of the subscriber it wraps, or runs closures.
@frozen public struct AnySubscriber<Input, Failure>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible where Failure: Error {
    private let identifier: CombineIdentifier
    private let receiveSubscriptionBody: (any Subscription) -> Void
    private let receiveValueBody: (Input) -> Subscribers.Demand
    private let receiveCompletionBody: (Subscribers.Completion<Failure>) -> Void
    private let descriptionBody: () -> String
    private let mirrorBody: () -> Mirror
    private let playgroundDescriptionBody: () -> Any

    public init<S>(_ s: S) where Input == S.Input, Failure == S.Failure, S: Subscriber {
        if let erased = s as? AnySubscriber<Input, Failure> {
            self = erased
            return
        }
        identifier = s.combineIdentifier
        receiveSubscriptionBody = { s.receive(subscription: $0) }
        receiveValueBody = { s.receive($0) }
        receiveCompletionBody = { s.receive(completion: $0) }
        let describe = { (s as? any CustomStringConvertible)?.description ?? String(describing: S.self) }
        descriptionBody = describe
        mirrorBody = { (s as? any CustomReflectable)?.customMirror ?? Mirror(s, children: [:]) }
        playgroundDescriptionBody = { (s as? any CustomPlaygroundDisplayConvertible)?.playgroundDescription ?? describe() }
    }

    public init(
        receiveSubscription: ((any Subscription) -> Void)? = nil,
        receiveValue: ((Input) -> Subscribers.Demand)? = nil,
        receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)? = nil
    ) {
        let text = "Anonymous AnySubscriber"
        identifier = CombineIdentifier()
        receiveSubscriptionBody = receiveSubscription ?? { _ in }
        receiveValueBody = receiveValue ?? { _ in .none }
        receiveCompletionBody = receiveCompletion ?? { _ in }
        descriptionBody = { text }
        mirrorBody = { Mirror(text, children: [:]) }
        playgroundDescriptionBody = { text }
    }

    public var combineIdentifier: CombineIdentifier {
        identifier
    }

    public func receive(subscription: any Subscription) {
        receiveSubscriptionBody(subscription)
    }

    public func receive(_ value: Input) -> Subscribers.Demand {
        receiveValueBody(value)
    }

    public func receive(completion: Subscribers.Completion<Failure>) {
        receiveCompletionBody(completion)
    }

    public var description: String {
        descriptionBody()
    }

    public var customMirror: Mirror {
        mirrorBody()
    }

    public var playgroundDescription: Any {
        playgroundDescriptionBody()
    }
}
