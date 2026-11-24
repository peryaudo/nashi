// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appending_components_directoryHint(_ r: Recorder) {
    let reference: (URL, String, String, URL.DirectoryHint) -> URL = { $0.appending(components: $1, $2, directoryHint: $3) }
    _ = reference
    r.record("compiled", true)
}
