// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_orchard_crates_harvest(_ r: Recorder) {
    let predicate = NSPredicate(format: "SUBQUERY(items, $item, $item.score == 7).@count > 0")
    let objects: [Any?] = [
        ["items": [["score": 2], ["score": 7]]],
        ["items": [["score": 2], ["score": 9]]],
        ["items": [[String: Int]]()]
    ]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
