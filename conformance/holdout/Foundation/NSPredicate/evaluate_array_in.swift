// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_array_in(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF IN {-7, 9}")
    let objects: [Any?] = [-7, 0, 9]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
