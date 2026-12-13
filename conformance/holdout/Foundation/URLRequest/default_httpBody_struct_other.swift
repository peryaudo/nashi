// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_httpBody_struct_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = URLRequest(url: u)
    r.record("body_nil", q.httpBody == nil)
}
