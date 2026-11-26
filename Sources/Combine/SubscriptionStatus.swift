// SPDX-License-Identifier: Apache-2.0

/// Where a subscriber stands with its upstream: waiting for a subscription, holding one, or done.
enum SubscriptionStatus {
    case awaitingSubscription
    case subscribed(any Subscription)
    case terminal
}
