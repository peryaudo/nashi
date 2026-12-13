// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_hash_set_membership(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    let b = URLRequest(url: u)
    var s: Set<URLRequest> = [a]
    r.record("contains_equal", s.contains(b))
    a.httpMethod = "POST"
    r.record("contains_changed", s.contains(a))
    s.insert(b)
    r.record("count", s.count)
}
