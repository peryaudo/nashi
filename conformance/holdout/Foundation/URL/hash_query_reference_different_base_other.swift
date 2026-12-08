// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_query_reference_different_base_other(_ r: Recorder) {
    guard let aBase = URL(string: "https://example.net/x") else {
        r.record("parsed", false)
        return
    }
    guard let a = URL(string: "?k=v", relativeTo: aBase) else {
        r.record("parsed", false)
        return
    }
    guard let bBase = URL(string: "https://example.edu/y/z") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "?k=v", relativeTo: bBase) else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
