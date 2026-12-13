// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_setValue(_ r: Recorder) {
    let f: (inout URLRequest, String?, String) -> Void = { $0.setValue($1, forHTTPHeaderField: $2) }
    _ = f
    r.record("compiled", true)
}
