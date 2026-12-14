// SPDX-License-Identifier: Apache-2.0
// Spec memo K6.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedDroppedChanges: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_dropped_changes(_ r: Recorder) {
    final class Down<Input>: Subscriber {
        typealias Failure = Never
        var values: [Input] = []
        var subscription: (any Subscription)?

        func receive(subscription: any Subscription) {
            self.subscription = subscription
            subscription.request(.max(1))
        }

        func receive(_ input: Input) -> Subscribers.Demand {
            values.append(input)
            return .none
        }

        func receive(completion: Subscribers.Completion<Never>) {}
    }

    let subject = ObservedDroppedChanges()
    let down = Down<Int>()
    subject.publisher(for: \.value, options: []).subscribe(down)
    defer { down.subscription?.cancel() }

    for value in [1, 2, 3] { subject.value = value }
    down.subscription?.request(.max(1))
    subject.value = 4
    r.record("values", down.values)
}
