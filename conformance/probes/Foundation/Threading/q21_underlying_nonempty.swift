// SPDX-License-Identifier: Apache-2.0
// Q21: underlyingQueue set while the queue holds an operation ends the process (memo, "Ended
// the process"); this probe takes the nearest other state: operationCount is recorded with the
// operation in the queue, the queue is drained, and underlyingQueue is set once it is empty.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q21_underlying_nonempty(_ r: Recorder) {
    let queue = OperationQueue()
    queue.isSuspended = true
    queue.addOperation { }
    r.record("operationCount", queue.operationCount)
    queue.cancelAllOperations()
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    r.record("operationCount_drained", queue.operationCount)
    let dispatch = DispatchQueue(label: "probe.Threading.q21_underlying_nonempty")
    queue.underlyingQueue = dispatch
    r.record("read_back_same", queue.underlyingQueue === dispatch)
}
