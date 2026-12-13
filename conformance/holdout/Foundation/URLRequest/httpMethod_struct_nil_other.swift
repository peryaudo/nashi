// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_httpMethod_struct_nil_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.httpMethod = "HEAD"
    q.httpMethod = nil
    r.record("method", q.httpMethod)
}
