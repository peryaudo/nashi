// SPDX-License-Identifier: Apache-2.0
// E5: queuePriority of a new Operation() set to Operation.QueuePriority(rawValue:) of values
// between and beyond the cases: the rawValue read back for each (nil where init gives nil).
import Foundation
import ProbeKit

func probe_Foundation_Threading_e5_queuepriority_between_other(_ r: Recorder) {
    let values = [2, 6, -2, -6, 100, -100]
    r.record("inputs", values)
    var readRaw: [Int?] = []
    for value in values {
        let operation = Operation()
        if let priority = Operation.QueuePriority(rawValue: value) {
            operation.queuePriority = priority
            readRaw.append(operation.queuePriority.rawValue)
        } else {
            readRaw.append(nil)
        }
    }
    r.record("read_back_raw", readRaw)
}
