// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_init_struct_explicit(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 5)
    r.record("policy", q.cachePolicy.rawValue)
    r.record("timeout", q.timeoutInterval)
    r.record("url", q.url?.absoluteString)
}
