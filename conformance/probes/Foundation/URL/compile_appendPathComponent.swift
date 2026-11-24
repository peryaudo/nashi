// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appendPathComponent(_ r: Recorder) {
    let reference: (inout URL, String) -> Void = { $0.appendPathComponent($1) }
    _ = reference
    r.record("compiled", true)
}
