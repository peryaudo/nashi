// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_immutable_ns_to_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8)
    let q = n as URLRequest
    r.record("policy", q.cachePolicy.rawValue)
    r.record("timeout", q.timeoutInterval)
}
