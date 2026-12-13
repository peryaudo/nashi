// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_replaces_other_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.setValue("one", forHTTPHeaderField: "X-Q")
    q.setValue("two", forHTTPHeaderField: "x-q")
    r.record("value", q.value(forHTTPHeaderField: "X-Q"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
