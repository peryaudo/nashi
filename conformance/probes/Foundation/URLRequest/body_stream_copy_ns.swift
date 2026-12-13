// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_copy_ns(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    m.httpBodyStream = InputStream(data: Data([4]))
    let c = m.copy() as! NSURLRequest
    r.record("copyHasStream", c.httpBodyStream != nil)
    r.record("copyBody", c.httpBody.map { [UInt8]($0) })
    let s = m as URLRequest
    r.record("bridgedHasStream", s.httpBodyStream != nil)
}
