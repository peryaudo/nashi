// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_relative_and_same_string_without_base(_ r: Recorder) {
    guard let aBase = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    guard let a = URL(string: "c", relativeTo: aBase) else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "c") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
