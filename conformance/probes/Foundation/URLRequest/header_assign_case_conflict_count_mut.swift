// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_case_conflict_count_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = ["X-A": "1", "x-a": "2"]
    let f = q.allHTTPHeaderFields ?? [:]
    r.record("count", f.count)
    r.record("lowercasedKeys", f.keys.map { $0.lowercased() }.sorted())
    r.record("valueIsOneOfInputs", f.values.allSatisfy { $0 == "1" || $0 == "2" })
}
