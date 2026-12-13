// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_timeout_init_negative_ns(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSURLRequest(url: u, cachePolicy: .useProtocolCachePolicy, timeoutInterval: -5)
    r.record("value", String(describing: q.timeoutInterval))
}
