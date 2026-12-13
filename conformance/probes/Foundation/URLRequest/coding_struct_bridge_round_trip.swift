// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_struct_bridge_round_trip(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    func roundTrip(_ source: NSURLRequest) -> NSURLRequest? {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: true) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
    }
    var q = URLRequest(url: u)
    q.httpMethod = "PUT"
    let d = roundTrip(q as NSURLRequest)
    r.record("equal", d.map { ($0 as URLRequest) == q })
    r.record("method", d?.httpMethod)
}
