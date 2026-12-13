// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mutableCopy_independent(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    let c = n.mutableCopy() as! NSMutableURLRequest
    c.httpMethod = "POST"
    r.record("original", n.httpMethod)
    r.record("copy", c.httpMethod)
}
