// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_subclass_ns_copy_class_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    class SubNS2: NSURLRequest {}
    let s = SubNS2(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 4)
    let m = s.mutableCopy() as! NSMutableURLRequest
    r.record("mutable_class_is_sub", m is SubNS2)
    r.record("policy", m.cachePolicy.rawValue)
}
