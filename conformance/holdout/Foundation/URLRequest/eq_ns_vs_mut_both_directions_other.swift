// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_ns_vs_mut_both_directions_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let n = NSURLRequest(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 9)
    let m = NSMutableURLRequest(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 9)
    r.record("ns_isEqual_mut", n.isEqual(m))
    r.record("mut_isEqual_ns", m.isEqual(n))
}
