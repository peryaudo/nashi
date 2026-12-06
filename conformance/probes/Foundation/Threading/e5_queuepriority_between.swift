// SPDX-License-Identifier: Apache-2.0
// E5: queuePriority of a new Operation() set to Operation.QueuePriority(rawValue:) of values
// between and beyond the cases: the rawValue read back for each (nil where init gives nil).
import Foundation
import ProbeKit

func probe_Foundation_Threading_e5_queuepriority_between(_ r: Recorder) {
    let values = [1, 3, 5, 7, -1, -3, -5, 1000, -1000]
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
