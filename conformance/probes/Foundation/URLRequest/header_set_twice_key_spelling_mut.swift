// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_twice_key_spelling_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "content-type")
    q.setValue("b", forHTTPHeaderField: "Content-Type")
    r.record("keys", (q.allHTTPHeaderFields ?? [:]).keys.sorted())
    r.record("value", q.value(forHTTPHeaderField: "content-type"))
}
