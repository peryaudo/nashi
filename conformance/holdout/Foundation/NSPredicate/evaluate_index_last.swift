// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_last(_ r: Recorder) {
    let predicate = NSPredicate(format: "a[LAST] == 2")
    let objects: [Any?] = [["a": [5, 2]], ["a": [2, 5]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
