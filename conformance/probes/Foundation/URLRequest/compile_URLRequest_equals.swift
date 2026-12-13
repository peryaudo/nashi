// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_equals(_ r: Recorder) {
    let f: (URLRequest, URLRequest) -> Bool = { $0 == $1 }
    _ = f
    r.record("compiled", true)
}
