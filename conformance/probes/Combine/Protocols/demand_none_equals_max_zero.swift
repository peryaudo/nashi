// SPDX-License-Identifier: Apache-2.0
// The none demand equals max(0).
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_none_equals_max_zero(_ r: Recorder) {
    r.record("equal", Subscribers.Demand.none == Subscribers.Demand.max(0))
    r.record("equalsMaxOne", Subscribers.Demand.none == Subscribers.Demand.max(1))
}
