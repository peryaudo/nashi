// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_ends(_ r: Recorder) {
    let predicate = NSPredicate(format: "a ENDSWITH b")
    let objects: [Any?] = [["a": "kite", "b": ""], ["a": "", "b": "e"], ["a": "kite", "b": "te"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
