// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_fileURLWithPath_isDirectory(_ r: Recorder) {
    let reference: (String, Bool) -> URL = URL.init(fileURLWithPath:isDirectory:)
    _ = reference
    r.record("compiled", true)
}
