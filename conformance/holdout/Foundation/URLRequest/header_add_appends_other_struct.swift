// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_appends_other_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.addValue("x", forHTTPHeaderField: "X-Z")
    q.addValue("y", forHTTPHeaderField: "x-z")
    r.record("value", q.value(forHTTPHeaderField: "X-Z"))
}
