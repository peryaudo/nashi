// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_alternate_evaluate_negate(_ r: Recorder) {
    let predicate = NSPredicate(format: "-a == -2")
    let objects: [Any?] = [["a": 2.0], ["a": 0], ["a": 9]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
