// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSRecursiveLock_try(_ r: Recorder) {
    let f: (NSRecursiveLock) -> () -> Bool = NSRecursiveLock.`try`
    _ = f
    r.record("compiled", true)
}
