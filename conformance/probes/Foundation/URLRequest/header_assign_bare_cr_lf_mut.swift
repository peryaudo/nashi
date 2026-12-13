// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_bare_cr_lf_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = ["X-CR": "e\rf", "X-LF": "g\nh", "X-OK": "ok"]
    r.record("cr", q.value(forHTTPHeaderField: "X-CR"))
    r.record("lf", q.value(forHTTPHeaderField: "X-LF"))
    r.record("ok", q.value(forHTTPHeaderField: "X-OK"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
