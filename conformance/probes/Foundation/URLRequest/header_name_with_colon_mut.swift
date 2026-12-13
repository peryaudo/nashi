// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_name_with_colon_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("v", forHTTPHeaderField: "X:A")
    r.record("value", q.value(forHTTPHeaderField: "X:A"))
    r.record("fields", q.allHTTPHeaderFields)
}
