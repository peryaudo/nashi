// SPDX-License-Identifier: Apache-2.0
// Q14: waitUntilAllOperationsAreFinished() returns at once on an empty queue and on a suspended
// empty queue.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q14_wait_empty(_ r: Recorder) {
    let queue = OperationQueue()
    queue.waitUntilAllOperationsAreFinished()
    let first = true
    let suspended = OperationQueue()
    suspended.isSuspended = true
    suspended.waitUntilAllOperationsAreFinished()
    r.record("returned", [first, true])
}
