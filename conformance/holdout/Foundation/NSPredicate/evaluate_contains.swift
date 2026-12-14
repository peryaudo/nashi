// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_contains(_ r: Recorder) {
    let predicate = NSPredicate(format: "a CONTAINS b")
    let objects: [Any?] = [["a": "kite", "b": ""], ["a": "", "b": "i"], ["a": "kite", "b": "it"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
