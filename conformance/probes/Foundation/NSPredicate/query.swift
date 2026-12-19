// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_query(_ r: Recorder) {
    let predicate = NSPredicate(format: "SUBQUERY(a, $x, $x.b == 1).@count > 0")
    let objects: [Any?] = [["a": [["b": 1], ["b": 1]]], ["a": [[String: Int]]()]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
