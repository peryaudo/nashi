// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_httpMethod_set_custom_token_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.httpMethod = "PROPFIND"
    r.record("method", q.httpMethod)
}
