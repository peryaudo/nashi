// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSRecursiveLock_name_other(_ r: Recorder) {
    let lock = NSRecursiveLock()
    lock.name = "probe.Threading.compile_NSRecursiveLock_name_other"
    let name: String? = lock.name
    _ = name
    r.record("compiled", true)
}
