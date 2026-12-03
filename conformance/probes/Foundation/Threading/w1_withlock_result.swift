// SPDX-License-Identifier: Apache-2.0
// W1: withLock(_:) of an NSLock returns what the body returns; inside the body try() of the same
// lock is false; afterwards try() is true.
import Foundation
import ProbeKit

func probe_Foundation_Threading_w1_withlock_result(_ r: Recorder) {
    let lock = NSLock()
    var inside = true
    let result = lock.withLock { () -> Int in
        inside = lock.try()
        if inside { lock.unlock() }
        return 42
    }
    let after = lock.try()
    if after { lock.unlock() }
    r.record("result", result)
    r.record("try_inside", inside)
    r.record("try_after", after)
}
