// SPDX-License-Identifier: Apache-2.0
// E4: hash values of two different cases differ (utility and `default`; low and high) and of one
// case read twice are equal.
import Foundation
import ProbeKit

func probe_Foundation_Threading_e4_hashable_other(_ r: Recorder) {
    let a = QualityOfService.utility, b = QualityOfService.`default`
    let c = Operation.QueuePriority.low, d = Operation.QueuePriority.high
    r.record("qos_different_differ", a.hashValue != b.hashValue)
    r.record("qos_same_equal", a.hashValue == QualityOfService.utility.hashValue)
    r.record("priority_different_differ", c.hashValue != d.hashValue)
    r.record("priority_same_equal", c.hashValue == Operation.QueuePriority.low.hashValue)
}
