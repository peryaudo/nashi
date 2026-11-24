// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_append_component_directoryHint(_ r: Recorder) {
    let reference: (inout URL, String, URL.DirectoryHint) -> Void = { $0.append(component: $1, directoryHint: $2) }
    _ = reference
    r.record("compiled", true)
}
