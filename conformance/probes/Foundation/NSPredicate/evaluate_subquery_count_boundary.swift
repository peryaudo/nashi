// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_subquery_count_boundary(_ r: Recorder) {
    let predicate = NSPredicate(format: "SUBQUERY(items, $item, $item.score >= 3).@count == 2")
    let scores = [[], [3], [3, 5], [3, 5, 7], [3, 2, 5]]
    r.record("matches", scores.map { row in
        predicate.evaluate(with: ["items": row.map { ["score": $0] }])
    })
}
