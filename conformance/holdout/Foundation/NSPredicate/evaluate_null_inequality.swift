// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_null_inequality(_ r: Recorder) {
    let predicate = NSPredicate(format: "a != nil")
    let objects: [Any?] = [["b": "x"], ["a": NSNull()], ["a": "x"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
