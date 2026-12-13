// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_nil_assign_over_stream_other_mut(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = NSMutableURLRequest(url: u)
    q.httpMethod = "POST"
    q.httpBodyStream = InputStream(data: Data("zz".utf8))
    q.httpBody = nil
    r.record("hasStream", q.httpBodyStream != nil)
    r.record("body", q.httpBody.map { [UInt8]($0) })
}
