// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_same_string(_ r: Recorder) {
    guard let a = URL(string: "http://example.com/a?b#c") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "http://example.com/a?b#c") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
