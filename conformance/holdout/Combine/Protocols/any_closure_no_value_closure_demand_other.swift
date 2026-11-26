// SPDX-License-Identifier: Apache-2.0
// The demand a type-erased subscriber without a value closure returns.
// The public set observes the same behavior with other inputs in any_closure_no_value_closure_demand_with_others.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_no_value_closure_demand_other(_ r: Recorder) {
    var completions = 0
    let subscriber = AnySubscriber<String, Never>(receiveSubscription: { _ in }, receiveCompletion: { _ in completions += 1 })
    _ = subscriber.receive("first")
    let demand = subscriber.receive("second")
    r.record("completions", completions)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
}
