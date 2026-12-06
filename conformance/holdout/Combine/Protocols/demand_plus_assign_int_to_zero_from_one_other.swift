// SPDX-License-Identifier: Apache-2.0
// Ended the process: demand_plus_assign_int_below_zero_other (a variable holding max(2), += -5) ended the oracle host's process in every run and was removed; this probe stops one step short of it, with the operand that leaves exactly zero.
// The public set observes the same behavior with other inputs in demand_plus_assign_int_to_zero_from_one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_to_zero_from_one_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Int = -2
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
