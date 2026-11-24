// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_relative_with_base_and_absolute_other(_ r: Recorder) {
    guard let aBase = URL(string: "https://example.org/x/y") else {
        r.record("parsed", false)
        return
    }
    guard let a = URL(string: "z?q", relativeTo: aBase) else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "https://example.org/x/z?q") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
