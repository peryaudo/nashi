// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_zero_singleton(_ r: Recorder) {
    let predicate = NSPredicate(format: "items[0] == 14")
    r.record("matches", predicate.evaluate(with: ["items": [14]]))
}
