// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_timeout_init_zero(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 0)
    r.record("value", String(describing: q.timeoutInterval))
}
