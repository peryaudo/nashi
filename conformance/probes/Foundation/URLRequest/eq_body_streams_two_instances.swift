// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_body_streams_two_instances(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    a.httpBodyStream = InputStream(data: Data([1]))
    b.httpBodyStream = InputStream(data: Data([1]))
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
}
