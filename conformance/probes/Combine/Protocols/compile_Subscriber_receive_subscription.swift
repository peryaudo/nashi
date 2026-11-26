// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(subscription:) takes any Subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscriber_receive_subscription(_ r: Recorder) {
    func call<T: Subscriber>(_ subscriber: T, _ subscription: any Subscription) {
        let result: Void = subscriber.receive(subscription: subscription)
        _ = result
    }
    r.record("compiles", true)
}
