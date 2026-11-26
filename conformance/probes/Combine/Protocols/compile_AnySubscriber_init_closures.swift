// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(receiveSubscription:receiveValue:receiveCompletion:) takes three optional closures, each with a default.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_AnySubscriber_init_closures(_ r: Recorder) {
    let make: (((any Subscription) -> Void)?, ((Int) -> Subscribers.Demand)?, ((Subscribers.Completion<Never>) -> Void)?) -> AnySubscriber<Int, Never>
        = AnySubscriber<Int, Never>.init(receiveSubscription:receiveValue:receiveCompletion:)
    let withDefaults: () -> AnySubscriber<Int, Never> = { AnySubscriber<Int, Never>() }
    let valueOnly: () -> AnySubscriber<Int, Never> = { AnySubscriber<Int, Never>(receiveValue: nil) }
    _ = (make, withDefaults, valueOnly)
    r.record("compiles", true)
}
