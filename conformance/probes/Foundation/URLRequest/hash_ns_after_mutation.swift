// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_hash_ns_after_mutation(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    let h1 = m.hash
    m.httpMethod = "POST"
    m.timeoutInterval = 5
    r.record("stable", h1 == m.hash)
}
