// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_fileURLWithPath(_ r: Recorder) {
    let reference: (String) -> URL = URL.init(fileURLWithPath:)
    _ = reference
    r.record("compiled", true)
}
