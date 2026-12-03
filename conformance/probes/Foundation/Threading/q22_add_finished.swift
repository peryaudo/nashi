// SPDX-License-Identifier: Apache-2.0
// Q22: addOperation(_:) of an operation that has finished (may end the process).
import Foundation
import ProbeKit

func probe_Foundation_Threading_q22_add_finished(_ r: Recorder) {
    let queue = OperationQueue()
    let op = BlockOperation { }
    op.start()
    r.record("finished", op.isFinished)
    queue.addOperation(op)
    r.record("operationCount", queue.operationCount)
    queue.waitUntilAllOperationsAreFinished()
}
