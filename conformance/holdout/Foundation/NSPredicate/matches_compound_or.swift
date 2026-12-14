// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_compound_or(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == 4 || b == 5")
    let objects: [Any?] = [["a": 4, "b": 6], ["a": 3, "b": 5], ["a": 3, "b": 6]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
