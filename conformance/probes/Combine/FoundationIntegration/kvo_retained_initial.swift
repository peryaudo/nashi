// SPDX-License-Identifier: Apache-2.0
// Spec memo K4.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedRetainedInitial: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_retained_initial(_ r: Recorder) {
    final class Down<Input>: Subscriber {
        typealias Failure = Never
        var values: [Input] = []
        var subscription: (any Subscription)?

        func receive(subscription: any Subscription) {
            self.subscription = subscription
        }

        func receive(_ input: Input) -> Subscribers.Demand {
            values.append(input)
            return .none
        }

        func receive(completion: Subscribers.Completion<Never>) {}
    }

    let subject = ObservedRetainedInitial()
    let down = Down<Int>()
    subject.publisher(for: \.value).subscribe(down)
    defer { down.subscription?.cancel() }

    subject.value = 5
    down.subscription?.request(.max(1))
    r.record("values", down.values)
}
