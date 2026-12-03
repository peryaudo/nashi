// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSRecursiveLock_lock_before(_ r: Recorder) {
    let f: (NSRecursiveLock) -> (Date) -> Bool = NSRecursiveLock.lock(before:)
    _ = f
    r.record("compiled", true)
}
