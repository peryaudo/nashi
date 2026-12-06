// SPDX-License-Identifier: Apache-2.0
// E6: qualityOfService of a new Operation(), an unstarted Thread() and a new OperationQueue() set to
// QualityOfService(rawValue:) of values that are no case's: the rawValue each reads back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_e6_qos_noncase_other(_ r: Recorder) {
    let values = [40, 5]
    r.record("inputs", values)
    var operationRaw: [Int?] = []
    var threadRaw: [Int?] = []
    var queueRaw: [Int?] = []
    for value in values {
        guard let qos = QualityOfService(rawValue: value) else {
            operationRaw.append(nil)
            threadRaw.append(nil)
            queueRaw.append(nil)
            continue
        }
        let operation = Operation()
        operation.qualityOfService = qos
        operationRaw.append(operation.qualityOfService.rawValue)
        let thread = Thread()
        thread.qualityOfService = qos
        threadRaw.append(thread.qualityOfService.rawValue)
        let queue = OperationQueue()
        queue.qualityOfService = qos
        queueRaw.append(queue.qualityOfService.rawValue)
    }
    r.record("operation", operationRaw)
    r.record("thread", threadRaw)
    r.record("queue", queueRaw)
}
