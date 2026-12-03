// SPDX-License-Identifier: Apache-2.0
// Q22: addOperation(_:) of an operation that is already in another, suspended, queue (may end the
// process).
import Foundation
import ProbeKit

func probe_Foundation_Threading_q22_add_in_other_queue(_ r: Recorder) {
    let first = OperationQueue()
    first.isSuspended = true
    let second = OperationQueue()
    let op = BlockOperation { }
    first.addOperation(op)
    r.record("state_executing_finished", [op.isExecuting, op.isFinished])
    second.addOperation(op)
    r.record("operationCount", [first.operationCount, second.operationCount])
    first.cancelAllOperations()
    first.isSuspended = false
    first.waitUntilAllOperationsAreFinished()
    second.waitUntilAllOperationsAreFinished()
}
