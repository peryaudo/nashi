// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_after_set_empty_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.setValue("", forHTTPHeaderField: "X-E")
    q.addValue("x", forHTTPHeaderField: "X-E")
    r.record("value", q.value(forHTTPHeaderField: "X-E"))
}
