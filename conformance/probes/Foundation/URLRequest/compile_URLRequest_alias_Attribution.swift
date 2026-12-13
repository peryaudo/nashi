// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_alias_Attribution(_ r: Recorder) {
    let t: URLRequest.Attribution.Type = NSURLRequest.Attribution.self
    _ = t
    r.record("compiled", true)
}
