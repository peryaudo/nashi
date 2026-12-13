// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_roundtrip_networkServiceType_ns(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    var out: [UInt?] = []
    for v in UInt(0)...12 {
        guard let e = NSURLRequest.NetworkServiceType(rawValue: v) else { out.append(nil); continue }
        m.networkServiceType = e
        let c = m.copy() as! NSURLRequest
        out.append(c.networkServiceType.rawValue)
    }
    r.record("results", out)
}
