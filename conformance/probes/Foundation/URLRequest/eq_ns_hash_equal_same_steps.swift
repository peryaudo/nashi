// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_ns_hash_equal_same_steps(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let a = NSURLRequest(url: u)
    let b = NSURLRequest(url: u)
    r.record("isEqual", a.isEqual(b))
    r.record("hash_equal", a.hash == b.hash)
}
