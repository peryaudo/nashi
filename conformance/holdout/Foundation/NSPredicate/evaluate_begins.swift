// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_begins(_ r: Recorder) {
    let predicate = NSPredicate(format: "a BEGINSWITH b")
    let objects: [Any?] = [["a": "kite", "b": ""], ["a": "", "b": "k"], ["a": "kite", "b": "ki"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
