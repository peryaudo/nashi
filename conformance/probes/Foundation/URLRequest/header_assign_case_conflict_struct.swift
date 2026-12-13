// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_case_conflict_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.allHTTPHeaderFields = ["X-A": "1", "x-a": "2"]
    r.record("count", q.allHTTPHeaderFields?.count)
    r.record("keys", (q.allHTTPHeaderFields ?? [:]).keys.sorted())
}
