// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_ns_vs_mut_both_directions(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    let m = NSMutableURLRequest(url: u)
    r.record("ns_isEqual_mut", n.isEqual(m))
    r.record("mut_isEqual_ns", m.isEqual(n))
    r.record("bridged_equal", (n as URLRequest) == (m as URLRequest))
}
