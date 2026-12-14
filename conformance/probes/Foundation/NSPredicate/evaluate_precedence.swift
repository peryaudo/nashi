// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_precedence(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == 1 OR b == 2 AND c == 3")
    let objects: [Any?] = [["a": 1, "b": 0, "c": 0], ["a": 0, "b": 2, "c": 3], ["a": 0, "b": 2, "c": 0]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
