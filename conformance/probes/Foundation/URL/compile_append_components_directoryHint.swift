// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_append_components_directoryHint(_ r: Recorder) {
    let reference: (inout URL, Substring, Substring, URL.DirectoryHint) -> Void = { $0.append(components: $1, $2, directoryHint: $3) }
    _ = reference
    r.record("compiled", true)
}
