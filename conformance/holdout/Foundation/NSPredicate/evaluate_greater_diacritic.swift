// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_greater_diacritic(_ r: Recorder) {
    let predicate = NSPredicate(format: "a >[d] b")
    let objects: [Any?] = [["a": "ü", "b": "u"], ["a": "é", "b": "d"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
