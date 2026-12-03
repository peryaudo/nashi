// SPDX-License-Identifier: Apache-2.0
// K2: try() of NSLock and NSRecursiveLock called with the keyword written bare after the dot.
import Foundation
import ProbeKit

func probe_Foundation_Threading_k2_try_bare(_ r: Recorder) {
    let lock = NSLock()
    let taken = lock.try()
    if taken { lock.unlock() }
    let recursive = NSRecursiveLock()
    let takenRecursive = recursive.try()
    if takenRecursive { recursive.unlock() }
    r.record("taken", [taken, takenRecursive])
}
