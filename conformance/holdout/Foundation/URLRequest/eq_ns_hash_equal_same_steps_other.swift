// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_ns_hash_equal_same_steps_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let a = NSMutableURLRequest(url: u)
    let b = NSMutableURLRequest(url: u)
    a.httpMethod = "PUT"
    b.httpMethod = "PUT"
    r.record("isEqual", a.isEqual(b))
    r.record("hash_equal", a.hash == b.hash)
}
