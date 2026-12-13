// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_cr_existing_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("one", forHTTPHeaderField: "X-F")
    q.addValue("s\rt", forHTTPHeaderField: "X-F")
    r.record("value", q.value(forHTTPHeaderField: "X-F"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
