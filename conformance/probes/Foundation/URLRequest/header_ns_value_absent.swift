// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_ns_value_absent(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSURLRequest(url: u)
    r.record("value", q.value(forHTTPHeaderField: "X-A"))
}
