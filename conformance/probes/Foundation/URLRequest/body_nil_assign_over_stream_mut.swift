// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_nil_assign_over_stream_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.httpBodyStream = InputStream(data: Data([1, 2, 3]))
    q.httpBody = nil
    r.record("hasStream", q.httpBodyStream != nil)
    r.record("body", q.httpBody.map { [UInt8]($0) })
}
