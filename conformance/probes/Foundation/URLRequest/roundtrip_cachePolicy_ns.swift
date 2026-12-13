// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_roundtrip_cachePolicy_ns(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    var out: [UInt?] = []
    for v in UInt(0)...8 {
        guard let e = NSURLRequest.CachePolicy(rawValue: v) else { out.append(nil); continue }
        m.cachePolicy = e
        let c = m.copy() as! NSURLRequest
        out.append(c.cachePolicy.rawValue)
    }
    r.record("results", out)
}
