// SPDX-License-Identifier: Apache-2.0
// L2 with other inputs: try() of a free NSLock is true; twice more on the same thread while held
// it is false; after unlock() it is true again.
import Foundation
import ProbeKit

func probe_Foundation_Threading_l2_try_free_held_other(_ r: Recorder) {
    let lock = NSLock()
    let first = lock.try()
    let second = lock.try()
    let third = lock.try()
    if first { lock.unlock() }
    let fourth = lock.try()
    if fourth { lock.unlock() }
    r.record("results", [first, second, third, fourth])
}
