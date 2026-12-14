// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_less_case(_ r: Recorder) {
    let predicate = NSPredicate(format: "a <[c] b")
    let objects: [Any?] = [["a": "m", "b": "N"], ["a": "Z", "b": "a"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
