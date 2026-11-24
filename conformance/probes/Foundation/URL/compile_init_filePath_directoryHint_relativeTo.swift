// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_filePath_directoryHint_relativeTo(_ r: Recorder) {
    let reference: (String, URL.DirectoryHint, URL?) -> URL = URL.init(filePath:directoryHint:relativeTo:)
    _ = reference
    r.record("compiled", true)
}
