// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_value_forHTTPHeaderField(_ r: Recorder) {
    let f: (NSURLRequest, String) -> String? = { $0.value(forHTTPHeaderField: $1) }
    _ = f
    r.record("compiled", true)
}
