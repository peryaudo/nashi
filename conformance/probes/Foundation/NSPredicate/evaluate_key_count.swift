// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_key_count(_ r: Recorder) {
    let predicate = NSPredicate(format: "a.@count == 2")
    let objects = [["a": [1, 2]], ["a": [1]]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
