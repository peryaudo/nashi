// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_struct_to_ns_class(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u)
    let n = q as NSURLRequest
    r.record("is_mutable", n is NSMutableURLRequest)
    r.record("class", NSStringFromClass(type(of: n)))
}
