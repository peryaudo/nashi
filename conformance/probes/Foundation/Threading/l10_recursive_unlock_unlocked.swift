// SPDX-License-Identifier: Apache-2.0
// L10: unlock() of a NSRecursiveLock that is not locked (may end the process). The lock is shown
// free first; if the process goes on, try() shows whether the lock is still usable.
import Foundation
import ProbeKit

func probe_Foundation_Threading_l10_recursive_unlock_unlocked(_ r: Recorder) {
    let lock = NSRecursiveLock()
    let free = lock.try()
    if free { lock.unlock() }
    r.record("free_before", free)
    lock.unlock()
    let after = lock.try()
    if after { lock.unlock() }
    r.record("try_after_extra_unlock", after)
}
