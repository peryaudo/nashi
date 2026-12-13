// SPDX-License-Identifier: Apache-2.0
// C1: init(rawValue:) of a known and an unknown string.
import Foundation
import ProbeKit

func probe_Foundation_KVC_c1_operator_init(_ r: Recorder) {
    let sum = NSKeyValueOperator.sumKeyValueOperator
    r.record("round_trip", NSKeyValueOperator(rawValue: sum.rawValue) == sum)
    r.record("unknown_raw", NSKeyValueOperator(rawValue: "nonsense").rawValue)
    r.record("distinct", NSKeyValueOperator.sumKeyValueOperator != NSKeyValueOperator.countKeyValueOperator)
}
