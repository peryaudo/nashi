// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_roundtrip_cachePolicy_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    var out: [UInt?] = []
    for v in UInt(0)...8 {
        guard let e = NSURLRequest.CachePolicy(rawValue: v) else { out.append(nil); continue }
        q.cachePolicy = e
        out.append(q.cachePolicy.rawValue)
    }
    r.record("results", out)
}
