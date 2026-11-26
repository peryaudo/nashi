// SPDX-License-Identifier: Apache-2.0
// Equal demands built in different ways hash alike.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_hash_equal_values(_ r: Recorder) {
    var sum: Subscribers.Demand = .max(2)
    sum += 3
    let direct: Subscribers.Demand = .max(5)
    r.record("equal", sum == direct)
    r.record("sameHash", sum.hashValue == direct.hashValue)
    r.record("noneAndZeroSameHash", Subscribers.Demand.none.hashValue == Subscribers.Demand.max(0).hashValue)
}
