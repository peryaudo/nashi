// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appendPathComponent_isDirectory(_ r: Recorder) {
    let reference: (inout URL, String, Bool) -> Void = { $0.appendPathComponent($1, isDirectory: $2) }
    _ = reference
    r.record("compiled", true)
}
