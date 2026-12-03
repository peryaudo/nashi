// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSRecursiveLock_try_other(_ r: Recorder) {
    let lock = NSRecursiveLock()
    let f: () -> Bool = lock.`try`
    _ = f
    r.record("compiled", true)
}
