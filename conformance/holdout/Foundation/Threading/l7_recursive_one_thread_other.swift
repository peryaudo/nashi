// SPDX-License-Identifier: Apache-2.0
// L7 with other inputs: an NSRecursiveLock taken once with try() by one thread is taken again by
// try() and by lock(before:) with a limit one second in the past on that thread.
import Foundation
import ProbeKit

func probe_Foundation_Threading_l7_recursive_one_thread_other(_ r: Recorder) {
    let lock = NSRecursiveLock()
    let first = lock.try()
    let tried = lock.try()
    let past = lock.lock(before: Date(timeIntervalSinceNow: -1))
    if past { lock.unlock() }
    if tried { lock.unlock() }
    if first { lock.unlock() }
    r.record("first_try", first)
    r.record("try_while_held", tried)
    r.record("before_past_while_held", past)
}
