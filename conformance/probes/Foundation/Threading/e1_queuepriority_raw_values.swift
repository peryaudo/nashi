// SPDX-License-Identifier: Apache-2.0
// E1: rawValue of each case of Operation.QueuePriority.
import Foundation
import ProbeKit

func probe_Foundation_Threading_e1_queuepriority_raw_values(_ r: Recorder) {
    r.record("veryLow", Operation.QueuePriority.veryLow.rawValue)
    r.record("low", Operation.QueuePriority.low.rawValue)
    r.record("normal", Operation.QueuePriority.normal.rawValue)
    r.record("high", Operation.QueuePriority.high.rawValue)
    r.record("veryHigh", Operation.QueuePriority.veryHigh.rawValue)
}
