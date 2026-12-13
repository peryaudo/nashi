// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_fresh_requests(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let a = URLRequest(url: u)
    let b = URLRequest(url: u)
    r.record("equal", a == b)
    r.record("hash_equal", a.hashValue == b.hashValue)
}
