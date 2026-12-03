// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLocking_unlock_other(_ r: Recorder) {
    func use<L: NSLocking>(_ lock: L) {
        lock.lock()
        lock.unlock()
    }
    let f: (NSRecursiveLock) -> Void = use
    _ = f
    r.record("compiled", true)
}
