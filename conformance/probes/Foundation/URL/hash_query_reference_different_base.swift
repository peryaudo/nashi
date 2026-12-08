// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_query_reference_different_base(_ r: Recorder) {
    guard let aBase = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    guard let a = URL(string: "?q", relativeTo: aBase) else {
        r.record("parsed", false)
        return
    }
    guard let bBase = URL(string: "http://example.org/a/b") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "?q", relativeTo: bBase) else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
