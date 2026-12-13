// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_copy_mut_independent(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    let c = m.copy() as! NSMutableURLRequest
    m.httpMethod = "POST"
    r.record("original", m.httpMethod)
    r.record("copy", c.httpMethod)
}
