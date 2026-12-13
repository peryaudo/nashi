// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_empty_to_existing_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X-E")
    q.addValue("", forHTTPHeaderField: "X-E")
    r.record("value", q.value(forHTTPHeaderField: "X-E"))
}
