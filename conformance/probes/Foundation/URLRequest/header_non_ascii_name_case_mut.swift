// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_non_ascii_name_case_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("v", forHTTPHeaderField: "ÄBC")
    r.record("same", q.value(forHTTPHeaderField: "ÄBC"))
    r.record("lower", q.value(forHTTPHeaderField: "äbc"))
}
