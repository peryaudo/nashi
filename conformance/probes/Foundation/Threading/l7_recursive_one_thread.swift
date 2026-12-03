// SPDX-License-Identifier: Apache-2.0
// L7: an NSRecursiveLock taken twice with lock() by one thread is taken again by try() and by
// lock(before: Date.distantPast) on that thread.
import Foundation
import ProbeKit

func probe_Foundation_Threading_l7_recursive_one_thread(_ r: Recorder) {
    let lock = NSRecursiveLock()
    lock.lock()
    lock.lock()
    let tried = lock.try()
    let past = lock.lock(before: Date.distantPast)
    if past { lock.unlock() }
    if tried { lock.unlock() }
    lock.unlock()
    lock.unlock()
    r.record("try_while_held", tried)
    r.record("before_past_while_held", past)
}
