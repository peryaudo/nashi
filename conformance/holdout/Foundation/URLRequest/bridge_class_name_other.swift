// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_class_name_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = URLRequest(url: u)
    let n = q as NSURLRequest
    r.record("is_ns", n is NSURLRequest)
    r.record("immutable_class_name_has_mutable", NSStringFromClass(type(of: n)).contains("Mutable"))
}
