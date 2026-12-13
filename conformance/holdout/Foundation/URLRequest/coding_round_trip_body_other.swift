// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_round_trip_body_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    func roundTrip(_ source: NSURLRequest) -> NSURLRequest? {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: true) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
    }
    let m = NSMutableURLRequest(url: u)
    m.httpBody = Data([0, 255])
    let d = roundTrip(m)
    r.record("body", d?.httpBody.map { [UInt8]($0) })
}
