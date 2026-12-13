// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_allHTTPHeaderFields(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, [String : String]?> = \NSURLRequest.allHTTPHeaderFields
    _ = k
    r.record("compiled", true)
}
