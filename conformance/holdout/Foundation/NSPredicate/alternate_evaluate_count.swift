// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_alternate_evaluate_count(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF.@count == 2")
    let objects: [Any?] = [[7, 8], [0, 0, 0]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
