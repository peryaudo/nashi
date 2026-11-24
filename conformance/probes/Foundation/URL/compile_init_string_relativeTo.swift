// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_string_relativeTo(_ r: Recorder) {
    let reference: (String, URL?) -> URL? = URL.init(string:relativeTo:)
    _ = reference
    r.record("compiled", true)
}
