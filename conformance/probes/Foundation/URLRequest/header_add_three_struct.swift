// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_three_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.addValue("a", forHTTPHeaderField: "X-L")
    q.addValue("b", forHTTPHeaderField: "X-L")
    q.addValue("c", forHTTPHeaderField: "X-L")
    r.record("value", q.value(forHTTPHeaderField: "X-L"))
}
