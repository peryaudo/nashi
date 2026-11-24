// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_type_DirectoryHint(_ r: Recorder) {
    let reference: URL.DirectoryHint.Type = URL.DirectoryHint.self
    _ = reference
    r.record("compiled", true)
}
