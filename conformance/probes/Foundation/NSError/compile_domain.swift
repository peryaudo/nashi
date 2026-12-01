// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_domain(_ r: Recorder) {
    let path: KeyPath<NSError, String> = \NSError.domain
    _ = path
    r.record("compiled", true)
}
