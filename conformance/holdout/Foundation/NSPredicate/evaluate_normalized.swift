// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_normalized(_ r: Recorder) {
    let predicate = NSPredicate(format: "a ==[n] b")
    let objects: [Any?] = [["a": "N", "b": "n"], ["a": "ö", "b": "o\u{308}"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
