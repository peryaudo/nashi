// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_size(_ r: Recorder) {
    let predicate = NSPredicate(format: "a[SIZE] == 2")
    let objects: [Any?] = [["a": [1, 2]], ["a": [2]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
