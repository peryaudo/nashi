// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_value_surrounding_spaces_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("  v  ", forHTTPHeaderField: "X-S")
    r.record("value", q.value(forHTTPHeaderField: "X-S"))
}
