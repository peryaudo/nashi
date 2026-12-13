// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_identity_ns_copy(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let s = InputStream(data: Data([4]))
    let m = NSMutableURLRequest(url: u)
    m.httpBodyStream = s
    let c = m.copy() as! NSURLRequest
    let mc = m.mutableCopy() as! NSMutableURLRequest
    r.record("storedSame", m.httpBodyStream === s)
    r.record("copySame", c.httpBodyStream === s)
    r.record("mutableCopySame", mc.httpBodyStream === s)
}
