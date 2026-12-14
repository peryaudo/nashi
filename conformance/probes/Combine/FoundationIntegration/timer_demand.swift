// SPDX-License-Identifier: Apache-2.0
// Spec memo T7.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_demand(_ r: Recorder) {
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
    let down = Down<Date>()
    let publisher = Timer.publish(every: 0.05, on: .main, in: .default)
    publisher.subscribe(down)
    let connection = publisher.connect()
    ProbeRunLoop.run(for: 0.4)
    r.record("initial demand", down.values.count)
    let requestTime = Date()
    down.subscription?.request(.max(1))
    _ = ProbeRunLoop.run(until: { down.values.count > 2 }, timeout: 0.2)
    r.record("extra value", down.values.count)
    r.record("extra value newer than request", down.values.dropFirst(2).first.map { $0 >= requestTime })
    connection.cancel()
    down.subscription?.cancel()
}
