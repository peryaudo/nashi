// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_quantifier_any(_ r: Recorder) {
    let predicate = NSPredicate(format: "ANY a > 2")
    let objects: [Any?] = [["a": [1, 2, 3]], ["a": [Int]()], ["a": [0]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
