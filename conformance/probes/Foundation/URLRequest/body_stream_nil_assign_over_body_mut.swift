// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_nil_assign_over_body_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.httpBody = Data([4, 5])
    q.httpBodyStream = nil
    r.record("hasStream", q.httpBodyStream != nil)
    r.record("body", q.httpBody.map { [UInt8]($0) })
}
