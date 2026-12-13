// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_differs_only_httpBodyStream(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    b.httpBodyStream = InputStream(data: Data([1]))
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
}
