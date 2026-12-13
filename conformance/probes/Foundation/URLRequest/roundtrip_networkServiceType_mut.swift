// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_roundtrip_networkServiceType_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    var out: [UInt?] = []
    for v in UInt(0)...12 {
        guard let e = NSURLRequest.NetworkServiceType(rawValue: v) else { out.append(nil); continue }
        q.networkServiceType = e
        out.append(q.networkServiceType.rawValue)
    }
    r.record("results", out)
}
