// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLock_lock_before_other(_ r: Recorder) {
    let lock = NSLock()
    let f: (Date) -> Bool = lock.lock(before:)
    _ = f
    r.record("compiled", true)
}
