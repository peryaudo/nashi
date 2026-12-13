// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_ns_mut_change_after_bridge_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let m = NSMutableURLRequest(url: u)
    m.timeoutInterval = 1
    let q = m as URLRequest
    m.timeoutInterval = 2
    r.record("struct", q.timeoutInterval)
}
