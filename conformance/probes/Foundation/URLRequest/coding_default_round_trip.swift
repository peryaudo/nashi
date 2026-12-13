// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_default_round_trip(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    func roundTrip(_ source: NSURLRequest) -> NSURLRequest? {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: true) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
    }
    let n = NSURLRequest(url: u)
    let d = roundTrip(n)
    r.record("decoded", d != nil)
    r.record("equal", d?.isEqual(n))
    r.record("url", d?.url?.absoluteString)
    r.record("method", d?.httpMethod)
    r.record("policy", d?.cachePolicy.rawValue)
    r.record("timeout", d?.timeoutInterval)
}
