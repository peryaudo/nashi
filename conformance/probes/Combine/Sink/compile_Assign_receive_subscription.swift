// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(subscription:) takes a subscription.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_receive_subscription(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let subscription: (Assign) -> (any Subscription) -> Void = Assign.receive(subscription:)
    _ = subscription
    r.record("compiles", true)
}
