// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_httpBody(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, Data?> = \URLRequest.httpBody
    _ = k
    r.record("compiled", true)
}
