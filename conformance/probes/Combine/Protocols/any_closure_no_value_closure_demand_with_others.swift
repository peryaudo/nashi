// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the demand a type-erased subscriber that has a subscription and a
// completion closure but no value closure returns, and whether a value runs the completion closure.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_no_value_closure_demand_with_others(_ r: Recorder) {
    var completions = 0
    let subscriber = AnySubscriber<Int, Never>(receiveSubscription: { _ in }, receiveCompletion: { _ in completions += 1 })
    _ = subscriber.receive(4)
    _ = subscriber.receive(5)
    let demand = subscriber.receive(6)
    r.record("completions", completions)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
}
