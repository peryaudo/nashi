// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mutableCopy_independent_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let m = NSMutableURLRequest(url: u)
    m.setValue("1", forHTTPHeaderField: "X")
    let c = m.mutableCopy() as! NSMutableURLRequest
    c.setValue("2", forHTTPHeaderField: "X")
    r.record("original", m.value(forHTTPHeaderField: "X"))
    r.record("copy", c.value(forHTTPHeaderField: "X"))
}
