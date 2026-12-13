// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_subclass_ns_copy_class(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    class SubNS: NSURLRequest {}
    let s = SubNS(url: u)
    let c = s.copy()
    let m = s.mutableCopy()
    r.record("copy_is_sub", c is SubNS)
    r.record("copy_same", (c as AnyObject) === s)
    r.record("mutableCopy_is_sub", m is SubNS)
    r.record("mutableCopy_is_mutable", m is NSMutableURLRequest)
}
