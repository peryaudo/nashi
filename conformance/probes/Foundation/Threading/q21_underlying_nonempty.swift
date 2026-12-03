// SPDX-License-Identifier: Apache-2.0
// Q21: underlyingQueue set while the queue holds an operation (may end the process):
// operationCount is recorded first.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q21_underlying_nonempty(_ r: Recorder) {
    let queue = OperationQueue()
    queue.isSuspended = true
    queue.addOperation { }
    r.record("operationCount", queue.operationCount)
    let dispatch = DispatchQueue(label: "probe.Threading.q21_underlying_nonempty")
    queue.underlyingQueue = dispatch
    r.record("read_back_same", queue.underlyingQueue === dispatch)
    queue.cancelAllOperations()
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
}
