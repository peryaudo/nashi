// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_alias_not(_ r: Recorder) {
    let predicate = NSPredicate(format: "!(a == 1)")
    let objects = [["a": 0], ["a": 1]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
