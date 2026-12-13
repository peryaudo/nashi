// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_set_nil_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.httpBody = Data([1])
    q.httpBody = nil
    r.record("is_nil", q.httpBody == nil)
}
