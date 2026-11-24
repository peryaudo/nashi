// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_hashable_in_set(_ r: Recorder) {
    guard let a = URLComponents(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    guard let b = URLComponents(string: "http://example.com/b") else {
        r.record("parsed", false)
        return
    }
    let values: Set<URLComponents> = [a, b, a]
    r.record("count", values.count)
    r.record("containsA", values.contains(a))
}
