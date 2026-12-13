// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_isEqual_self(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let n = NSURLRequest(url: u)
    r.record("self", n.isEqual(n))
    r.record("hash_self", n.hash == n.hash)
}
