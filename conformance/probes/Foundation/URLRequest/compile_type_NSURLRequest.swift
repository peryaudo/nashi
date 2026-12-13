// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_type_NSURLRequest(_ r: Recorder) {
    let t: NSURLRequest.Type = NSURLRequest.self
    _ = t
    r.record("compiled", true)
}
