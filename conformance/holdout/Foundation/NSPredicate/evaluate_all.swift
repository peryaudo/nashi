// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_all(_ r: Recorder) {
    let predicate = NSPredicate(format: "ALL a > 0")
    let objects: [Any?] = [["a": [5, 6]], ["a": [-4, 5]], ["a": [Int]()]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
