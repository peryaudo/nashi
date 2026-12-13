// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_copy_ns_identity_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let n = NSURLRequest(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 2)
    let c = n.copy() as! NSURLRequest
    r.record("same", c === n)
    r.record("equal", c.isEqual(n))
}
