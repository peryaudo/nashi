// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_nonsecure_round_trip(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    m.httpMethod = "PUT"
    let data = try? NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: false)
    r.record("archived", data != nil)
    if let data {
        let d = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
        r.record("method", d?.httpMethod)
        r.record("equal", d?.isEqual(m))
    }
}
