// SPDX-License-Identifier: Apache-2.0
// The unlimited demand equals itself and no finite demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_unlimited_equals_itself(_ r: Recorder) {
    let unlimited = Subscribers.Demand.unlimited
    r.record("equalsUnlimited", unlimited == Subscribers.Demand.unlimited)
    r.record("equalsNone", unlimited == Subscribers.Demand.none)
    r.record("equalsLargeFinite", unlimited == Subscribers.Demand.max(1_000_000))
}
