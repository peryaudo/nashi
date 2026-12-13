// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_init_ns_explicit(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSURLRequest(url: u, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 12.5)
    r.record("policy", q.cachePolicy.rawValue)
    r.record("timeout", q.timeoutInterval)
}
