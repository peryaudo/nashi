// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_alternate_evaluate_average(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF.@avg.self == 2")
    let objects: [Any?] = [[0, 4], [1, 2, 3], [1, 5]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
