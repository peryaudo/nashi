// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_between_scalar(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "SELF BETWEEN {2, 2}")
    let objects: [Any?] = [1, 2, 3]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
