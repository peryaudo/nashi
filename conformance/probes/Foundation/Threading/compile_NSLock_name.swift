// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLock_name(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSLock, String?> = \NSLock.name
    _ = path
    r.record("compiled", true)
}
