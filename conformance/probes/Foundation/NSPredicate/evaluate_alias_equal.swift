// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_alias_equal(_ r: Recorder) {
    let predicate = NSPredicate(format: "a = 1")
    let objects = [["a": 1], ["a": 2]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
