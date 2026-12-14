// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_alias_or(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == 1 || b == 2")
    let objects = [["a": 1, "b": 0], ["a": 0, "b": 2], ["a": 0, "b": 0]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
