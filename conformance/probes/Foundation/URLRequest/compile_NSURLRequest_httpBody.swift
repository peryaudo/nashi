// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_httpBody(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, Data?> = \NSURLRequest.httpBody
    _ = k
    r.record("compiled", true)
}
