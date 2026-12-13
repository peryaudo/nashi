// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_empty_data_other_mut(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = NSMutableURLRequest(url: u)
    q.httpBody = Data()
    r.record("is_nil", q.httpBody == nil)
    r.record("count", q.httpBody?.count)
}
