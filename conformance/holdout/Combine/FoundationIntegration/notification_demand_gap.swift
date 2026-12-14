// SPDX-License-Identifier: Apache-2.0
// Spec memo N4.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_demand_gap(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("event")
    final class Down<Input>: Subscriber {
        typealias Failure = Never
        var values: [Input] = []
        var subscription: (any Subscription)?

        func receive(subscription: any Subscription) {
            self.subscription = subscription
            subscription.request(.max(2))
        }

        func receive(_ input: Input) -> Subscribers.Demand {
            values.append(input)
            return .none
        }

        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let down = Down<Notification>()
    center.publisher(for: name).subscribe(down)
    defer { down.subscription?.cancel() }
    func post(_ id: Int) {
        center.post(name: name, object: nil, userInfo: ["id": id])
    }
    post(5)
    post(6)
    post(7)
    post(8)
    down.subscription?.request(.max(1))
    post(9)
    r.record("received", down.values.map { $0.userInfo?["id"] as? Int ?? -1 })
}
