// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_single_then_read_case_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.allHTTPHeaderFields = ["Abc": "1"]
    r.record("upper", q.value(forHTTPHeaderField: "ABC"))
    r.record("keys", (q.allHTTPHeaderFields ?? [:]).keys.sorted())
}
