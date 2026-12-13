// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_conditional_cast(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n: Any = NSURLRequest(url: u)
    r.record("as_struct", (n as? URLRequest) != nil)
    let m: Any = NSMutableURLRequest(url: u)
    r.record("mut_as_struct", (m as? URLRequest) != nil)
    let s: Any = URLRequest(url: u)
    r.record("struct_as_ns", (s as? NSURLRequest) != nil)
}
