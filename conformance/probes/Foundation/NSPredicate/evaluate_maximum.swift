// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_maximum(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF.@max.self == 3")
    let objects: [Any?] = [[1, 3], [9]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
