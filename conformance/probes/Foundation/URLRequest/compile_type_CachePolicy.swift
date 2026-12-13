// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_type_CachePolicy(_ r: Recorder) {
    let t: NSURLRequest.CachePolicy.Type = NSURLRequest.CachePolicy.self
    _ = t
    r.record("compiled", true)
}
