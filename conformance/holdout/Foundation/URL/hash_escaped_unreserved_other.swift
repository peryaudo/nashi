// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_escaped_unreserved_other(_ r: Recorder) {
    guard let a = URL(string: "https://example.org/%41") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "https://example.org/A") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
