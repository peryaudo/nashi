// SPDX-License-Identifier: Apache-2.0
// Q22: an operation finished by hand, one step short of addOperation(_:) with it, which ends
// the process (memo, "Ended the process"): its state and the queue's operationCount.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q22_add_finished(_ r: Recorder) {
    let queue = OperationQueue()
    let op = BlockOperation { }
    op.start()
    r.record("finished", op.isFinished)
    r.record("operationCount", queue.operationCount)
}
