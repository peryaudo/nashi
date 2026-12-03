// SPDX-License-Identifier: Apache-2.0
// K1: the lock classes, Operation, BlockOperation and OperationQueue are made with the initializer
// without arguments that no page of theirs lists.
import Foundation
import ProbeKit

func probe_Foundation_Threading_k1_init_inherited(_ r: Recorder) {
    let lock = NSLock()
    let recursive = NSRecursiveLock()
    let condition = NSCondition()
    let operation = Operation()
    let blockOperation = BlockOperation()
    let queue = OperationQueue()
    let objects: [NSObject] = [lock, recursive, condition, operation, blockOperation, queue]
    r.record("made", objects.count)
}
