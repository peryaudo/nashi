// SPDX-License-Identifier: Apache-2.0
// G1 with other inputs: for each class of the area, the second instance of a pair is == to itself
// and not to the first, and its hashValue read twice is equal.
import Foundation
import ProbeKit

func probe_Foundation_Threading_g1_equality_identity_other(_ r: Recorder) {
    func check<T: NSObject>(_ a: T, _ b: T) -> [Bool] {
        [b == b, b == a, b.hashValue == b.hashValue]
    }
    let lock1 = NSLock(), lock2 = NSLock()
    let rec1 = NSRecursiveLock(), rec2 = NSRecursiveLock()
    let cond1 = NSCondition(), cond2 = NSCondition()
    let thread1 = Thread { }, thread2 = Thread { }
    let op1 = Operation(), op2 = Operation()
    let block1 = BlockOperation { }, block2 = BlockOperation { }
    let queue1 = OperationQueue(), queue2 = OperationQueue()
    r.record("NSLock", check(lock1, lock2))
    r.record("NSRecursiveLock", check(rec1, rec2))
    r.record("NSCondition", check(cond1, cond2))
    r.record("Thread", check(thread1, thread2))
    r.record("Operation", check(op1, op2))
    r.record("BlockOperation", check(block1, block2))
    r.record("OperationQueue", check(queue1, queue2))
}
