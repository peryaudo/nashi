// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches(_ r: Recorder) {
    let predicate = NSPredicate(format: "a MATCHES b")
    let objects: [Any?] = [["a": "abc", "b": "b"], ["a": "abc", "b": "a.c"], ["a": "abc", "b": ".*b.*"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
