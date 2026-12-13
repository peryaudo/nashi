// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_body_streams_same_instance(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    let s = InputStream(data: Data([1]))
    a.httpBodyStream = s
    b.httpBodyStream = s
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
}
