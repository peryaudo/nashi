// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appending_path_directoryHint(_ r: Recorder) {
    let reference: (URL) -> (String, URL.DirectoryHint) -> URL = URL.appending(path:directoryHint:)
    _ = reference
    r.record("compiled", true)
}
