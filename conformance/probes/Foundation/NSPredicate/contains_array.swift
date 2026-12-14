// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_contains_array(_ r: Recorder) {
    let predicate = NSPredicate(format: "a CONTAINS 2")
    let objects: [Any?] = [["a": [1, 2]], ["a": [3]], ["a": [Int]()]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
