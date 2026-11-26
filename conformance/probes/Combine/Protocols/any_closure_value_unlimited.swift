// SPDX-License-Identifier: Apache-2.0
// The value closure of a type-erased subscriber gets the value, and its demand is returned.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_value_unlimited(_ r: Recorder) {
    var values: [Int] = []
    let subscriber = AnySubscriber<Int, Never>(receiveValue: { value in
        values.append(value)
        return .unlimited
    })
    let demand = subscriber.receive(0)
    r.record("values", values)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
}
