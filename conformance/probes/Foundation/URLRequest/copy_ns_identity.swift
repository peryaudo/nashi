// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_copy_ns_identity(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    let c = n.copy()
    r.record("same", (c as AnyObject) === n)
    r.record("is_mutable", c is NSMutableURLRequest)
}
