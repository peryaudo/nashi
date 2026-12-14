// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_alternate_evaluate_sum(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF.@sum.self == 3")
    let objects: [Any?] = [[7, -4], [7, 4]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
