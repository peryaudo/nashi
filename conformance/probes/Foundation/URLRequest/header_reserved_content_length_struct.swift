// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_reserved_content_length_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.setValue("123", forHTTPHeaderField: "Content-Length")
    r.record("value", q.value(forHTTPHeaderField: "Content-Length"))
    r.record("fields", q.allHTTPHeaderFields)
}
