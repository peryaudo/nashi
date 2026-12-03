// SPDX-License-Identifier: Apache-2.0
// L2: try() of a free NSLock is true; again on the same thread while held it is false and does not
// block; after unlock() it is true again.
import Foundation
import ProbeKit

func probe_Foundation_Threading_l2_try_free_held(_ r: Recorder) {
    let lock = NSLock()
    let first = lock.try()
    let second = lock.try()
    if first { lock.unlock() }
    let third = lock.try()
    if third { lock.unlock() }
    r.record("results", [first, second, third])
}
