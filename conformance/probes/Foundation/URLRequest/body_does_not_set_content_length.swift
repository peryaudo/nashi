// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_does_not_set_content_length(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.httpBody = Data([1, 2, 3])
    r.record("fields_nil", q.allHTTPHeaderFields == nil)
    r.record("length_header", q.value(forHTTPHeaderField: "Content-Length"))
}
