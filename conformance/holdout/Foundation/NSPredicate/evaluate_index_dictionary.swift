// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_dictionary(_ r: Recorder) {
    let predicate = NSPredicate(format: "a['key'] == 2")
    let objects: [Any?] = [["a": ["key": 2, "other": 3]], ["a": ["key": 3, "other": 2]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
