// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_first(_ r: Recorder) {
    let predicate = NSPredicate(format: "a[FIRST] == 1")
    let objects: [Any?] = [["a": [1, 7]], ["a": [7, 1]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
