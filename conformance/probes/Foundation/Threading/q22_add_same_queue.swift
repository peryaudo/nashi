// SPDX-License-Identifier: Apache-2.0
// Q22: an operation in a suspended queue, one step short of addOperation(_:) of it to the same
// queue again, which ends the process (memo, "Ended the process"): its state and the
// queue's operationCount.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q22_add_same_queue(_ r: Recorder) {
    let queue = OperationQueue()
    queue.isSuspended = true
    let op = BlockOperation { }
    queue.addOperation(op)
    r.record("state_executing_finished", [op.isExecuting, op.isFinished])
    r.record("operationCount_before", queue.operationCount)
    queue.cancelAllOperations()
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
}
