// SPDX-License-Identifier: Apache-2.0

/// The namespace of the subscription helpers.
public enum Subscriptions {
    public static var empty: any Subscription {
        EmptySubscription()
    }
}

/// A subscription that ignores requests and cancellation; every value shares one identifier.
private struct EmptySubscription: Subscription, CustomStringConvertible {
    private static let identifierRawValue = CombineIdentifier.nextRawValue()

    var combineIdentifier: CombineIdentifier { CombineIdentifier(rawValue: EmptySubscription.identifierRawValue) }

    func request(_ demand: Subscribers.Demand) {}

    func cancel() {}

    var description: String {
        "Empty"
    }
}
