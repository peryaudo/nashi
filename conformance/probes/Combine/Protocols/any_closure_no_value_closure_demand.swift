// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the demand a type-erased subscriber without a value closure returns.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_no_value_closure_demand(_ r: Recorder) {
    let subscriber = AnySubscriber<Int, Never>()
    let demand = subscriber.receive(1)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
}
