// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_quantifier_scalar(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "ANY a > 2")
    let objects: [Any?] = [["a": [3]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
