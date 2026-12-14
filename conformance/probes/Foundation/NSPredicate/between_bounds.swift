// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_between_bounds(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF BETWEEN {1, 2}")
    let objects: [Any?] = [0, 1, 1.5, 2, 3]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
