// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_differs_only_allowsCellularAccess_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let a = URLRequest(url: u)
    var b = URLRequest(url: u)
    b.allowsCellularAccess = !b.allowsCellularAccess
    r.record("equal", a == b)
    r.record("ns_isEqual", (a as NSURLRequest).isEqual(b as NSURLRequest))
    r.record("hash_equal", a.hashValue == b.hashValue)
}
