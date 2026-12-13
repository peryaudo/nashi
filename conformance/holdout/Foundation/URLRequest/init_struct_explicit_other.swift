// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_init_struct_explicit_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = URLRequest(url: u, cachePolicy: .returnCacheDataDontLoad, timeoutInterval: 90)
    r.record("policy", q.cachePolicy.rawValue)
    r.record("timeout", q.timeoutInterval)
    r.record("url", q.url?.absoluteString)
}
