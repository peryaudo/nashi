// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_round_trip_allowsExpensiveNetworkAccess(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    func roundTrip(_ source: NSURLRequest) -> NSURLRequest? {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: true) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
    }
    let m = NSMutableURLRequest(url: u)
    m.allowsExpensiveNetworkAccess = !m.allowsExpensiveNetworkAccess
    let d = roundTrip(m)
    r.record("decoded", d != nil)
    r.record("equal", d?.isEqual(m))
    r.record("value", d?.allowsExpensiveNetworkAccess)
    r.record("default", NSURLRequest(url: u).allowsExpensiveNetworkAccess)
}
