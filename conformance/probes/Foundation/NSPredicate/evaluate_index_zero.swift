// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_zero(_ r: Recorder) {
    let predicate = NSPredicate(format: "a[0] == 7")
    r.record("matches", predicate.evaluate(with: ["a": [7]]))
}
