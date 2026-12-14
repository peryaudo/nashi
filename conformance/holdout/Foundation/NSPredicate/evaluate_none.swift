// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_none(_ r: Recorder) {
    let predicate = NSPredicate(format: "NONE a > 5")
    let objects: [Any?] = [["a": [1, 5]], ["a": [1, 6]], ["a": [Int]()]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
