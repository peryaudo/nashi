// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_quantifier_nested(_ r: Recorder) {
    let predicate = NSPredicate(format: "ANY a.b == 2")
    let objects: [Any?] = [["a": [["b": 1], ["b": 2]]], ["a": [["b": 1]]]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
