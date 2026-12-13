// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_replaces_other_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("one", forHTTPHeaderField: "X-Q")
    q.setValue("two", forHTTPHeaderField: "x-q")
    r.record("value", q.value(forHTTPHeaderField: "X-Q"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
