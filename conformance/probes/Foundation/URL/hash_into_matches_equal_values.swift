// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_into_matches_equal_values(_ r: Recorder) {
    guard let a = URL(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    var h1 = Hasher()
    a.hash(into: &h1)
    var h2 = Hasher()
    b.hash(into: &h2)
    r.record("same", h1.finalize() == h2.finalize())
}
