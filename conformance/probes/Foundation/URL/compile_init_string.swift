// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_string(_ r: Recorder) {
    let reference: (String) -> URL? = URL.init(string:)
    _ = reference
    r.record("compiled", true)
}
