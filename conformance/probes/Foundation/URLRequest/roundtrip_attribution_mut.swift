// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_roundtrip_attribution_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    var out: [UInt?] = []
    for v in UInt(0)...3 {
        guard let e = NSURLRequest.Attribution(rawValue: v) else { out.append(nil); continue }
        q.attribution = e
        out.append(q.attribution.rawValue)
    }
    r.record("results", out)
}
