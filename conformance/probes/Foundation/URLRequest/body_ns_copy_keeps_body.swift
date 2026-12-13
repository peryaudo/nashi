// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_ns_copy_keeps_body(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    m.httpBody = Data([9, 8])
    let c = m.copy() as! NSURLRequest
    r.record("body", c.httpBody.map { [UInt8]($0) })
}
