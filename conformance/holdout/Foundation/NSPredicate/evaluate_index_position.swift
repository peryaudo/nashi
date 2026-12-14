// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_position(_ r: Recorder) {
    let predicate = NSPredicate(format: "a[1] == 2")
    let objects: [Any?] = [["a": [6, 2, 7]], ["a": [2, 6, 7]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
