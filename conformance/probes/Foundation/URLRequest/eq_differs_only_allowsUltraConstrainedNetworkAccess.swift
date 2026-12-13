// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_differs_only_allowsUltraConstrainedNetworkAccess(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let a = URLRequest(url: u)
    var b = URLRequest(url: u)
    b.allowsUltraConstrainedNetworkAccess = !b.allowsUltraConstrainedNetworkAccess
    r.record("equal", a == b)
    r.record("ns_isEqual", (a as NSURLRequest).isEqual(b as NSURLRequest))
    r.record("hash_equal", a.hashValue == b.hashValue)
}
