// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_ReferenceType(_ r: Recorder) {
    let t: URLRequest.ReferenceType.Type = NSURLRequest.self
    _ = t
    r.record("compiled", true)
}
