// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_allHTTPHeaderFields_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    r.record("fields", q.allHTTPHeaderFields)
    r.record("is_nil", q.allHTTPHeaderFields == nil)
}
