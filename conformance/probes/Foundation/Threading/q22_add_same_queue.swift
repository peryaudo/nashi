// SPDX-License-Identifier: Apache-2.0
// Q22: addOperation(_:) of an operation that is already in the same suspended queue (may end the
// process).
import Foundation
import ProbeKit

func probe_Foundation_Threading_q22_add_same_queue(_ r: Recorder) {
    let queue = OperationQueue()
    queue.isSuspended = true
    let op = BlockOperation { }
    queue.addOperation(op)
    r.record("operationCount_before", queue.operationCount)
    queue.addOperation(op)
    r.record("operationCount_after", queue.operationCount)
    queue.cancelAllOperations()
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
}
