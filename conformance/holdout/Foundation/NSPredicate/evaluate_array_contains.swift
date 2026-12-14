// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_array_contains(_ r: Recorder) {
    let predicate = NSPredicate(format: "a CONTAINS 2")
    let objects: [Any?] = [["a": [2, 2]], ["a": [-2, 0]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
