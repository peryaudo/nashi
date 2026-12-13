// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_allHTTPHeaderFields(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, [String : String]?> = \URLRequest.allHTTPHeaderFields
    _ = k
    r.record("compiled", true)
}
