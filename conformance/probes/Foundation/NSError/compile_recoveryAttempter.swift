// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_recoveryAttempter(_ r: Recorder) {
    let path: KeyPath<NSError, Any?> = \NSError.recoveryAttempter
    _ = path
    r.record("compiled", true)
}
