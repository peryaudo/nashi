// SPDX-License-Identifier: Apache-2.0
// E4: hash values of two different cases differ (userInteractive and background; veryLow and
// veryHigh) and of one case read twice are equal.
import Foundation
import ProbeKit

func probe_Foundation_Threading_e4_hashable(_ r: Recorder) {
    let a = QualityOfService.userInteractive, b = QualityOfService.background
    let c = Operation.QueuePriority.veryLow, d = Operation.QueuePriority.veryHigh
    r.record("qos_different_differ", a.hashValue != b.hashValue)
    r.record("qos_same_equal", a.hashValue == QualityOfService.userInteractive.hashValue)
    r.record("priority_different_differ", c.hashValue != d.hashValue)
    r.record("priority_same_equal", c.hashValue == Operation.QueuePriority.veryLow.hashValue)
}
