// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_ns_copy_of_mut_keeps_headers(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    m.setValue("a", forHTTPHeaderField: "X-A")
    let c = m.copy() as! NSURLRequest
    r.record("value", c.value(forHTTPHeaderField: "x-a"))
    r.record("fields", c.allHTTPHeaderFields)
}
