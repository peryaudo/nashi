// SPDX-License-Identifier: Apache-2.0
// Q22: an operation in a suspended queue, one step short of addOperation(_:) of it to a second
// queue, which ends the process (memo, "Ended the process"): its state and the operationCount
// of each queue.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q22_add_in_other_queue(_ r: Recorder) {
    let first = OperationQueue()
    first.isSuspended = true
    let second = OperationQueue()
    let op = BlockOperation { }
    first.addOperation(op)
    r.record("state_executing_finished", [op.isExecuting, op.isFinished])
    r.record("operationCount", [first.operationCount, second.operationCount])
    first.cancelAllOperations()
    first.isSuspended = false
    first.waitUntilAllOperationsAreFinished()
}
