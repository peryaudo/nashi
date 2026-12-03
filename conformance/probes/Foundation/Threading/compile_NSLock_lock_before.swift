// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLock_lock_before(_ r: Recorder) {
    let f: (NSLock) -> (Date) -> Bool = NSLock.lock(before:)
    _ = f
    r.record("compiled", true)
}
