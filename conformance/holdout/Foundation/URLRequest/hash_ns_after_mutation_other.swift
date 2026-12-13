// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_hash_ns_after_mutation_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let m = NSMutableURLRequest(url: u)
    let h1 = m.hash
    m.setValue("1", forHTTPHeaderField: "X-A")
    m.httpBody = Data([1])
    r.record("stable", h1 == m.hash)
}
