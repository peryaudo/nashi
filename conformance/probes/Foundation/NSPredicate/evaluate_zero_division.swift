// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_zero_division(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "a / 0 == 0")
    let objects: [Any?] = [["a": 2]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
