// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_identity_bridge(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let s = InputStream(data: Data([4]))
    var q = URLRequest(url: u)
    q.httpBodyStream = s
    var changed = q
    changed.timeoutInterval = 5
    let n = q as NSURLRequest
    r.record("storedSame", q.httpBodyStream === s)
    r.record("changedCopySame", changed.httpBodyStream === s)
    r.record("bridgedSame", n.httpBodyStream === s)
    r.record("bridgedBackSame", (n as URLRequest).httpBodyStream === s)
}
