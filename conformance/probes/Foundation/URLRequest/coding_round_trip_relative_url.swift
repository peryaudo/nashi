// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_round_trip_relative_url(_ r: Recorder) {
    let base = URL(string: "https://example.com/dir/")!
    let rel = URL(string: "a/b?x=1", relativeTo: base)!
    func roundTrip(_ source: NSURLRequest) -> NSURLRequest? {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: true) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
    }
    let n = NSURLRequest(url: rel)
    let d = roundTrip(n)
    r.record("relative", d?.url?.relativeString)
    r.record("base", d?.url?.baseURL?.absoluteString)
}
