// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_fileURLWithPath_isDirectory_relativeTo(_ r: Recorder) {
    let reference: (String, Bool, URL?) -> URL = URL.init(fileURLWithPath:isDirectory:relativeTo:)
    _ = reference
    r.record("compiled", true)
}
