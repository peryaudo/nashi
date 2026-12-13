// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_type_NSMutableURLRequest(_ r: Recorder) {
    let t: NSMutableURLRequest.Type = NSMutableURLRequest.self
    _ = t
    let s: NSURLRequest.Type = NSMutableURLRequest.self
    _ = s
    r.record("compiled", true)
}
