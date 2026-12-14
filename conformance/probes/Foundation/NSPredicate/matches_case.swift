// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_case(_ r: Recorder) {
    let predicate = NSPredicate(format: "a MATCHES[c] b")
    let objects: [Any?] = [["a": "AbC", "b": "a.c"], ["a": "abc", "b": "B"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
