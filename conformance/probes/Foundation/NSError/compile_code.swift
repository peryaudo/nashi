// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_code(_ r: Recorder) {
    let path: KeyPath<NSError, Int> = \NSError.code
    _ = path
    r.record("compiled", true)
}
