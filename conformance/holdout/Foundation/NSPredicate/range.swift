// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_range(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF BETWEEN {-3, 0}")
    let objects: [Any?] = [-4, -3, -1, 0, 1]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
