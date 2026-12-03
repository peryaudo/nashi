// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSRecursiveLock_name(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSRecursiveLock, String?> = \NSRecursiveLock.name
    _ = path
    r.record("compiled", true)
}
