// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_subclass_mut_equal_to_base(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    class SubEq: NSMutableURLRequest {}
    let s = SubEq(url: u)
    let m = NSMutableURLRequest(url: u)
    r.record("sub_isEqual_base", s.isEqual(m))
    r.record("base_isEqual_sub", m.isEqual(s))
}
