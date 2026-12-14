// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_null_order(_ r: Recorder) {
    let predicate = NSPredicate(format: "a > 5")
    let objects: [Any?] = [["b": 10], ["a": NSNull()], ["a": 8]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
