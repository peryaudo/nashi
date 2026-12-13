// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_allHTTPHeaderFields(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, [String : String]?> = \NSMutableURLRequest.allHTTPHeaderFields
    _ = k
    r.record("compiled", true)
}
