// SPDX-License-Identifier: Apache-2.0

/// A publisher that outside callers feed with values, completions, and subscriptions.
public protocol Subject<Output, Failure>: AnyObject, Publisher {
    func send(_ value: Output)

    func send(completion: Subscribers.Completion<Failure>)

    func send(subscription: any Subscription)
}

extension Subject where Output == Void {
    /// Sends the one value a subject of `Void` has.
    public func send() {
        send(())
    }
}

extension Publisher {
    /// Attaches a subject to the publisher and returns the cancellable of that attachment.
    public func subscribe<S>(_ subject: S) -> AnyCancellable where S: Subject, Failure == S.Failure, Output == S.Output {
        let subscriber = SubjectSubscriber(subject)
        subscribe(subscriber)
        return AnyCancellable(subscriber)
    }
}

extension AnySubscriber {
    /// Erases a subject to a subscriber of its output.
    public init<S>(_ s: S) where S: Subject, Input == S.Output, Failure == S.Failure {
        self.init(SubjectSubscriber(s))
    }
}

/// The subscriber that feeds a subject. It holds the subject weakly, hands the subject itself as
/// the subscription so that the subject's requests and cancel reach the upstream, takes only the
/// first subscription, and forwards nothing before it or after a completion or a cancel.
final class SubjectSubscriber<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subject {
    private weak var downstreamSubject: Downstream?
    private var status = SubscriptionStatus.awaitingSubscription

    init(_ subject: Downstream) {
        downstreamSubject = subject
    }

    func receive(subscription: any Subscription) {
        guard case .awaitingSubscription = status, let subject = downstreamSubject else {
            subscription.cancel()
            return
        }
        status = .subscribed(subscription)
        subject.send(subscription: self)
    }

    func receive(_ input: Downstream.Output) -> Subscribers.Demand {
        guard case .subscribed = status else { return .none }
        downstreamSubject?.send(input)
        return .none
    }

    func receive(completion: Subscribers.Completion<Downstream.Failure>) {
        guard case .subscribed = status else { return }
        status = .terminal
        downstreamSubject?.send(completion: completion)
    }

    func request(_ demand: Subscribers.Demand) {
        guard case .subscribed(let upstream) = status else { return }
        upstream.request(demand)
    }

    func cancel() {
        let previous = status
        status = .terminal
        if case .subscribed(let upstream) = previous {
            upstream.cancel()
        }
    }

    var description: String {
        "Subject"
    }

    var customMirror: Mirror {
        var upstreamSubscription: (any Subscription)?
        if case .subscribed(let upstream) = status {
            upstreamSubscription = upstream
        }
        return Mirror(self, children: [
            ("downstreamSubject", downstreamSubject as Any),
            ("upstreamSubscription", upstreamSubscription as Any),
            ("subject", downstreamSubject as Any),
        ])
    }

    var playgroundDescription: Any {
        description
    }
}

/// The subscription a subject gives one subscriber, seen from the subject.
protocol SubjectConduit<Output, Failure>: AnyObject {
    associatedtype Output
    associatedtype Failure: Error

    func offer(_ value: Output)

    func finish(_ completion: Subscribers.Completion<Failure>)
}
